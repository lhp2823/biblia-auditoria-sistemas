import fs from 'fs';

const rawData = fs.readFileSync('data/fichas_auditoria_01_20.json', 'utf8');
const cards = JSON.parse(rawData);

const itilId = 'de314e91-1ec3-47a1-8176-6b02942f08e9';
const isoId = 'dd242b09-57f5-4bbb-83ba-367220e84046';

let sql = `-- ==========================================================
-- SCRIPT DE IMPORTACIÓN DIRECTA DE LAS PRIMERAS 20 FICHAS
-- Biblia de Auditoría de Sistemas
-- Ejecutar en: Supabase Dashboard -> SQL Editor -> New Query -> Run
-- ==========================================================

DO $$
DECLARE
  v_source_id UUID;
  v_card_id UUID;
  v_kw_id UUID;
  v_itil_id UUID := '${itilId}';
  v_iso_id UUID := '${isoId}';
  v_is_syn_array BOOLEAN := false;
BEGIN

  -- 0. Detectar si la columna 'synonyms' en 'keywords' es de tipo ARRAY o TEXT
  SELECT (data_type = 'ARRAY') INTO v_is_syn_array
  FROM information_schema.columns
  WHERE table_name = 'keywords' AND column_name = 'synonyms';

  IF v_is_syn_array IS NULL THEN
    v_is_syn_array := false;
  END IF;

  -- 1. Registrar o recuperar fuente documental
  SELECT id INTO v_source_id FROM sources WHERE title = 'ITIL4_ISO20000_Base_de_Conocimiento_NotebookLM.pdf' LIMIT 1;
  IF v_source_id IS NULL THEN
    INSERT INTO sources (title, source_type, notes)
    VALUES ('ITIL4_ISO20000_Base_de_Conocimiento_NotebookLM.pdf', 'Documentación Oficial / Base de Conocimiento', 'Consolidado académico ITIL 4 e ISO/IEC 20000-1')
    RETURNING id INTO v_source_id;
  END IF;

`;

function escapeSql(str) {
  if (!str) return '';
  return str.replace(/'/g, "''");
}

cards.forEach((card, idx) => {
  const fwVar = card.framework.includes('ITIL') ? 'v_itil_id' : 'v_iso_id';
  
  // expected_evidence como ARRAY de PostgreSQL: ARRAY['evidencia 1', 'evidencia 2']::text[]
  const evidenceArrayStr = Array.isArray(card.expected_evidence)
    ? `ARRAY[${card.expected_evidence.map(e => `'${escapeSql(e)}'`).join(', ')}]::text[]`
    : `ARRAY['${escapeSql(card.expected_evidence)}']::text[]`;

  // synonyms como array y como texto
  const synArrLiteral = Array.isArray(card.synonyms)
    ? `ARRAY[${card.synonyms.map(s => `'${escapeSql(s)}'`).join(', ')}]::text[]`
    : `ARRAY['${escapeSql(card.synonyms)}']::text[]`;
  const synTextLiteral = Array.isArray(card.synonyms)
    ? card.synonyms.join(', ')
    : card.synonyms;

  sql += `  -- --------------------------------------------------------
  -- Ficha ${idx + 1}: ${card.code} (${card.title})
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = '${card.code}';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      '${escapeSql(card.code)}',
      '${escapeSql(card.title)}',
      ${fwVar},
      v_source_id,
      '${escapeSql(card.category)}',
      '${escapeSql(card.reference_text)}',
      '${escapeSql(card.control_objective)}',
      ${evidenceArrayStr},
      '${escapeSql(card.audit_test)}',
      '${escapeSql(card.associated_risk)}',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = '${escapeSql(card.title)}',
      framework_id = ${fwVar},
      source_id = v_source_id,
      category = '${escapeSql(card.category)}',
      reference_text = '${escapeSql(card.reference_text)}',
      control_objective = '${escapeSql(card.control_objective)}',
      expected_evidence = ${evidenceArrayStr},
      audit_test = '${escapeSql(card.audit_test)}',
      associated_risk = '${escapeSql(card.associated_risk)}',
      published = true
    WHERE id = v_card_id;
  END IF;
`;

  // Keywords
  (card.keywords || []).forEach(kw => {
    sql += `  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('${escapeSql(kw)}');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING '${escapeSql(kw)}', ${synArrLiteral};
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING '${escapeSql(kw)}', '${escapeSql(synTextLiteral)}';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
`;
  });

  sql += '\n';
});

sql += `  RAISE NOTICE '¡Importación de las 20 fichas completada exitosamente!';
END $$;
`;

fs.writeFileSync('scripts/insert_20_fichas.sql', sql, 'utf8');
console.log('SQL generado exitosamente con formato ARRAY::text[].');
