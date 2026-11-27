import { createClient } from '@supabase/supabase-js';
import fs from 'fs';
import path from 'path';
import { fileURLToPath } from 'url';

const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);

// Función para cargar variables de entorno desde .env.local sin librerías externas
function loadEnv() {
  const envPath = path.resolve(__dirname, '../.env.local');
  if (fs.existsSync(envPath)) {
    const content = fs.readFileSync(envPath, 'utf8');
    content.split('\n').forEach(line => {
      const trimmed = line.trim();
      if (trimmed && !trimmed.startsWith('#')) {
        const [key, ...values] = trimmed.split('=');
        if (key && values.length > 0) {
          process.env[key.trim()] = values.join('=').trim().replace(/^["']|["']$/g, '');
        }
      }
    });
  }
}

loadEnv();

const supabaseUrl = process.env.VITE_SUPABASE_URL;
const serviceRoleKey = process.env.SUPABASE_SERVICE_ROLE_KEY;

if (!supabaseUrl || !serviceRoleKey) {
  console.error('\n❌ ERROR: Faltan credenciales de Supabase en .env.local.');
  console.error('Se requiere:');
  console.error('- VITE_SUPABASE_URL');
  console.error('- SUPABASE_SERVICE_ROLE_KEY (clave privada con permisos administrativos para importar)\n');
  process.exit(1);
}

const supabase = createClient(supabaseUrl, serviceRoleKey, {
  auth: { persistSession: false }
});

async function runImport() {
  console.log('🚀 Iniciando proceso de importación de fichas de auditoría...\n');

  // 1. Cargar archivo JSON
  const jsonPath = path.resolve(__dirname, '../data/fichas_auditoria_01_20.json');
  if (!fs.existsSync(jsonPath)) {
    console.error(`❌ No se encontró el archivo: ${jsonPath}`);
    process.exit(1);
  }

  const rawData = fs.readFileSync(jsonPath, 'utf8');
  const cards = JSON.parse(rawData);
  console.log(`📋 Total de fichas en JSON a procesar: ${cards.length}\n`);

  // 2. Obtener marcos de referencia existentes
  const { data: frameworks, error: fwError } = await supabase.from('frameworks').select('id, name');
  if (fwError) {
    console.error('❌ Error al consultar la tabla frameworks:', fwError.message);
    process.exit(1);
  }

  const frameworkMap = new Map();
  frameworks.forEach(fw => frameworkMap.set(fw.name.trim().toLowerCase(), fw.id));
  console.log('📦 Marcos registrados en Supabase:', frameworks.map(f => f.name).join(', '));

  // 3. Registrar o reutilizar fuentes documentales
  const sourceMap = new Map();
  const uniqueSources = [...new Set(cards.map(c => c.source_title).filter(Boolean))];

  for (const sourceTitle of uniqueSources) {
    const { data: existingSources, error: srcFindErr } = await supabase
      .from('sources')
      .select('id, title')
      .eq('title', sourceTitle);

    if (srcFindErr) {
      console.error(`❌ Error al buscar fuente ${sourceTitle}:`, srcFindErr.message);
      continue;
    }

    if (existingSources && existingSources.length > 0) {
      sourceMap.set(sourceTitle, existingSources[0].id);
    } else {
      const { data: newSource, error: srcInsErr } = await supabase
        .from('sources')
        .insert({
          title: sourceTitle,
          source_type: 'Documentación Oficial / Base de Conocimiento',
          notes: 'Generado desde consolidado académico de ITIL 4 e ISO/IEC 20000-1'
        })
        .select()
        .single();

      if (srcInsErr) {
        console.error(`❌ Error insertando fuente ${sourceTitle}:`, srcInsErr.message);
      } else {
        sourceMap.set(sourceTitle, newSource.id);
        console.log(`  ➕ Fuente registrada: ${sourceTitle}`);
      }
    }
  }

  // 4. Procesar e importar cada ficha
  let insertedCards = 0;
  let updatedCards = 0;
  let keywordsLinked = 0;
  let errors = 0;

  for (const card of cards) {
    try {
      const fwKey = (card.framework || '').trim().toLowerCase();
      let frameworkId = frameworkMap.get(fwKey);

      if (!frameworkId) {
        // Intento de fallback flexible
        for (const [name, id] of frameworkMap.entries()) {
          if (fwKey.includes('itil') && name.includes('itil')) frameworkId = id;
          if (fwKey.includes('20000') && name.includes('20000')) frameworkId = id;
        }
      }

      if (!frameworkId) {
        console.warn(`⚠️ Marco desconocido para la ficha ${card.code}: "${card.framework}". Saltando...`);
        errors++;
        continue;
      }

      const sourceId = sourceMap.get(card.source_title) || null;

      // Verificar si ya existe la ficha por su código
      const { data: existingCard, error: findCardErr } = await supabase
        .from('audit_cards')
        .select('id, code')
        .eq('code', card.code)
        .maybeSingle();

      if (findCardErr) {
        console.error(`❌ Error verificando ficha ${card.code}:`, findCardErr.message);
        errors++;
        continue;
      }

      // Preparar objeto de ficha
      // Nota: expected_evidence se prueba primero como array o string según acepte la BD
      let cardPayload = {
        code: card.code,
        title: card.title,
        framework_id: frameworkId,
        source_id: sourceId,
        category: card.category,
        reference_text: card.reference_text,
        control_objective: card.control_objective,
        expected_evidence: card.expected_evidence,
        audit_test: card.audit_test,
        associated_risk: card.associated_risk,
        published: true
      };

      let cardId = null;

      if (existingCard) {
        const { error: updErr } = await supabase
          .from('audit_cards')
          .update(cardPayload)
          .eq('id', existingCard.id);

        if (updErr) {
          // Si falla por tipo de expected_evidence, probar como array crudo
          cardPayload.expected_evidence = card.expected_evidence;
          const { error: retryUpdErr } = await supabase
            .from('audit_cards')
            .update(cardPayload)
            .eq('id', existingCard.id);

          if (retryUpdErr) {
            console.error(`❌ Error actualizando ficha ${card.code}:`, retryUpdErr.message);
            errors++;
            continue;
          }
        }
        cardId = existingCard.id;
        updatedCards++;
      } else {
        const { data: newCard, error: insErr } = await supabase
          .from('audit_cards')
          .insert(cardPayload)
          .select('id')
          .single();

        if (insErr) {
          // Intentar con array crudo si es jsonb o text[]
          cardPayload.expected_evidence = card.expected_evidence;
          const { data: retryCard, error: retryInsErr } = await supabase
            .from('audit_cards')
            .insert(cardPayload)
            .select('id')
            .single();

          if (retryInsErr) {
            console.error(`❌ Error insertando ficha ${card.code}:`, retryInsErr.message);
            errors++;
            continue;
          }
          cardId = retryCard.id;
        } else {
          cardId = newCard.id;
        }
        insertedCards++;
      }

      // 5. Procesar palabras clave y sinónimos
      const cardKeywords = card.keywords || [];
      const cardSynonyms = card.synonyms || [];

      for (const kwName of cardKeywords) {
        const cleanKw = kwName.trim();
        if (!cleanKw) continue;

        // Buscar si ya existe la palabra clave
        let keywordId = null;
        const { data: existingKw, error: kwFindErr } = await supabase
          .from('keywords')
          .select('id, synonyms')
          .ilike('name', cleanKw)
          .maybeSingle();

        if (!kwFindErr && existingKw) {
          keywordId = existingKw.id;
        } else {
          // Insertar palabra clave con los sinónimos asociados
          const synonymsValue = Array.isArray(cardSynonyms) 
            ? cardSynonyms.join(', ') 
            : cardSynonyms;

          let kwPayload = {
            name: cleanKw,
            synonyms: synonymsValue
          };

          const { data: newKw, error: kwInsErr } = await supabase
            .from('keywords')
            .insert(kwPayload)
            .select('id')
            .single();

          if (kwInsErr) {
            // Reintento pasando sinónimos como array por si es text[]
            kwPayload.synonyms = cardSynonyms;
            const { data: retryKw, error: retryKwErr } = await supabase
              .from('keywords')
              .insert(kwPayload)
              .select('id')
              .single();

            if (!retryKwErr && retryKw) {
              keywordId = retryKw.id;
            }
          } else {
            keywordId = newKw.id;
          }
        }

        // Relacionar en card_keywords
        if (cardId && keywordId) {
          const { data: relExisting } = await supabase
            .from('card_keywords')
            .select('card_id')
            .eq('card_id', cardId)
            .eq('keyword_id', keywordId)
            .maybeSingle();

          if (!relExisting) {
            const { error: relErr } = await supabase
              .from('card_keywords')
              .insert({
                card_id: cardId,
                keyword_id: keywordId
              });

            if (!relErr) {
              keywordsLinked++;
            }
          }
        }
      }

    } catch (err) {
      console.error(`❌ Excepción procesando ${card.code}:`, err.message);
      errors++;
    }
  }

  console.log('\n=============================================');
  console.log('📊 RESUMEN DE LA IMPORTACIÓN:');
  console.log(`- Fichas insertadas:    ${insertedCards}`);
  console.log(`- Fichas actualizadas:  ${updatedCards}`);
  console.log(`- Relaciones creadas:   ${keywordsLinked}`);
  console.log(`- Errores reportados:   ${errors}`);
  console.log('=============================================\n');
}

runImport();
