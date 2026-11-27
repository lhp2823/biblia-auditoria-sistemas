-- ==========================================================
-- SCRIPT DE IMPORTACIÓN DIRECTA DE LAS PRIMERAS 20 FICHAS
-- Biblia de Auditoría de Sistemas
-- Ejecutar en: Supabase Dashboard -> SQL Editor -> New Query -> Run
-- ==========================================================

DO $$
DECLARE
  v_source_id UUID;
  v_card_id UUID;
  v_kw_id UUID;
  v_itil_id UUID := 'de314e91-1ec3-47a1-8176-6b02942f08e9';
  v_iso_id UUID := 'dd242b09-57f5-4bbb-83ba-367220e84046';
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

  -- --------------------------------------------------------
  -- Ficha 1: AF-ITIL-INC-001 (Restauración del servicio)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-INC-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-INC-001',
      'Restauración del servicio',
      v_itil_id,
      v_source_id,
      'Gestión de incidentes',
      'ITIL 4 — Práctica de Gestión de Incidentes (Sección 4.2)',
      'Minimizar el impacto negativo en el negocio restaurando la operación normal del servicio en el menor tiempo posible.',
      ARRAY['Procedimiento documentado de registro, clasificación y priorización de incidentes.', 'Registros de tickets en mesa de ayuda con asignación de impacto y urgencia.', 'Evidencias de escalamiento funcional o jerárquico según reglas predefinidas.', 'Métricas y reportes de cumplimiento de tiempos de respuesta y resolución (SLA).']::text[],
      'Inspección documental y muestreo: Revisar tickets cerrados y comprobar que la priorización y los tiempos de atención cumplieron los criterios de SLA establecidos.',
      'Interrupción prolongada de operaciones críticas y degradación de la calidad del servicio por demoras en la atención.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Restauración del servicio',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'ITIL 4 — Práctica de Gestión de Incidentes (Sección 4.2)',
      control_objective = 'Minimizar el impacto negativo en el negocio restaurando la operación normal del servicio en el menor tiempo posible.',
      expected_evidence = ARRAY['Procedimiento documentado de registro, clasificación y priorización de incidentes.', 'Registros de tickets en mesa de ayuda con asignación de impacto y urgencia.', 'Evidencias de escalamiento funcional o jerárquico según reglas predefinidas.', 'Métricas y reportes de cumplimiento de tiempos de respuesta y resolución (SLA).']::text[],
      audit_test = 'Inspección documental y muestreo: Revisar tickets cerrados y comprobar que la priorización y los tiempos de atención cumplieron los criterios de SLA establecidos.',
      associated_risk = 'Interrupción prolongada de operaciones críticas y degradación de la calidad del servicio por demoras en la atención.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Restauración del servicio');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Restauración del servicio', ARRAY['Restablecimiento de servicio', 'Recuperación operativa', 'Gestión de fallas', 'Atención de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Restauración del servicio', 'Restablecimiento de servicio, Recuperación operativa, Gestión de fallas, Atención de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Incidente');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Incidente', ARRAY['Restablecimiento de servicio', 'Recuperación operativa', 'Gestión de fallas', 'Atención de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Incidente', 'Restablecimiento de servicio, Recuperación operativa, Gestión de fallas, Atención de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Priorización (impacto/urgencia)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Priorización (impacto/urgencia)', ARRAY['Restablecimiento de servicio', 'Recuperación operativa', 'Gestión de fallas', 'Atención de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Priorización (impacto/urgencia)', 'Restablecimiento de servicio, Recuperación operativa, Gestión de fallas, Atención de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Escalamiento');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Escalamiento', ARRAY['Restablecimiento de servicio', 'Recuperación operativa', 'Gestión de fallas', 'Atención de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Escalamiento', 'Restablecimiento de servicio, Recuperación operativa, Gestión de fallas, Atención de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Clasificación');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Clasificación', ARRAY['Restablecimiento de servicio', 'Recuperación operativa', 'Gestión de fallas', 'Atención de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Clasificación', 'Restablecimiento de servicio, Recuperación operativa, Gestión de fallas, Atención de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 2: AF-ITIL-INC-002 (Incidentes mayores)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-INC-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-INC-002',
      'Incidentes mayores',
      v_itil_id,
      v_source_id,
      'Gestión de incidentes',
      'ITIL 4 — Práctica de Gestión de Incidentes: Incidentes Mayores (Sección 4.2)',
      'Garantizar una respuesta técnica y comunicacional coordinada, prioritaria e inmediata ante interrupciones de impacto severo.',
      ARRAY['Procedimiento o plan formalizado para la atención de incidentes mayores.', 'Actas de conformación del comité o equipo técnico de crisis.', 'Bitácoras de comunicación continua enviadas a los interesados durante la contingencia.', 'Informes de autopsia técnica (post-mortem) y registro de lecciones aprendidas.']::text[],
      'Inspección documental y prueba de recorrido: Seleccionar incidentes mayores del periodo y verificar la activación del plan de crisis y la elaboración del informe post-mortem.',
      'Falta de liderazgo y caos comunicacional en crisis, extendiendo la indisponibilidad y ocasionando daños reputacionales graves.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Incidentes mayores',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'ITIL 4 — Práctica de Gestión de Incidentes: Incidentes Mayores (Sección 4.2)',
      control_objective = 'Garantizar una respuesta técnica y comunicacional coordinada, prioritaria e inmediata ante interrupciones de impacto severo.',
      expected_evidence = ARRAY['Procedimiento o plan formalizado para la atención de incidentes mayores.', 'Actas de conformación del comité o equipo técnico de crisis.', 'Bitácoras de comunicación continua enviadas a los interesados durante la contingencia.', 'Informes de autopsia técnica (post-mortem) y registro de lecciones aprendidas.']::text[],
      audit_test = 'Inspección documental y prueba de recorrido: Seleccionar incidentes mayores del periodo y verificar la activación del plan de crisis y la elaboración del informe post-mortem.',
      associated_risk = 'Falta de liderazgo y caos comunicacional en crisis, extendiendo la indisponibilidad y ocasionando daños reputacionales graves.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Incidentes mayores');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Incidentes mayores', ARRAY['Major incidents', 'Incidentes críticos', 'Gestión de crisis de TI', 'Fallas de alto impacto']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Incidentes mayores', 'Major incidents, Incidentes críticos, Gestión de crisis de TI, Fallas de alto impacto';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Impacto crítico');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Impacto crítico', ARRAY['Major incidents', 'Incidentes críticos', 'Gestión de crisis de TI', 'Fallas de alto impacto']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Impacto crítico', 'Major incidents, Incidentes críticos, Gestión de crisis de TI, Fallas de alto impacto';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Plan específico');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Plan específico', ARRAY['Major incidents', 'Incidentes críticos', 'Gestión de crisis de TI', 'Fallas de alto impacto']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Plan específico', 'Major incidents, Incidentes críticos, Gestión de crisis de TI, Fallas de alto impacto';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Equipo dedicado');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Equipo dedicado', ARRAY['Major incidents', 'Incidentes críticos', 'Gestión de crisis de TI', 'Fallas de alto impacto']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Equipo dedicado', 'Major incidents, Incidentes críticos, Gestión de crisis de TI, Fallas de alto impacto';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Gestión de crisis');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Gestión de crisis', ARRAY['Major incidents', 'Incidentes críticos', 'Gestión de crisis de TI', 'Fallas de alto impacto']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Gestión de crisis', 'Major incidents, Incidentes críticos, Gestión de crisis de TI, Fallas de alto impacto';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 3: AF-ITIL-PRB-001 (Análisis de causa raíz)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-PRB-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-PRB-001',
      'Análisis de causa raíz',
      v_itil_id,
      v_source_id,
      'Gestión de problemas',
      'ITIL 4 — Práctica de Gestión de Problemas (Sección 4.2)',
      'Reducir la probabilidad y el impacto de incidentes identificando las causas reales o potenciales de las fallas.',
      ARRAY['Procedimiento documentado de identificación y control de problemas.', 'Expedientes de problemas con registros de análisis de causa raíz (RCA).', 'Reportes de tendencias de incidentes recurrentes vinculados a problemas abiertos.']::text[],
      'Indagación y cotejo de registros: Analizar tendencias de tickets de incidentes repetitivos y verificar la apertura de expedientes de problemas y la validez técnica del análisis de causa raíz.',
      'Recurrencia crónica de fallas operativas no resueltas de raíz, incrementando costos de soporte y degradando el servicio.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Análisis de causa raíz',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de problemas',
      reference_text = 'ITIL 4 — Práctica de Gestión de Problemas (Sección 4.2)',
      control_objective = 'Reducir la probabilidad y el impacto de incidentes identificando las causas reales o potenciales de las fallas.',
      expected_evidence = ARRAY['Procedimiento documentado de identificación y control de problemas.', 'Expedientes de problemas con registros de análisis de causa raíz (RCA).', 'Reportes de tendencias de incidentes recurrentes vinculados a problemas abiertos.']::text[],
      audit_test = 'Indagación y cotejo de registros: Analizar tendencias de tickets de incidentes repetitivos y verificar la apertura de expedientes de problemas y la validez técnica del análisis de causa raíz.',
      associated_risk = 'Recurrencia crónica de fallas operativas no resueltas de raíz, incrementando costos de soporte y degradando el servicio.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Análisis de causa raíz');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Análisis de causa raíz', ARRAY['Root Cause Analysis (RCA)', 'Investigación de problemas', 'Control de problemas', 'Identificación de causas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Análisis de causa raíz', 'Root Cause Analysis (RCA), Investigación de problemas, Control de problemas, Identificación de causas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Problema');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Problema', ARRAY['Root Cause Analysis (RCA)', 'Investigación de problemas', 'Control de problemas', 'Identificación de causas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Problema', 'Root Cause Analysis (RCA), Investigación de problemas, Control de problemas, Identificación de causas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Identificación de problemas');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Identificación de problemas', ARRAY['Root Cause Analysis (RCA)', 'Investigación de problemas', 'Control de problemas', 'Identificación de causas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Identificación de problemas', 'Root Cause Analysis (RCA), Investigación de problemas, Control de problemas, Identificación de causas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Control de problemas');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de problemas', ARRAY['Root Cause Analysis (RCA)', 'Investigación de problemas', 'Control de problemas', 'Identificación de causas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de problemas', 'Root Cause Analysis (RCA), Investigación de problemas, Control de problemas, Identificación de causas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Tendencia de fallas');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Tendencia de fallas', ARRAY['Root Cause Analysis (RCA)', 'Investigación de problemas', 'Control de problemas', 'Identificación de causas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Tendencia de fallas', 'Root Cause Analysis (RCA), Investigación de problemas, Control de problemas, Identificación de causas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 4: AF-ITIL-PRB-002 (Error conocido)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-PRB-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-PRB-002',
      'Error conocido',
      v_itil_id,
      v_source_id,
      'Gestión de problemas',
      'ITIL 4 — Práctica de Gestión de Problemas: Control de Errores (Sección 4.2)',
      'Mantener documentadas y disponibles soluciones temporales eficaces para problemas diagnosticados cuya solución definitiva está pendiente.',
      ARRAY['Repositorio centralizado de Errores Conocidos (Known Error Database - KEDB).', 'Fichas técnicas de soluciones alternativas (workarounds) publicadas para soporte.', 'Registros de tickets resueltos aplicando las soluciones alternativas documentadas.']::text[],
      'Inspección de base de conocimiento: Muestrear registros de errores conocidos y comprobar que los workarounds estén vigentes, aprobados y sean aplicados por la mesa de ayuda.',
      'Duplicación de esfuerzos técnicos e incremento en los tiempos de respuesta por no reutilizar soluciones temporales ya identificadas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Error conocido',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de problemas',
      reference_text = 'ITIL 4 — Práctica de Gestión de Problemas: Control de Errores (Sección 4.2)',
      control_objective = 'Mantener documentadas y disponibles soluciones temporales eficaces para problemas diagnosticados cuya solución definitiva está pendiente.',
      expected_evidence = ARRAY['Repositorio centralizado de Errores Conocidos (Known Error Database - KEDB).', 'Fichas técnicas de soluciones alternativas (workarounds) publicadas para soporte.', 'Registros de tickets resueltos aplicando las soluciones alternativas documentadas.']::text[],
      audit_test = 'Inspección de base de conocimiento: Muestrear registros de errores conocidos y comprobar que los workarounds estén vigentes, aprobados y sean aplicados por la mesa de ayuda.',
      associated_risk = 'Duplicación de esfuerzos técnicos e incremento en los tiempos de respuesta por no reutilizar soluciones temporales ya identificadas.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Error conocido');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Error conocido', ARRAY['Known Error Record', 'Solución temporal', 'Workaround', 'Registro de error conocido']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Error conocido', 'Known Error Record, Solución temporal, Workaround, Registro de error conocido';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Solución alternativa (workaround)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Solución alternativa (workaround)', ARRAY['Known Error Record', 'Solución temporal', 'Workaround', 'Registro de error conocido']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Solución alternativa (workaround)', 'Known Error Record, Solución temporal, Workaround, Registro de error conocido';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Control de errores');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de errores', ARRAY['Known Error Record', 'Solución temporal', 'Workaround', 'Registro de error conocido']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de errores', 'Known Error Record, Solución temporal, Workaround, Registro de error conocido';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Base de conocimiento');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Base de conocimiento', ARRAY['Known Error Record', 'Solución temporal', 'Workaround', 'Registro de error conocido']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Base de conocimiento', 'Known Error Record, Solución temporal, Workaround, Registro de error conocido';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Mitigación');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Mitigación', ARRAY['Known Error Record', 'Solución temporal', 'Workaround', 'Registro de error conocido']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Mitigación', 'Known Error Record, Solución temporal, Workaround, Registro de error conocido';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 5: AF-ITIL-CHG-001 (Tipificación de cambios)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-CHG-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-CHG-001',
      'Tipificación de cambios',
      v_itil_id,
      v_source_id,
      'Habilitación del cambio',
      'ITIL 4 — Práctica de Habilitación del Cambio (Sección 4.2)',
      'Maximizar los cambios exitosos clasificándolos y evaluando sus riesgos antes de su implementación en producción.',
      ARRAY['Procedimiento con criterios de clasificación de cambios: estándar, normal y de emergencia.', 'Catálogo formal de cambios estándar preautorizados y de bajo riesgo.', 'Solicitudes de cambio normal (RFC) con matriz de evaluación de riesgos.', 'Registros de justificación y autorización expedita de cambios de emergencia.']::text[],
      'Muestreo y verificación: Examinar cambios ejecutados como estándar y de emergencia para constatar que cumplieron los criterios y no eludieron la evaluación de riesgos.',
      'Paso a producción de modificaciones no controladas o abuso de la vía de emergencia, provocando caídas no programadas de servicios.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Tipificación de cambios',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Habilitación del cambio',
      reference_text = 'ITIL 4 — Práctica de Habilitación del Cambio (Sección 4.2)',
      control_objective = 'Maximizar los cambios exitosos clasificándolos y evaluando sus riesgos antes de su implementación en producción.',
      expected_evidence = ARRAY['Procedimiento con criterios de clasificación de cambios: estándar, normal y de emergencia.', 'Catálogo formal de cambios estándar preautorizados y de bajo riesgo.', 'Solicitudes de cambio normal (RFC) con matriz de evaluación de riesgos.', 'Registros de justificación y autorización expedita de cambios de emergencia.']::text[],
      audit_test = 'Muestreo y verificación: Examinar cambios ejecutados como estándar y de emergencia para constatar que cumplieron los criterios y no eludieron la evaluación de riesgos.',
      associated_risk = 'Paso a producción de modificaciones no controladas o abuso de la vía de emergencia, provocando caídas no programadas de servicios.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Tipificación de cambios');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Tipificación de cambios', ARRAY['Clasificación de cambios', 'Cambios estándar, normales y emergencia', 'Change enablement types', 'Categorización de RFC']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Tipificación de cambios', 'Clasificación de cambios, Cambios estándar, normales y emergencia, Change enablement types, Categorización de RFC';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Cambio estándar');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cambio estándar', ARRAY['Clasificación de cambios', 'Cambios estándar, normales y emergencia', 'Change enablement types', 'Categorización de RFC']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cambio estándar', 'Clasificación de cambios, Cambios estándar, normales y emergencia, Change enablement types, Categorización de RFC';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Cambio normal');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cambio normal', ARRAY['Clasificación de cambios', 'Cambios estándar, normales y emergencia', 'Change enablement types', 'Categorización de RFC']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cambio normal', 'Clasificación de cambios, Cambios estándar, normales y emergencia, Change enablement types, Categorización de RFC';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Cambio de emergencia');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cambio de emergencia', ARRAY['Clasificación de cambios', 'Cambios estándar, normales y emergencia', 'Change enablement types', 'Categorización de RFC']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cambio de emergencia', 'Clasificación de cambios, Cambios estándar, normales y emergencia, Change enablement types, Categorización de RFC';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Evaluación de riesgos');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Evaluación de riesgos', ARRAY['Clasificación de cambios', 'Cambios estándar, normales y emergencia', 'Change enablement types', 'Categorización de RFC']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Evaluación de riesgos', 'Clasificación de cambios, Cambios estándar, normales y emergencia, Change enablement types, Categorización de RFC';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 6: AF-ITIL-CHG-002 (Autoridad de cambio)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-CHG-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-CHG-002',
      'Autoridad de cambio',
      v_itil_id,
      v_source_id,
      'Habilitación del cambio',
      'ITIL 4 — Práctica de Habilitación del Cambio: Gobernanza (Sección 4.2)',
      'Asegurar que cada cambio sea aprobado por la autoridad designada y coordinado en un calendario oficial para evitar conflictos.',
      ARRAY['Matriz de delegación de autoridad de cambio (roles, líderes técnicos o comité CAB).', 'Calendario de cambios programados publicado y comunicado.', 'Registros de aprobación explícita firmados o validados antes del despliegue.']::text[],
      'Inspección de registros de auditoría: Cruzar una muestra de cambios desplegados contra el calendario y verificar que cuenten con aprobación previa de la autoridad facultada.',
      'Conflictos operativos entre despliegues concurrentes y degradación de servicios por cambios autorizados indebidamente.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Autoridad de cambio',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Habilitación del cambio',
      reference_text = 'ITIL 4 — Práctica de Habilitación del Cambio: Gobernanza (Sección 4.2)',
      control_objective = 'Asegurar que cada cambio sea aprobado por la autoridad designada y coordinado en un calendario oficial para evitar conflictos.',
      expected_evidence = ARRAY['Matriz de delegación de autoridad de cambio (roles, líderes técnicos o comité CAB).', 'Calendario de cambios programados publicado y comunicado.', 'Registros de aprobación explícita firmados o validados antes del despliegue.']::text[],
      audit_test = 'Inspección de registros de auditoría: Cruzar una muestra de cambios desplegados contra el calendario y verificar que cuenten con aprobación previa de la autoridad facultada.',
      associated_risk = 'Conflictos operativos entre despliegues concurrentes y degradación de servicios por cambios autorizados indebidamente.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Autoridad de cambio');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Autoridad de cambio', ARRAY['Change Authority', 'Comité de cambios (CAB)', 'Aprobación de cambios', 'Calendario de cambios (Change schedule)']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Autoridad de cambio', 'Change Authority, Comité de cambios (CAB), Aprobación de cambios, Calendario de cambios (Change schedule)';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Calendario de cambios');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Calendario de cambios', ARRAY['Change Authority', 'Comité de cambios (CAB)', 'Aprobación de cambios', 'Calendario de cambios (Change schedule)']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Calendario de cambios', 'Change Authority, Comité de cambios (CAB), Aprobación de cambios, Calendario de cambios (Change schedule)';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Aprobación de cambios');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Aprobación de cambios', ARRAY['Change Authority', 'Comité de cambios (CAB)', 'Aprobación de cambios', 'Calendario de cambios (Change schedule)']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Aprobación de cambios', 'Change Authority, Comité de cambios (CAB), Aprobación de cambios, Calendario de cambios (Change schedule)';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Delegación de autoridad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Delegación de autoridad', ARRAY['Change Authority', 'Comité de cambios (CAB)', 'Aprobación de cambios', 'Calendario de cambios (Change schedule)']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Delegación de autoridad', 'Change Authority, Comité de cambios (CAB), Aprobación de cambios, Calendario de cambios (Change schedule)';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Gobernanza');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Gobernanza', ARRAY['Change Authority', 'Comité de cambios (CAB)', 'Aprobación de cambios', 'Calendario de cambios (Change schedule)']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Gobernanza', 'Change Authority, Comité de cambios (CAB), Aprobación de cambios, Calendario de cambios (Change schedule)';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 7: AF-ISO-INC-001 (Requisito de gestión de incidentes)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ISO-INC-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ISO-INC-001',
      'Requisito de gestión de incidentes',
      v_iso_id,
      v_source_id,
      'Gestión de incidentes',
      'ISO/IEC 20000-1:2018 — Cláusula 8.6.1 (Gestión de incidentes)',
      'Registrar, clasificar, priorizar y resolver de manera controlada todos los incidentes según los requisitos normativos del SGS.',
      ARRAY['Procedimiento documentado aprobado para el tratamiento de incidentes (8.6.1).', 'Registros de incidentes conservados como evidencia de conformidad (7.5, 8.6.1).', 'Criterios de priorización documentados en función del impacto en el servicio.']::text[],
      'Inspección documental y re-ejecución: Evaluar la información documentada del proceso de incidentes y comprobar que el flujo operativo cumpla cada etapa exigida por el SGS.',
      'No conformidad en auditorías de certificación externa por carencia de información documentada auditable del SGS.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Requisito de gestión de incidentes',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'ISO/IEC 20000-1:2018 — Cláusula 8.6.1 (Gestión de incidentes)',
      control_objective = 'Registrar, clasificar, priorizar y resolver de manera controlada todos los incidentes según los requisitos normativos del SGS.',
      expected_evidence = ARRAY['Procedimiento documentado aprobado para el tratamiento de incidentes (8.6.1).', 'Registros de incidentes conservados como evidencia de conformidad (7.5, 8.6.1).', 'Criterios de priorización documentados en función del impacto en el servicio.']::text[],
      audit_test = 'Inspección documental y re-ejecución: Evaluar la información documentada del proceso de incidentes y comprobar que el flujo operativo cumpla cada etapa exigida por el SGS.',
      associated_risk = 'No conformidad en auditorías de certificación externa por carencia de información documentada auditable del SGS.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Subcláusula 8.6.1');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.6.1', ARRAY['Cláusula 8.6.1', 'Requisito SGS incidentes', 'Conformidad de incidentes', 'Atención auditable de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.6.1', 'Cláusula 8.6.1, Requisito SGS incidentes, Conformidad de incidentes, Atención auditable de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Registro auditable');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Registro auditable', ARRAY['Cláusula 8.6.1', 'Requisito SGS incidentes', 'Conformidad de incidentes', 'Atención auditable de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Registro auditable', 'Cláusula 8.6.1, Requisito SGS incidentes, Conformidad de incidentes, Atención auditable de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Cumplimiento del SGS');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cumplimiento del SGS', ARRAY['Cláusula 8.6.1', 'Requisito SGS incidentes', 'Conformidad de incidentes', 'Atención auditable de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cumplimiento del SGS', 'Cláusula 8.6.1, Requisito SGS incidentes, Conformidad de incidentes, Atención auditable de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Criterios de cierre');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Criterios de cierre', ARRAY['Cláusula 8.6.1', 'Requisito SGS incidentes', 'Conformidad de incidentes', 'Atención auditable de incidentes']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Criterios de cierre', 'Cláusula 8.6.1, Requisito SGS incidentes, Conformidad de incidentes, Atención auditable de incidentes';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 8: AF-ISO-INC-002 (Incidentes y evaluación del desempeño)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ISO-INC-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ISO-INC-002',
      'Incidentes y evaluación del desempeño',
      v_iso_id,
      v_source_id,
      'Gestión de incidentes',
      'ISO/IEC 20000-1:2018 — Cláusulas 8.6.1, 9.4 y 10.1 (Desempeño y mejora)',
      'Monitorear métricas de incidentes para evaluar el desempeño de los servicios y alimentar las acciones correctivas del SGS.',
      ARRAY['Informes periódicos de desempeño de servicios con estadísticas de incidentes (9.4).', 'Planes de acción correctiva derivados de incidentes graves o reiterados (10.1).', 'Registros de evaluación de eficacia de las acciones correctivas cerradas.']::text[],
      'Inspección y cotejo: Cruzar los informes de servicio (9.4) con las fallas registradas y validar la apertura y seguimiento de acciones correctivas conforme a la cláusula 10.1.',
      'Desconexión del ciclo de mejora continua (PDCA), generando hallazgos de auditoría por falta de evaluación del desempeño del SGS.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Incidentes y evaluación del desempeño',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'ISO/IEC 20000-1:2018 — Cláusulas 8.6.1, 9.4 y 10.1 (Desempeño y mejora)',
      control_objective = 'Monitorear métricas de incidentes para evaluar el desempeño de los servicios y alimentar las acciones correctivas del SGS.',
      expected_evidence = ARRAY['Informes periódicos de desempeño de servicios con estadísticas de incidentes (9.4).', 'Planes de acción correctiva derivados de incidentes graves o reiterados (10.1).', 'Registros de evaluación de eficacia de las acciones correctivas cerradas.']::text[],
      audit_test = 'Inspección y cotejo: Cruzar los informes de servicio (9.4) con las fallas registradas y validar la apertura y seguimiento de acciones correctivas conforme a la cláusula 10.1.',
      associated_risk = 'Desconexión del ciclo de mejora continua (PDCA), generando hallazgos de auditoría por falta de evaluación del desempeño del SGS.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Subcláusula 8.6.1');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.6.1', ARRAY['Métricas de incidentes SGS', 'Informes del servicio 9.4', 'Acción correctiva incidentes 10.1', 'Auditoría de desempeño 9.1']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.6.1', 'Métricas de incidentes SGS, Informes del servicio 9.4, Acción correctiva incidentes 10.1, Auditoría de desempeño 9.1';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Informes del servicio (9.4)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Informes del servicio (9.4)', ARRAY['Métricas de incidentes SGS', 'Informes del servicio 9.4', 'Acción correctiva incidentes 10.1', 'Auditoría de desempeño 9.1']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Informes del servicio (9.4)', 'Métricas de incidentes SGS, Informes del servicio 9.4, Acción correctiva incidentes 10.1, Auditoría de desempeño 9.1';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('No conformidad y acción correctiva (10.1)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'No conformidad y acción correctiva (10.1)', ARRAY['Métricas de incidentes SGS', 'Informes del servicio 9.4', 'Acción correctiva incidentes 10.1', 'Auditoría de desempeño 9.1']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'No conformidad y acción correctiva (10.1)', 'Métricas de incidentes SGS, Informes del servicio 9.4, Acción correctiva incidentes 10.1, Auditoría de desempeño 9.1';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Auditoría interna (9.2)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Auditoría interna (9.2)', ARRAY['Métricas de incidentes SGS', 'Informes del servicio 9.4', 'Acción correctiva incidentes 10.1', 'Auditoría de desempeño 9.1']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Auditoría interna (9.2)', 'Métricas de incidentes SGS, Informes del servicio 9.4, Acción correctiva incidentes 10.1, Auditoría de desempeño 9.1';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 9: AF-ISO-PRB-001 (Requisito de gestión de problemas)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ISO-PRB-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ISO-PRB-001',
      'Requisito de gestión de problemas',
      v_iso_id,
      v_source_id,
      'Gestión de problemas',
      'ISO/IEC 20000-1:2018 — Cláusula 8.6.3 (Gestión de problemas)',
      'Identificar las causas de los incidentes y definir soluciones temporales y definitivas para prevenir su recurrencia en el SGS.',
      ARRAY['Procedimiento documentado del proceso de gestión de problemas (8.6.3).', 'Registros de análisis de causa raíz y acciones preventivas implementadas.', 'Registro de soluciones temporales puestas a disposición de los usuarios.']::text[],
      'Inspección de expedientes: Muestrear problemas concluidos y verificar la existencia de evidencia documentada sobre el análisis de causa y la efectividad de las soluciones.',
      'No conformidad de certificación por falta de tratamiento metódico y auditable sobre las causas originarias de las fallas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Requisito de gestión de problemas',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Gestión de problemas',
      reference_text = 'ISO/IEC 20000-1:2018 — Cláusula 8.6.3 (Gestión de problemas)',
      control_objective = 'Identificar las causas de los incidentes y definir soluciones temporales y definitivas para prevenir su recurrencia en el SGS.',
      expected_evidence = ARRAY['Procedimiento documentado del proceso de gestión de problemas (8.6.3).', 'Registros de análisis de causa raíz y acciones preventivas implementadas.', 'Registro de soluciones temporales puestas a disposición de los usuarios.']::text[],
      audit_test = 'Inspección de expedientes: Muestrear problemas concluidos y verificar la existencia de evidencia documentada sobre el análisis de causa y la efectividad de las soluciones.',
      associated_risk = 'No conformidad de certificación por falta de tratamiento metódico y auditable sobre las causas originarias de las fallas.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Subcláusula 8.6.3');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.6.3', ARRAY['Cláusula 8.6.3', 'Requisito SGS problemas', 'Auditoría de causa raíz', 'Tratamiento obligatorio de problemas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.6.3', 'Cláusula 8.6.3, Requisito SGS problemas, Auditoría de causa raíz, Tratamiento obligatorio de problemas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Causa raíz obligatoria');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Causa raíz obligatoria', ARRAY['Cláusula 8.6.3', 'Requisito SGS problemas', 'Auditoría de causa raíz', 'Tratamiento obligatorio de problemas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Causa raíz obligatoria', 'Cláusula 8.6.3, Requisito SGS problemas, Auditoría de causa raíz, Tratamiento obligatorio de problemas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Soluciones temporales');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Soluciones temporales', ARRAY['Cláusula 8.6.3', 'Requisito SGS problemas', 'Auditoría de causa raíz', 'Tratamiento obligatorio de problemas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Soluciones temporales', 'Cláusula 8.6.3, Requisito SGS problemas, Auditoría de causa raíz, Tratamiento obligatorio de problemas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Información documentada');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Información documentada', ARRAY['Cláusula 8.6.3', 'Requisito SGS problemas', 'Auditoría de causa raíz', 'Tratamiento obligatorio de problemas']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Información documentada', 'Cláusula 8.6.3, Requisito SGS problemas, Auditoría de causa raíz, Tratamiento obligatorio de problemas';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 10: AF-ISO-CHG-001 (Requisito de gestión del cambio)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ISO-CHG-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ISO-CHG-001',
      'Requisito de gestión del cambio',
      v_iso_id,
      v_source_id,
      'Habilitación del cambio',
      'ISO/IEC 20000-1:2018 — Cláusula 8.5.1 (Gestión del cambio)',
      'Evaluar el impacto, autorizar previamente y revisar de manera controlada todo cambio en los servicios y componentes del SGS.',
      ARRAY['Política y procedimiento documentado de gestión del cambio (8.5.1).', 'Registros de evaluación de riesgos, impacto y dependencias para cada cambio.', 'Evidencias de autorización formal previa al despliegue.', 'Registros de revisión posterior a la implementación (PIR).']::text[],
      'Prueba de recorrido de punta a punta: Tomar una muestra de cambios desplegados y verificar registros de solicitud, análisis de riesgos, autorización y revisión posterior.',
      'No conformidad mayor y fallas severas en producción por ejecución de cambios al margen de los controles del SGS.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Requisito de gestión del cambio',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Habilitación del cambio',
      reference_text = 'ISO/IEC 20000-1:2018 — Cláusula 8.5.1 (Gestión del cambio)',
      control_objective = 'Evaluar el impacto, autorizar previamente y revisar de manera controlada todo cambio en los servicios y componentes del SGS.',
      expected_evidence = ARRAY['Política y procedimiento documentado de gestión del cambio (8.5.1).', 'Registros de evaluación de riesgos, impacto y dependencias para cada cambio.', 'Evidencias de autorización formal previa al despliegue.', 'Registros de revisión posterior a la implementación (PIR).']::text[],
      audit_test = 'Prueba de recorrido de punta a punta: Tomar una muestra de cambios desplegados y verificar registros de solicitud, análisis de riesgos, autorización y revisión posterior.',
      associated_risk = 'No conformidad mayor y fallas severas en producción por ejecución de cambios al margen de los controles del SGS.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Subcláusula 8.5.1');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.5.1', ARRAY['Cláusula 8.5.1', 'Control de cambios SGS', 'Aprobación obligatoria de cambios', 'Transición y diseño del servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Subcláusula 8.5.1', 'Cláusula 8.5.1, Control de cambios SGS, Aprobación obligatoria de cambios, Transición y diseño del servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Autorización obligatoria');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Autorización obligatoria', ARRAY['Cláusula 8.5.1', 'Control de cambios SGS', 'Aprobación obligatoria de cambios', 'Transición y diseño del servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Autorización obligatoria', 'Cláusula 8.5.1, Control de cambios SGS, Aprobación obligatoria de cambios, Transición y diseño del servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Evaluación de riesgos del cambio');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Evaluación de riesgos del cambio', ARRAY['Cláusula 8.5.1', 'Control de cambios SGS', 'Aprobación obligatoria de cambios', 'Transición y diseño del servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Evaluación de riesgos del cambio', 'Cláusula 8.5.1, Control de cambios SGS, Aprobación obligatoria de cambios, Transición y diseño del servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Transición del servicio');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Transición del servicio', ARRAY['Cláusula 8.5.1', 'Control de cambios SGS', 'Aprobación obligatoria de cambios', 'Transición y diseño del servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Transición del servicio', 'Cláusula 8.5.1, Control de cambios SGS, Aprobación obligatoria de cambios, Transición y diseño del servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 11: AF-ITIL-SEC-001 (Tríada de seguridad (CID))
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-SEC-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-SEC-001',
      'Tríada de seguridad (CID)',
      v_itil_id,
      v_source_id,
      'Seguridad de la información',
      'ITIL 4 — Práctica de Gestión de Seguridad de la Información (Sección 4.3)',
      'Salvaguardar la información institucional preservando su confidencialidad, integridad y disponibilidad según los requerimientos del negocio.',
      ARRAY['Política general de seguridad de la información aprobada por la dirección.', 'Criterios y procedimientos de clasificación y etiquetado de activos de información.', 'Matriz o registro de riesgos de seguridad de la información evaluados.']::text[],
      'Inspección documental: Revisar la política de seguridad vigente, su formalización directiva y su alineación con los acuerdos de nivel de servicio (SLA).',
      'Fuga de datos confidenciales, alteración no autorizada de registros o parálisis operativa por vulnerabilidades no gestionadas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Tríada de seguridad (CID)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Seguridad de la información',
      reference_text = 'ITIL 4 — Práctica de Gestión de Seguridad de la Información (Sección 4.3)',
      control_objective = 'Salvaguardar la información institucional preservando su confidencialidad, integridad y disponibilidad según los requerimientos del negocio.',
      expected_evidence = ARRAY['Política general de seguridad de la información aprobada por la dirección.', 'Criterios y procedimientos de clasificación y etiquetado de activos de información.', 'Matriz o registro de riesgos de seguridad de la información evaluados.']::text[],
      audit_test = 'Inspección documental: Revisar la política de seguridad vigente, su formalización directiva y su alineación con los acuerdos de nivel de servicio (SLA).',
      associated_risk = 'Fuga de datos confidenciales, alteración no autorizada de registros o parálisis operativa por vulnerabilidades no gestionadas.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Tríada de seguridad (CID)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Tríada de seguridad (CID)', ARRAY['Confidencialidad, Integridad y Disponibilidad', 'CIA Triad', 'Seguridad de la información ITIL', 'Garantía de seguridad']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Tríada de seguridad (CID)', 'Confidencialidad, Integridad y Disponibilidad, CIA Triad, Seguridad de la información ITIL, Garantía de seguridad';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Confidencialidad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Confidencialidad', ARRAY['Confidencialidad, Integridad y Disponibilidad', 'CIA Triad', 'Seguridad de la información ITIL', 'Garantía de seguridad']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Confidencialidad', 'Confidencialidad, Integridad y Disponibilidad, CIA Triad, Seguridad de la información ITIL, Garantía de seguridad';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Integridad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Integridad', ARRAY['Confidencialidad, Integridad y Disponibilidad', 'CIA Triad', 'Seguridad de la información ITIL', 'Garantía de seguridad']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Integridad', 'Confidencialidad, Integridad y Disponibilidad, CIA Triad, Seguridad de la información ITIL, Garantía de seguridad';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Disponibilidad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Disponibilidad', ARRAY['Confidencialidad, Integridad y Disponibilidad', 'CIA Triad', 'Seguridad de la información ITIL', 'Garantía de seguridad']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Disponibilidad', 'Confidencialidad, Integridad y Disponibilidad, CIA Triad, Seguridad de la información ITIL, Garantía de seguridad';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Garantía (warranty)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Garantía (warranty)', ARRAY['Confidencialidad, Integridad y Disponibilidad', 'CIA Triad', 'Seguridad de la información ITIL', 'Garantía de seguridad']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Garantía (warranty)', 'Confidencialidad, Integridad y Disponibilidad, CIA Triad, Seguridad de la información ITIL, Garantía de seguridad';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 12: AF-ITIL-SEC-002 (Control de accesos)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-SEC-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-SEC-002',
      'Control de accesos',
      v_itil_id,
      v_source_id,
      'Seguridad de la información',
      'ITIL 4 — Práctica de Gestión de Seguridad de la Información: Control de Accesos',
      'Restringir el acceso físico y lógico garantizando el principio de privilegio mínimo y la segregación de funciones.',
      ARRAY['Matriz de roles y privilegios de acceso formalizada por sistema y servicio.', 'Formatos o tickets de solicitud, aprobación y deshabilitación de cuentas de usuario.', 'Evidencias de revisiones periódicas de cuentas administrativas y privilegiadas.']::text[],
      'Inspección técnica y muestreo: Verificar cuentas activas con permisos de administrador y comprobar la revocación inmediata de accesos a colaboradores desvinculados.',
      'Acceso no autorizado a datos sensibles y modificaciones indebidas en sistemas productivos por debilidades en la segregación de perfiles.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Control de accesos',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Seguridad de la información',
      reference_text = 'ITIL 4 — Práctica de Gestión de Seguridad de la Información: Control de Accesos',
      control_objective = 'Restringir el acceso físico y lógico garantizando el principio de privilegio mínimo y la segregación de funciones.',
      expected_evidence = ARRAY['Matriz de roles y privilegios de acceso formalizada por sistema y servicio.', 'Formatos o tickets de solicitud, aprobación y deshabilitación de cuentas de usuario.', 'Evidencias de revisiones periódicas de cuentas administrativas y privilegiadas.']::text[],
      audit_test = 'Inspección técnica y muestreo: Verificar cuentas activas con permisos de administrador y comprobar la revocación inmediata de accesos a colaboradores desvinculados.',
      associated_risk = 'Acceso no autorizado a datos sensibles y modificaciones indebidas en sistemas productivos por debilidades en la segregación de perfiles.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Control de accesos');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de accesos', ARRAY['Gestión de accesos e identidades', 'Privilegios mínimos', 'Segregación de funciones TI', 'Permisos de usuario']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de accesos', 'Gestión de accesos e identidades, Privilegios mínimos, Segregación de funciones TI, Permisos de usuario';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Privilegios de usuario');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Privilegios de usuario', ARRAY['Gestión de accesos e identidades', 'Privilegios mínimos', 'Segregación de funciones TI', 'Permisos de usuario']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Privilegios de usuario', 'Gestión de accesos e identidades, Privilegios mínimos, Segregación de funciones TI, Permisos de usuario';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Autenticación');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Autenticación', ARRAY['Gestión de accesos e identidades', 'Privilegios mínimos', 'Segregación de funciones TI', 'Permisos de usuario']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Autenticación', 'Gestión de accesos e identidades, Privilegios mínimos, Segregación de funciones TI, Permisos de usuario';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Mínimo privilegio');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Mínimo privilegio', ARRAY['Gestión de accesos e identidades', 'Privilegios mínimos', 'Segregación de funciones TI', 'Permisos de usuario']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Mínimo privilegio', 'Gestión de accesos e identidades, Privilegios mínimos, Segregación de funciones TI, Permisos de usuario';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Segregación de funciones');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Segregación de funciones', ARRAY['Gestión de accesos e identidades', 'Privilegios mínimos', 'Segregación de funciones TI', 'Permisos de usuario']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Segregación de funciones', 'Gestión de accesos e identidades, Privilegios mínimos, Segregación de funciones TI, Permisos de usuario';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 13: AF-ITIL-SEC-003 (Incidentes de seguridad)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-SEC-003';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-SEC-003',
      'Incidentes de seguridad',
      v_itil_id,
      v_source_id,
      'Seguridad de la información',
      'ITIL 4 — Práctica de Gestión de Seguridad de la Información: Respuesta a Incidentes',
      'Detectar, investigar, contener y mitigar oportunamente eventos y vulnerabilidades para minimizar brechas de seguridad.',
      ARRAY['Procedimiento documentado de respuesta y escalamiento ante incidentes de seguridad.', 'Registros de bitácoras (logs) de monitoreo y alertas de seguridad generadas.', 'Informes de análisis forense, contención y cierre de incidentes de seguridad.']::text[],
      'Inspección de logs y tickets: Muestrear alertas de seguridad del periodo y verificar la trazabilidad de la respuesta, tiempos de contención y contramedidas aplicadas.',
      'Exfiltración masiva de datos y sanciones legales o regulatorias derivadas de una respuesta tardía o inadecuada ante ciberataques.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Incidentes de seguridad',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Seguridad de la información',
      reference_text = 'ITIL 4 — Práctica de Gestión de Seguridad de la Información: Respuesta a Incidentes',
      control_objective = 'Detectar, investigar, contener y mitigar oportunamente eventos y vulnerabilidades para minimizar brechas de seguridad.',
      expected_evidence = ARRAY['Procedimiento documentado de respuesta y escalamiento ante incidentes de seguridad.', 'Registros de bitácoras (logs) de monitoreo y alertas de seguridad generadas.', 'Informes de análisis forense, contención y cierre de incidentes de seguridad.']::text[],
      audit_test = 'Inspección de logs y tickets: Muestrear alertas de seguridad del periodo y verificar la trazabilidad de la respuesta, tiempos de contención y contramedidas aplicadas.',
      associated_risk = 'Exfiltración masiva de datos y sanciones legales o regulatorias derivadas de una respuesta tardía o inadecuada ante ciberataques.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Incidentes de seguridad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Incidentes de seguridad', ARRAY['Brechas de seguridad', 'Security incident management', 'Respuesta a incidentes de seguridad', 'Vulnerabilidades y eventos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Incidentes de seguridad', 'Brechas de seguridad, Security incident management, Respuesta a incidentes de seguridad, Vulnerabilidades y eventos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Brecha de seguridad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Brecha de seguridad', ARRAY['Brechas de seguridad', 'Security incident management', 'Respuesta a incidentes de seguridad', 'Vulnerabilidades y eventos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Brecha de seguridad', 'Brechas de seguridad, Security incident management, Respuesta a incidentes de seguridad, Vulnerabilidades y eventos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Vulnerabilidades');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Vulnerabilidades', ARRAY['Brechas de seguridad', 'Security incident management', 'Respuesta a incidentes de seguridad', 'Vulnerabilidades y eventos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Vulnerabilidades', 'Brechas de seguridad, Security incident management, Respuesta a incidentes de seguridad, Vulnerabilidades y eventos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Respuesta a incidentes');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Respuesta a incidentes', ARRAY['Brechas de seguridad', 'Security incident management', 'Respuesta a incidentes de seguridad', 'Vulnerabilidades y eventos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Respuesta a incidentes', 'Brechas de seguridad, Security incident management, Respuesta a incidentes de seguridad, Vulnerabilidades y eventos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Eventos de seguridad');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Eventos de seguridad', ARRAY['Brechas de seguridad', 'Security incident management', 'Respuesta a incidentes de seguridad', 'Vulnerabilidades y eventos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Eventos de seguridad', 'Brechas de seguridad, Security incident management, Respuesta a incidentes de seguridad, Vulnerabilidades y eventos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 14: AF-ITIL-ITAM-001 (Ciclo de vida de activos)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-ITAM-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-ITAM-001',
      'Ciclo de vida de activos',
      v_itil_id,
      v_source_id,
      'Gestión de activos de TI',
      'ITIL 4 — Práctica de Gestión de Activos de TI (ITAM) (Sección 4.2)',
      'Planificar y controlar integralmente el ciclo de vida de los activos de TI para maximizar el valor y optimizar costos operativos.',
      ARRAY['Política y manual documentado de gestión de activos tecnológicos.', 'Procedimientos de adquisición, asignación, mantenimiento y baja de equipos.', 'Informes de costo total de propiedad (TCO) y amortización de infraestructura.']::text[],
      'Inspección documental: Examinar los procedimientos del ciclo de vida y verificar las autorizaciones formales en las fases de adquisición y disposición final de equipos.',
      'Gastos innecesarios en compras redundantes y pérdida de control sobre activos obsoletos o desincorporados.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Ciclo de vida de activos',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de activos de TI',
      reference_text = 'ITIL 4 — Práctica de Gestión de Activos de TI (ITAM) (Sección 4.2)',
      control_objective = 'Planificar y controlar integralmente el ciclo de vida de los activos de TI para maximizar el valor y optimizar costos operativos.',
      expected_evidence = ARRAY['Política y manual documentado de gestión de activos tecnológicos.', 'Procedimientos de adquisición, asignación, mantenimiento y baja de equipos.', 'Informes de costo total de propiedad (TCO) y amortización de infraestructura.']::text[],
      audit_test = 'Inspección documental: Examinar los procedimientos del ciclo de vida y verificar las autorizaciones formales en las fases de adquisición y disposición final de equipos.',
      associated_risk = 'Gastos innecesarios en compras redundantes y pérdida de control sobre activos obsoletos o desincorporados.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Ciclo de vida de activos');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Ciclo de vida de activos', ARRAY['ITAM lifecycle', 'Ciclo de vida de TI', 'TCO de activos', 'Gestión patrimonial tecnológica']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Ciclo de vida de activos', 'ITAM lifecycle, Ciclo de vida de TI, TCO de activos, Gestión patrimonial tecnológica';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('ITAM');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'ITAM', ARRAY['ITAM lifecycle', 'Ciclo de vida de TI', 'TCO de activos', 'Gestión patrimonial tecnológica']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'ITAM', 'ITAM lifecycle, Ciclo de vida de TI, TCO de activos, Gestión patrimonial tecnológica';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Maximización de valor');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Maximización de valor', ARRAY['ITAM lifecycle', 'Ciclo de vida de TI', 'TCO de activos', 'Gestión patrimonial tecnológica']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Maximización de valor', 'ITAM lifecycle, Ciclo de vida de TI, TCO de activos, Gestión patrimonial tecnológica';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Control de costos');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de costos', ARRAY['ITAM lifecycle', 'Ciclo de vida de TI', 'TCO de activos', 'Gestión patrimonial tecnológica']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de costos', 'ITAM lifecycle, Ciclo de vida de TI, TCO de activos, Gestión patrimonial tecnológica';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Adquisición y retiro');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Adquisición y retiro', ARRAY['ITAM lifecycle', 'Ciclo de vida de TI', 'TCO de activos', 'Gestión patrimonial tecnológica']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Adquisición y retiro', 'ITAM lifecycle, Ciclo de vida de TI, TCO de activos, Gestión patrimonial tecnológica';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 15: AF-ITIL-ITAM-002 (Inventario de activos de TI)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-ITAM-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-ITAM-002',
      'Inventario de activos de TI',
      v_itil_id,
      v_source_id,
      'Gestión de activos de TI',
      'ITIL 4 — Práctica de Gestión de Activos de TI: Inventario (Sección 4.2)',
      'Mantener un inventario preciso, confiable y actualizado de todos los activos de hardware y software que soportan los servicios.',
      ARRAY['Base de datos o repositorio centralizado de inventario de hardware y software.', 'Actas de entrega y recepción de equipos firmadas por los custodios.', 'Reportes de tomas físicas y conciliación periódica de activos tecnológicos.']::text[],
      'Observación física y conciliación de doble vía: Contrastar una muestra de equipos físicos contra el inventario registrado y rastrear activos del inventario en su ubicación física.',
      'Pérdida o sustracción de equipos sin detectar, y distorsión en los reportes financieros y contables de la organización.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Inventario de activos de TI',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de activos de TI',
      reference_text = 'ITIL 4 — Práctica de Gestión de Activos de TI: Inventario (Sección 4.2)',
      control_objective = 'Mantener un inventario preciso, confiable y actualizado de todos los activos de hardware y software que soportan los servicios.',
      expected_evidence = ARRAY['Base de datos o repositorio centralizado de inventario de hardware y software.', 'Actas de entrega y recepción de equipos firmadas por los custodios.', 'Reportes de tomas físicas y conciliación periódica de activos tecnológicos.']::text[],
      audit_test = 'Observación física y conciliación de doble vía: Contrastar una muestra de equipos físicos contra el inventario registrado y rastrear activos del inventario en su ubicación física.',
      associated_risk = 'Pérdida o sustracción de equipos sin detectar, y distorsión en los reportes financieros y contables de la organización.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Inventario de activos de TI');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Inventario de activos de TI', ARRAY['Hardware and software inventory', 'Censo de activos TI', 'Inventario físico y lógico', 'Conciliación de activos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Inventario de activos de TI', 'Hardware and software inventory, Censo de activos TI, Inventario físico y lógico, Conciliación de activos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Activos de hardware');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Activos de hardware', ARRAY['Hardware and software inventory', 'Censo de activos TI', 'Inventario físico y lógico', 'Conciliación de activos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Activos de hardware', 'Hardware and software inventory, Censo de activos TI, Inventario físico y lógico, Conciliación de activos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Activos de software');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Activos de software', ARRAY['Hardware and software inventory', 'Censo de activos TI', 'Inventario físico y lógico', 'Conciliación de activos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Activos de software', 'Hardware and software inventory, Censo de activos TI, Inventario físico y lógico, Conciliación de activos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Localización');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Localización', ARRAY['Hardware and software inventory', 'Censo de activos TI', 'Inventario físico y lógico', 'Conciliación de activos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Localización', 'Hardware and software inventory, Censo de activos TI, Inventario físico y lógico, Conciliación de activos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Conciliación física');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Conciliación física', ARRAY['Hardware and software inventory', 'Censo de activos TI', 'Inventario físico y lógico', 'Conciliación de activos']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Conciliación física', 'Hardware and software inventory, Censo de activos TI, Inventario físico y lógico, Conciliación de activos';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 16: AF-ITIL-ITAM-003 (Cumplimiento de licencias)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-ITAM-003';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-ITAM-003',
      'Cumplimiento de licencias',
      v_itil_id,
      v_source_id,
      'Gestión de activos de TI',
      'ITIL 4 — Práctica de Gestión de Activos de TI: Licenciamiento (SAM)',
      'Controlar el uso de software asegurando el cumplimiento legal y contractual de licencias frente a los fabricantes.',
      ARRAY['Matriz de conciliación de licencias (software instalado vs. licencias adquiridas).', 'Contratos vigentes, facturas y certificados de titularidad de licencias.', 'Reportes de auditorías internas de Software Asset Management (SAM).']::text[],
      'Inspección técnica mediante CAATs: Comparar reportes de software instalado extraídos mediante herramientas de escaneo contra los derechos de uso adquiridos.',
      'Demandas legales y multas millonarias por uso de software no autorizado o pago excesivo por licenciamiento ocioso.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Cumplimiento de licencias',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de activos de TI',
      reference_text = 'ITIL 4 — Práctica de Gestión de Activos de TI: Licenciamiento (SAM)',
      control_objective = 'Controlar el uso de software asegurando el cumplimiento legal y contractual de licencias frente a los fabricantes.',
      expected_evidence = ARRAY['Matriz de conciliación de licencias (software instalado vs. licencias adquiridas).', 'Contratos vigentes, facturas y certificados de titularidad de licencias.', 'Reportes de auditorías internas de Software Asset Management (SAM).']::text[],
      audit_test = 'Inspección técnica mediante CAATs: Comparar reportes de software instalado extraídos mediante herramientas de escaneo contra los derechos de uso adquiridos.',
      associated_risk = 'Demandas legales y multas millonarias por uso de software no autorizado o pago excesivo por licenciamiento ocioso.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Cumplimiento de licencias');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cumplimiento de licencias', ARRAY['Software Asset Management (SAM)', 'Auditoría de software', 'Gestión de licencias', 'Conformidad contractual de licencias']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Cumplimiento de licencias', 'Software Asset Management (SAM), Auditoría de software, Gestión de licencias, Conformidad contractual de licencias';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Software Asset Management (SAM)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Software Asset Management (SAM)', ARRAY['Software Asset Management (SAM)', 'Auditoría de software', 'Gestión de licencias', 'Conformidad contractual de licencias']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Software Asset Management (SAM)', 'Software Asset Management (SAM), Auditoría de software, Gestión de licencias, Conformidad contractual de licencias';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Derecho de uso');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Derecho de uso', ARRAY['Software Asset Management (SAM)', 'Auditoría de software', 'Gestión de licencias', 'Conformidad contractual de licencias']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Derecho de uso', 'Software Asset Management (SAM), Auditoría de software, Gestión de licencias, Conformidad contractual de licencias';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Auditoría de software');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Auditoría de software', ARRAY['Software Asset Management (SAM)', 'Auditoría de software', 'Gestión de licencias', 'Conformidad contractual de licencias']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Auditoría de software', 'Software Asset Management (SAM), Auditoría de software, Gestión de licencias, Conformidad contractual de licencias';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Riesgo legal');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Riesgo legal', ARRAY['Software Asset Management (SAM)', 'Auditoría de software', 'Gestión de licencias', 'Conformidad contractual de licencias']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Riesgo legal', 'Software Asset Management (SAM), Auditoría de software, Gestión de licencias, Conformidad contractual de licencias';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 17: AF-ITIL-CFG-001 (Elemento de configuración (CI))
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-CFG-001';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-CFG-001',
      'Elemento de configuración (CI)',
      v_itil_id,
      v_source_id,
      'Gestión de la configuración del servicio',
      'ITIL 4 — Práctica de Gestión de la Configuración del Servicio (Sección 4.2)',
      'Identificar y clasificar los componentes (CIs) requeridos para prestar un servicio, manteniendo sus atributos normalizados.',
      ARRAY['Criterios formalizados para la identificación y alcance de Elementos de Configuración (CIs).', 'Estructura estandarizada de atributos obligatorios (tipo, versión, responsable, estado).', 'Procedimiento de actualización continua de altas, bajas y modificaciones de CIs.']::text[],
      'Inspección de registros: Tomar una muestra de servicios en producción y comprobar que sus componentes críticos estén dados de alta como CIs con atributos completos.',
      'Incapacidad técnica para diagnosticar fallas o evaluar impactos por desconocimiento de los componentes que integran el servicio.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Elemento de configuración (CI)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'ITIL 4 — Práctica de Gestión de la Configuración del Servicio (Sección 4.2)',
      control_objective = 'Identificar y clasificar los componentes (CIs) requeridos para prestar un servicio, manteniendo sus atributos normalizados.',
      expected_evidence = ARRAY['Criterios formalizados para la identificación y alcance de Elementos de Configuración (CIs).', 'Estructura estandarizada de atributos obligatorios (tipo, versión, responsable, estado).', 'Procedimiento de actualización continua de altas, bajas y modificaciones de CIs.']::text[],
      audit_test = 'Inspección de registros: Tomar una muestra de servicios en producción y comprobar que sus componentes críticos estén dados de alta como CIs con atributos completos.',
      associated_risk = 'Incapacidad técnica para diagnosticar fallas o evaluar impactos por desconocimiento de los componentes que integran el servicio.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Elemento de configuración (CI)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Elemento de configuración (CI)', ARRAY['Configuration Item', 'Ítem de configuración', 'Atributos de CI', 'Inventario de componentes de servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Elemento de configuración (CI)', 'Configuration Item, Ítem de configuración, Atributos de CI, Inventario de componentes de servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Atributos de CI');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Atributos de CI', ARRAY['Configuration Item', 'Ítem de configuración', 'Atributos de CI', 'Inventario de componentes de servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Atributos de CI', 'Configuration Item, Ítem de configuración, Atributos de CI, Inventario de componentes de servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Clasificación de CI');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Clasificación de CI', ARRAY['Configuration Item', 'Ítem de configuración', 'Atributos de CI', 'Inventario de componentes de servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Clasificación de CI', 'Configuration Item, Ítem de configuración, Atributos de CI, Inventario de componentes de servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Propietario del CI');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Propietario del CI', ARRAY['Configuration Item', 'Ítem de configuración', 'Atributos de CI', 'Inventario de componentes de servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Propietario del CI', 'Configuration Item, Ítem de configuración, Atributos de CI, Inventario de componentes de servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Estado del CI');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Estado del CI', ARRAY['Configuration Item', 'Ítem de configuración', 'Atributos de CI', 'Inventario de componentes de servicio']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Estado del CI', 'Configuration Item, Ítem de configuración, Atributos de CI, Inventario de componentes de servicio';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 18: AF-ITIL-CFG-002 (Base de datos de configuración (CMDB))
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-CFG-002';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-CFG-002',
      'Base de datos de configuración (CMDB)',
      v_itil_id,
      v_source_id,
      'Gestión de la configuración del servicio',
      'ITIL 4 — Práctica de Gestión de la Configuración: Repositorio CMDB',
      'Modelar y mantener en la CMDB las relaciones e interdependencias entre CIs para respaldar la gestión operativa y de cambios.',
      ARRAY['Base de datos de configuración (CMDB) operativa y administrada.', 'Mapas de dependencias y diagramas lógicos de arquitectura entre componentes y servicios.', 'Evidencias de consulta de la CMDB en las solicitudes de análisis de impacto de cambios.']::text[],
      'Inspección técnica y re-ejecución: Consultar en la CMDB la topología de un servicio crítico y verificar que sus relaciones e interdependencias reflejen el entorno real.',
      'Despliegue de cambios fallidos y tiempos excesivos de recuperación por desconocimiento de las dependencias lógicas del servicio.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Base de datos de configuración (CMDB)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'ITIL 4 — Práctica de Gestión de la Configuración: Repositorio CMDB',
      control_objective = 'Modelar y mantener en la CMDB las relaciones e interdependencias entre CIs para respaldar la gestión operativa y de cambios.',
      expected_evidence = ARRAY['Base de datos de configuración (CMDB) operativa y administrada.', 'Mapas de dependencias y diagramas lógicos de arquitectura entre componentes y servicios.', 'Evidencias de consulta de la CMDB en las solicitudes de análisis de impacto de cambios.']::text[],
      audit_test = 'Inspección técnica y re-ejecución: Consultar en la CMDB la topología de un servicio crítico y verificar que sus relaciones e interdependencias reflejen el entorno real.',
      associated_risk = 'Despliegue de cambios fallidos y tiempos excesivos de recuperación por desconocimiento de las dependencias lógicas del servicio.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Base de datos de configuración (CMDB)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Base de datos de configuración (CMDB)', ARRAY['Configuration Management Database', 'Mapa de dependencias', 'Topología del servicio', 'Relaciones de CI']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Base de datos de configuración (CMDB)', 'Configuration Management Database, Mapa de dependencias, Topología del servicio, Relaciones de CI';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Dependencias de servicio');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Dependencias de servicio', ARRAY['Configuration Management Database', 'Mapa de dependencias', 'Topología del servicio', 'Relaciones de CI']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Dependencias de servicio', 'Configuration Management Database, Mapa de dependencias, Topología del servicio, Relaciones de CI';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Topología de infraestructura');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Topología de infraestructura', ARRAY['Configuration Management Database', 'Mapa de dependencias', 'Topología del servicio', 'Relaciones de CI']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Topología de infraestructura', 'Configuration Management Database, Mapa de dependencias, Topología del servicio, Relaciones de CI';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Mapeo de relaciones');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Mapeo de relaciones', ARRAY['Configuration Management Database', 'Mapa de dependencias', 'Topología del servicio', 'Relaciones de CI']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Mapeo de relaciones', 'Configuration Management Database, Mapa de dependencias, Topología del servicio, Relaciones de CI';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Impacto de cambios');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Impacto de cambios', ARRAY['Configuration Management Database', 'Mapa de dependencias', 'Topología del servicio', 'Relaciones de CI']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Impacto de cambios', 'Configuration Management Database, Mapa de dependencias, Topología del servicio, Relaciones de CI';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 19: AF-ITIL-CFG-003 (Verificación y conciliación de la CMDB)
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-CFG-003';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-CFG-003',
      'Verificación y conciliación de la CMDB',
      v_itil_id,
      v_source_id,
      'Gestión de la configuración del servicio',
      'ITIL 4 — Práctica de Gestión de la Configuración: Conciliación',
      'Validar periódicamente que los registros de la CMDB correspondan con exactitud a la infraestructura tecnológica desplegada.',
      ARRAY['Programa y calendario de auditorías periódicas de configuración.', 'Reportes de conciliación entre la CMDB y herramientas de descubrimiento de red.', 'Bitácora de discrepancias detectadas y planes de remediación ejecutados.']::text[],
      'Inspección con CAATs y conciliación: Cruzar reportes de herramientas de descubrimiento automático de red frente a la CMDB e identificar elementos no registrados o desactualizados.',
      'Pérdida de integridad de la información técnica, derivando en decisiones operativas erróneas basadas en datos obsoletos.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Verificación y conciliación de la CMDB',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'ITIL 4 — Práctica de Gestión de la Configuración: Conciliación',
      control_objective = 'Validar periódicamente que los registros de la CMDB correspondan con exactitud a la infraestructura tecnológica desplegada.',
      expected_evidence = ARRAY['Programa y calendario de auditorías periódicas de configuración.', 'Reportes de conciliación entre la CMDB y herramientas de descubrimiento de red.', 'Bitácora de discrepancias detectadas y planes de remediación ejecutados.']::text[],
      audit_test = 'Inspección con CAATs y conciliación: Cruzar reportes de herramientas de descubrimiento automático de red frente a la CMDB e identificar elementos no registrados o desactualizados.',
      associated_risk = 'Pérdida de integridad de la información técnica, derivando en decisiones operativas erróneas basadas en datos obsoletos.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Verificación y conciliación de la CMDB');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Verificación y conciliación de la CMDB', ARRAY['Auditoría de CMDB', 'Configuration verification', 'Detección de discrepancias de CI', 'Conciliación de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Verificación y conciliación de la CMDB', 'Auditoría de CMDB, Configuration verification, Detección de discrepancias de CI, Conciliación de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Auditoría de configuración');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Auditoría de configuración', ARRAY['Auditoría de CMDB', 'Configuration verification', 'Detección de discrepancias de CI', 'Conciliación de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Auditoría de configuración', 'Auditoría de CMDB, Configuration verification, Detección de discrepancias de CI, Conciliación de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Detección de discrepancias');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Detección de discrepancias', ARRAY['Auditoría de CMDB', 'Configuration verification', 'Detección de discrepancias de CI', 'Conciliación de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Detección de discrepancias', 'Auditoría de CMDB, Configuration verification, Detección de discrepancias de CI, Conciliación de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Conciliación');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Conciliación', ARRAY['Auditoría de CMDB', 'Configuration verification', 'Detección de discrepancias de CI', 'Conciliación de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Conciliación', 'Auditoría de CMDB, Configuration verification, Detección de discrepancias de CI, Conciliación de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('CIs huérfanos');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'CIs huérfanos', ARRAY['Auditoría de CMDB', 'Configuration verification', 'Detección de discrepancias de CI', 'Conciliación de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'CIs huérfanos', 'Auditoría de CMDB, Configuration verification, Detección de discrepancias de CI, Conciliación de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  -- --------------------------------------------------------
  -- Ficha 20: AF-ITIL-CFG-004 (Línea base de configuración (baseline))
  -- --------------------------------------------------------
  SELECT id INTO v_card_id FROM audit_cards WHERE code = 'AF-ITIL-CFG-004';
  IF v_card_id IS NULL THEN
    INSERT INTO audit_cards (
      code, title, framework_id, source_id, category, reference_text,
      control_objective, expected_evidence, audit_test, associated_risk, published
    ) VALUES (
      'AF-ITIL-CFG-004',
      'Línea base de configuración (baseline)',
      v_itil_id,
      v_source_id,
      'Gestión de la configuración del servicio',
      'ITIL 4 — Práctica de Gestión de la Configuración: Líneas Base (Baselines)',
      'Establecer y proteger líneas base aprobadas de configuración para asegurar despliegues consistentes y detectar desvíos no autorizados.',
      ARRAY['Documentos de formalización y aprobación de líneas base por versión de servicio.', 'Plantillas maestras o repositorios de imágenes de configuración versionadas.', 'Reportes de monitoreo de control de desvíos de configuración (configuration drift).']::text[],
      'Inspección técnica: Seleccionar servidores o instancias en producción y comparar sus parámetros de configuración frente a la línea base formalmente aprobada.',
      'Desestabilización de entornos por cambios no documentados y dificultad extrema para restaurar servicios a un estado confiable.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Línea base de configuración (baseline)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'ITIL 4 — Práctica de Gestión de la Configuración: Líneas Base (Baselines)',
      control_objective = 'Establecer y proteger líneas base aprobadas de configuración para asegurar despliegues consistentes y detectar desvíos no autorizados.',
      expected_evidence = ARRAY['Documentos de formalización y aprobación de líneas base por versión de servicio.', 'Plantillas maestras o repositorios de imágenes de configuración versionadas.', 'Reportes de monitoreo de control de desvíos de configuración (configuration drift).']::text[],
      audit_test = 'Inspección técnica: Seleccionar servidores o instancias en producción y comparar sus parámetros de configuración frente a la línea base formalmente aprobada.',
      associated_risk = 'Desestabilización de entornos por cambios no documentados y dificultad extrema para restaurar servicios a un estado confiable.',
      published = true
    WHERE id = v_card_id;
  END IF;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Línea base de configuración (baseline)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Línea base de configuración (baseline)', ARRAY['Configuration baseline', 'Línea base técnica', 'Control de drift', 'Estado aprobado de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Línea base de configuración (baseline)', 'Configuration baseline, Línea base técnica, Control de drift, Estado aprobado de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Integridad de configuración');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Integridad de configuración', ARRAY['Configuration baseline', 'Línea base técnica', 'Control de drift', 'Estado aprobado de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Integridad de configuración', 'Configuration baseline, Línea base técnica, Control de drift, Estado aprobado de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Control de desvíos (drift)');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de desvíos (drift)', ARRAY['Configuration baseline', 'Línea base técnica', 'Control de drift', 'Estado aprobado de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Control de desvíos (drift)', 'Configuration baseline, Línea base técnica, Control de drift, Estado aprobado de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Retorno a estado seguro');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Retorno a estado seguro', ARRAY['Configuration baseline', 'Línea base técnica', 'Control de drift', 'Estado aprobado de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Retorno a estado seguro', 'Configuration baseline, Línea base técnica, Control de drift, Estado aprobado de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;
  SELECT id INTO v_kw_id FROM keywords WHERE LOWER(name) = LOWER('Despliegue');
  IF v_kw_id IS NULL THEN
    IF v_is_syn_array THEN
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Despliegue', ARRAY['Configuration baseline', 'Línea base técnica', 'Control de drift', 'Estado aprobado de configuración']::text[];
    ELSE
      EXECUTE 'INSERT INTO keywords (name, synonyms) VALUES ($1, $2) RETURNING id'
        INTO v_kw_id USING 'Despliegue', 'Configuration baseline, Línea base técnica, Control de drift, Estado aprobado de configuración';
    END IF;
  END IF;

  BEGIN
    INSERT INTO card_keywords (card_id, keyword_id)
    VALUES (v_card_id, v_kw_id);
  EXCEPTION WHEN unique_violation THEN
    NULL;
  END;

  RAISE NOTICE '¡Importación de las 20 fichas completada exitosamente!';
END $$;
