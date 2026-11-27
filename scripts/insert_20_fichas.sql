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
      'Práctica de gestión de servicios: Gestión de incidentes (Parte 4, Subsección 4.2, pág. 13)',
      'Minimizar el impacto negativo de los incidentes en el negocio restaurando la operación normal del servicio en el menor tiempo posible.',
      ARRAY['Procedimiento documentado de registro, clasificación y priorización de incidentes.', 'Registros de tickets en la herramienta de soporte con asignación de impacto y urgencia.', 'Evidencia de asignación y escalamiento técnico o jerárquico según reglas definidas.', 'Reportes de tiempos de respuesta y resolución frente a expectativas acordadas.']::text[],
      'Muestrear registros de incidentes cerrados y verificar que la clasificación y priorización se aplicaron conforme a los criterios de impacto y urgencia establecidos, comprobando los tiempos reales de resolución.',
      'Demoras prolongadas en la restauración operativa de los servicios, derivando en interrupción de operaciones críticas y pérdida de valor para el cliente.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Restauración del servicio',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'Práctica de gestión de servicios: Gestión de incidentes (Parte 4, Subsección 4.2, pág. 13)',
      control_objective = 'Minimizar el impacto negativo de los incidentes en el negocio restaurando la operación normal del servicio en el menor tiempo posible.',
      expected_evidence = ARRAY['Procedimiento documentado de registro, clasificación y priorización de incidentes.', 'Registros de tickets en la herramienta de soporte con asignación de impacto y urgencia.', 'Evidencia de asignación y escalamiento técnico o jerárquico según reglas definidas.', 'Reportes de tiempos de respuesta y resolución frente a expectativas acordadas.']::text[],
      audit_test = 'Muestrear registros de incidentes cerrados y verificar que la clasificación y priorización se aplicaron conforme a los criterios de impacto y urgencia establecidos, comprobando los tiempos reales de resolución.',
      associated_risk = 'Demoras prolongadas en la restauración operativa de los servicios, derivando en interrupción de operaciones críticas y pérdida de valor para el cliente.',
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
      'Práctica de gestión de servicios: Gestión de incidentes - Incidentes mayores (Parte 4, Subsección 4.2, pág. 13)',
      'Garantizar una respuesta técnica y comunicacional coordinada, inmediata y prioritaria frente a eventos de interrupción con impacto severo en la organización.',
      ARRAY['Procedimiento o plan específico formalizado para el manejo de incidentes mayores.', 'Registro de convocatoria, conformación y roles del equipo dedicado para la contingencia.', 'Bitácora de seguimiento, comunicaciones periódicas a interesados y escalamiento en crisis.', 'Informe de revisión post-incidente (post-mortem) y lecciones aprendidas.']::text[],
      'Seleccionar los incidentes clasificados como mayores durante el periodo auditado e inspeccionar la ejecución del plan específico, validando la activación formal del equipo dedicado y la documentación de las acciones ejecutadas.',
      'Descoordinación operativa y falta de liderazgo durante contingencias críticas, prolongando la indisponibilidad de servicios esenciales y dañando la reputación de la organización.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Incidentes mayores',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'Práctica de gestión de servicios: Gestión de incidentes - Incidentes mayores (Parte 4, Subsección 4.2, pág. 13)',
      control_objective = 'Garantizar una respuesta técnica y comunicacional coordinada, inmediata y prioritaria frente a eventos de interrupción con impacto severo en la organización.',
      expected_evidence = ARRAY['Procedimiento o plan específico formalizado para el manejo de incidentes mayores.', 'Registro de convocatoria, conformación y roles del equipo dedicado para la contingencia.', 'Bitácora de seguimiento, comunicaciones periódicas a interesados y escalamiento en crisis.', 'Informe de revisión post-incidente (post-mortem) y lecciones aprendidas.']::text[],
      audit_test = 'Seleccionar los incidentes clasificados como mayores durante el periodo auditado e inspeccionar la ejecución del plan específico, validando la activación formal del equipo dedicado y la documentación de las acciones ejecutadas.',
      associated_risk = 'Descoordinación operativa y falta de liderazgo durante contingencias críticas, prolongando la indisponibilidad de servicios esenciales y dañando la reputación de la organización.',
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
      'Práctica de gestión de servicios: Gestión de problemas - Fases de identificación y control (Parte 4, Subsección 4.2, pág. 13)',
      'Reducir la probabilidad y el impacto de futuros incidentes identificando y gestionando las causas reales o potenciales que los originan.',
      ARRAY['Procedimiento documentado para las fases de identificación y control de problemas.', 'Registros de problemas con evidencia del análisis técnico de causa raíz ejecutado.', 'Trazabilidad entre incidentes recurrentes analizados y los expedientes de problemas abiertos.', 'Pendiente de verificar: metodologías y plantillas estandarizadas de causa raíz en la fuente.']::text[],
      'Analizar la tendencia de tickets de incidentes repetitivos y cotejar si el proveedor abrió expedientes de problemas para identificar la causa raíz, revisando la calidad y sustento del análisis técnico documentado.',
      'Recurrencia sistemática de fallas operativas no resueltas de fondo, incrementando costos de soporte y degradando la utilidad y garantía de los servicios.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Análisis de causa raíz',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de problemas',
      reference_text = 'Práctica de gestión de servicios: Gestión de problemas - Fases de identificación y control (Parte 4, Subsección 4.2, pág. 13)',
      control_objective = 'Reducir la probabilidad y el impacto de futuros incidentes identificando y gestionando las causas reales o potenciales que los originan.',
      expected_evidence = ARRAY['Procedimiento documentado para las fases de identificación y control de problemas.', 'Registros de problemas con evidencia del análisis técnico de causa raíz ejecutado.', 'Trazabilidad entre incidentes recurrentes analizados y los expedientes de problemas abiertos.', 'Pendiente de verificar: metodologías y plantillas estandarizadas de causa raíz en la fuente.']::text[],
      audit_test = 'Analizar la tendencia de tickets de incidentes repetitivos y cotejar si el proveedor abrió expedientes de problemas para identificar la causa raíz, revisando la calidad y sustento del análisis técnico documentado.',
      associated_risk = 'Recurrencia sistemática de fallas operativas no resueltas de fondo, incrementando costos de soporte y degradando la utilidad y garantía de los servicios.',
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
      'Práctica de gestión de servicios: Gestión de problemas - Control de errores (Parte 4, Subsección 4.2; Parte 8, págs. 13, 29)',
      'Documentar y poner a disposición soluciones alternativas eficaces para problemas cuya causa ha sido identificada pero cuya solución definitiva aún no ha sido implementada.',
      ARRAY['Repositorio o base de datos de errores conocidos (Known Errors) actualizado.', 'Fichas de soluciones alternativas (workarounds) documentadas y accesibles al personal técnico.', 'Evidencia de aplicación de soluciones temporales en la atención de incidentes derivados.', 'Pendiente de verificar: criterios de revisión periódica y cierre de errores conocidos en la fuente.']::text[],
      'Inspeccionar el repositorio de errores conocidos y muestrear expedientes para verificar que las soluciones temporales estén vigentes, aprobadas y hayan sido consultadas y aplicadas por el service desk.',
      'Pérdida de tiempo y duplicación de esfuerzos técnicos al reinvestigar problemas ya conocidos, dilatando la atención y restauración de fallas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Error conocido',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de problemas',
      reference_text = 'Práctica de gestión de servicios: Gestión de problemas - Control de errores (Parte 4, Subsección 4.2; Parte 8, págs. 13, 29)',
      control_objective = 'Documentar y poner a disposición soluciones alternativas eficaces para problemas cuya causa ha sido identificada pero cuya solución definitiva aún no ha sido implementada.',
      expected_evidence = ARRAY['Repositorio o base de datos de errores conocidos (Known Errors) actualizado.', 'Fichas de soluciones alternativas (workarounds) documentadas y accesibles al personal técnico.', 'Evidencia de aplicación de soluciones temporales en la atención de incidentes derivados.', 'Pendiente de verificar: criterios de revisión periódica y cierre de errores conocidos en la fuente.']::text[],
      audit_test = 'Inspeccionar el repositorio de errores conocidos y muestrear expedientes para verificar que las soluciones temporales estén vigentes, aprobadas y hayan sido consultadas y aplicadas por el service desk.',
      associated_risk = 'Pérdida de tiempo y duplicación de esfuerzos técnicos al reinvestigar problemas ya conocidos, dilatando la atención y restauración de fallas.',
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
      'Práctica de gestión de servicios: Habilitación del cambio (Parte 4, Subsección 4.2; Parte 9, págs. 14, 32)',
      'Maximizar los cambios exitosos mediante una evaluación rigurosa de riesgos y la aplicación del tratamiento adecuado según el tipo de cambio.',
      ARRAY['Criterios documentados para la clasificación de cambios: estándar, normal y de emergencia.', 'Catálogo de cambios estándar preautorizados de bajo riesgo y procedimientos asociados.', 'Solicitudes de cambios normales con su respectiva matriz de evaluación de riesgos.', 'Registros de justificación y gestión acelerada de cambios de emergencia aplicados.']::text[],
      'Muestrear cambios ejecutados bajo las modalidades estándar y de emergencia para constatar que cumplieron estrictamente con los criterios definidos y que no se utilizaron para evadir la evaluación de riesgos de cambios normales.',
      'Despliegue de modificaciones riesgosas sin análisis previo o abuso de la vía de emergencia, provocando interrupciones imprevistas en los entornos de producción.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Tipificación de cambios',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Habilitación del cambio',
      reference_text = 'Práctica de gestión de servicios: Habilitación del cambio (Parte 4, Subsección 4.2; Parte 9, págs. 14, 32)',
      control_objective = 'Maximizar los cambios exitosos mediante una evaluación rigurosa de riesgos y la aplicación del tratamiento adecuado según el tipo de cambio.',
      expected_evidence = ARRAY['Criterios documentados para la clasificación de cambios: estándar, normal y de emergencia.', 'Catálogo de cambios estándar preautorizados de bajo riesgo y procedimientos asociados.', 'Solicitudes de cambios normales con su respectiva matriz de evaluación de riesgos.', 'Registros de justificación y gestión acelerada de cambios de emergencia aplicados.']::text[],
      audit_test = 'Muestrear cambios ejecutados bajo las modalidades estándar y de emergencia para constatar que cumplieron estrictamente con los criterios definidos y que no se utilizaron para evadir la evaluación de riesgos de cambios normales.',
      associated_risk = 'Despliegue de modificaciones riesgosas sin análisis previo o abuso de la vía de emergencia, provocando interrupciones imprevistas en los entornos de producción.',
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
      'Práctica de gestión de servicios: Habilitación del cambio (Parte 4, Subsección 4.2, pág. 14)',
      'Asignar la autoridad de cambio pertinente y mantener un calendario coordinado para prevenir conflictos operativos y asegurar autorizaciones legítimas.',
      ARRAY['Definición formal de autoridades de cambio (personas, comités o mecanismos delegados).', 'Calendario de cambios programados publicado y comunicado a las áreas operativas.', 'Registros de aprobación explícita emitida por la autoridad facultada previo al paso a producción.', 'Pendiente de verificar: procedimientos de gestión de conflictos y colisión en calendario en la fuente.']::text[],
      'Cotejar una muestra de cambios desplegados contra el calendario de cambios y las autorizaciones registradas, verificando que la aprobación haya sido otorgada por la autoridad de cambio designada antes de su implementación.',
      'Conflictos entre despliegues simultáneos y falta de responsabilidad sobre modificaciones que degraden los servicios por autorizaciones indebidas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Autoridad de cambio',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Habilitación del cambio',
      reference_text = 'Práctica de gestión de servicios: Habilitación del cambio (Parte 4, Subsección 4.2, pág. 14)',
      control_objective = 'Asignar la autoridad de cambio pertinente y mantener un calendario coordinado para prevenir conflictos operativos y asegurar autorizaciones legítimas.',
      expected_evidence = ARRAY['Definición formal de autoridades de cambio (personas, comités o mecanismos delegados).', 'Calendario de cambios programados publicado y comunicado a las áreas operativas.', 'Registros de aprobación explícita emitida por la autoridad facultada previo al paso a producción.', 'Pendiente de verificar: procedimientos de gestión de conflictos y colisión en calendario en la fuente.']::text[],
      audit_test = 'Cotejar una muestra de cambios desplegados contra el calendario de cambios y las autorizaciones registradas, verificando que la aprobación haya sido otorgada por la autoridad de cambio designada antes de su implementación.',
      associated_risk = 'Conflictos entre despliegues simultáneos y falta de responsabilidad sobre modificaciones que degraden los servicios por autorizaciones indebidas.',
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
      'Cláusula 8: Operación del SGS, Subcláusula 8.6.1: Gestión de incidentes (Parte 5, Subsección 5.2, 5.3; Parte 7, págs. 20, 21, 28)',
      'Establecer, implementar y mantener de manera obligatoria procesos para registrar, clasificar, priorizar y resolver incidentes bajo los requisitos del SGS.',
      ARRAY['Procedimiento documentado y aprobado del proceso de gestión de incidentes (8.6.1).', 'Registros de evidencia de conformidad que demuestren el tratamiento de los incidentes (7.5, 8.6.1).', 'Criterios y registros de priorización alineados con el impacto en los servicios acordados.', 'Pendiente de verificar: texto oficial normativo completo de la subcláusula 8.6.1.']::text[],
      'Examinar los registros conservados como evidencia de conformidad y realizar una prueba de recorrido sobre una muestra de incidentes para verificar el cumplimiento secuencial de las etapas exigidas por el SGS.',
      'No conformidad en auditorías de certificación por ausencia o incompletitud de información documentada exigida por la norma, poniendo en riesgo el certificado.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Requisito de gestión de incidentes',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'Cláusula 8: Operación del SGS, Subcláusula 8.6.1: Gestión de incidentes (Parte 5, Subsección 5.2, 5.3; Parte 7, págs. 20, 21, 28)',
      control_objective = 'Establecer, implementar y mantener de manera obligatoria procesos para registrar, clasificar, priorizar y resolver incidentes bajo los requisitos del SGS.',
      expected_evidence = ARRAY['Procedimiento documentado y aprobado del proceso de gestión de incidentes (8.6.1).', 'Registros de evidencia de conformidad que demuestren el tratamiento de los incidentes (7.5, 8.6.1).', 'Criterios y registros de priorización alineados con el impacto en los servicios acordados.', 'Pendiente de verificar: texto oficial normativo completo de la subcláusula 8.6.1.']::text[],
      audit_test = 'Examinar los registros conservados como evidencia de conformidad y realizar una prueba de recorrido sobre una muestra de incidentes para verificar el cumplimiento secuencial de las etapas exigidas por el SGS.',
      associated_risk = 'No conformidad en auditorías de certificación por ausencia o incompletitud de información documentada exigida por la norma, poniendo en riesgo el certificado.',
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
      'Subcláusula 8.6.1 articulada con Subcláusulas 9.1, 9.4 y 10.1 (Parte 5, Subsección 5.2, pág. 20)',
      'Evaluar el impacto de los incidentes en el desempeño del servicio y alimentar los mecanismos de acción correctiva y mejora continua del SGS.',
      ARRAY['Informes periódicos de desempeño de servicios que incluyan métricas de incidentes (9.4).', 'Registros de no conformidades abiertas a partir de fallas o incumplimientos reiterados (10.1).', 'Evidencia de análisis de efectividad de las acciones correctivas implementadas tras incidentes graves.', 'Pendiente de verificar: requisitos específicos de comunicación externa en 8.6.1 y 9.4.']::text[],
      'Cotejar los informes del servicio (9.4) contra los incidentes registrados y verificar si los desvíos significativos originaron no conformidades y acciones correctivas según la cláusula 10.1.',
      'Operación desconectada del ciclo de mejora continua (PDCA), generando hallazgos de auditoría por falta de evaluación del desempeño del SGS.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Incidentes y evaluación del desempeño',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Gestión de incidentes',
      reference_text = 'Subcláusula 8.6.1 articulada con Subcláusulas 9.1, 9.4 y 10.1 (Parte 5, Subsección 5.2, pág. 20)',
      control_objective = 'Evaluar el impacto de los incidentes en el desempeño del servicio y alimentar los mecanismos de acción correctiva y mejora continua del SGS.',
      expected_evidence = ARRAY['Informes periódicos de desempeño de servicios que incluyan métricas de incidentes (9.4).', 'Registros de no conformidades abiertas a partir de fallas o incumplimientos reiterados (10.1).', 'Evidencia de análisis de efectividad de las acciones correctivas implementadas tras incidentes graves.', 'Pendiente de verificar: requisitos específicos de comunicación externa en 8.6.1 y 9.4.']::text[],
      audit_test = 'Cotejar los informes del servicio (9.4) contra los incidentes registrados y verificar si los desvíos significativos originaron no conformidades y acciones correctivas según la cláusula 10.1.',
      associated_risk = 'Operación desconectada del ciclo de mejora continua (PDCA), generando hallazgos de auditoría por falta de evaluación del desempeño del SGS.',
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
      'Cláusula 8: Operación del SGS, Subcláusula 8.6.3: Gestión de problemas (Parte 5, Subsección 5.3; Parte 7, págs. 21, 28)',
      'Cumplir con la obligación prescriptiva de identificar causas de incidentes, aplicar soluciones temporales y reducir la probabilidad o recurrencia de fallas.',
      ARRAY['Procedimiento o información documentada del proceso de gestión de problemas (8.6.3).', 'Registros conservados de análisis de causa raíz y soluciones de problemas (8.6.3, 7.5).', 'Registro formal de errores conocidos y soluciones temporales puestas a disposición operativa.', 'Pendiente de verificar: requisitos normativos de comunicación a partes interesadas según 8.6.3.']::text[],
      'Muestrear expedientes de problemas cerrados en el SGS y verificar la existencia de evidencia documentada que sustente el análisis de causa, la solución temporal y las acciones preventivas.',
      'No conformidad de auditoría externa por carencia de evidencia verificable sobre el tratamiento proactivo y reactivo de causas que originan incidentes.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Requisito de gestión de problemas',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Gestión de problemas',
      reference_text = 'Cláusula 8: Operación del SGS, Subcláusula 8.6.3: Gestión de problemas (Parte 5, Subsección 5.3; Parte 7, págs. 21, 28)',
      control_objective = 'Cumplir con la obligación prescriptiva de identificar causas de incidentes, aplicar soluciones temporales y reducir la probabilidad o recurrencia de fallas.',
      expected_evidence = ARRAY['Procedimiento o información documentada del proceso de gestión de problemas (8.6.3).', 'Registros conservados de análisis de causa raíz y soluciones de problemas (8.6.3, 7.5).', 'Registro formal de errores conocidos y soluciones temporales puestas a disposición operativa.', 'Pendiente de verificar: requisitos normativos de comunicación a partes interesadas según 8.6.3.']::text[],
      audit_test = 'Muestrear expedientes de problemas cerrados en el SGS y verificar la existencia de evidencia documentada que sustente el análisis de causa, la solución temporal y las acciones preventivas.',
      associated_risk = 'No conformidad de auditoría externa por carencia de evidencia verificable sobre el tratamiento proactivo y reactivo de causas que originan incidentes.',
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
      'Cláusula 8: Operación del SGS, Subcláusula 8.5.1: Gestión del cambio (Parte 5, Subsección 5.3; Parte 7, págs. 21, 28)',
      'Garantizar que todos los cambios en los servicios y componentes del SGS sean evaluados, autorizados formalmente, implementados y revisados de forma controlada.',
      ARRAY['Política y procedimiento documentado del proceso de gestión del cambio (8.5.1).', 'Registros de evaluación de riesgos, impacto y dependencias para solicitudes de cambio (8.5.1).', 'Evidencia documentada de aprobación previa por la autoridad designada antes del despliegue (8.5.1).', 'Registros de revisión post-implementación para verificar el logro de los resultados previstos.']::text[],
      'Tomar una muestra representativa de cambios implementados en entornos operativos y verificar de extremo a extremo la existencia de registros de solicitud, evaluación de impacto, autorización previa y revisión posterior.',
      'No conformidad mayor por cambios ejecutados al margen del SGS y riesgos operacionales graves por fallas no previstas en servicios en producción.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Requisito de gestión del cambio',
      framework_id = v_iso_id,
      source_id = v_source_id,
      category = 'Habilitación del cambio',
      reference_text = 'Cláusula 8: Operación del SGS, Subcláusula 8.5.1: Gestión del cambio (Parte 5, Subsección 5.3; Parte 7, págs. 21, 28)',
      control_objective = 'Garantizar que todos los cambios en los servicios y componentes del SGS sean evaluados, autorizados formalmente, implementados y revisados de forma controlada.',
      expected_evidence = ARRAY['Política y procedimiento documentado del proceso de gestión del cambio (8.5.1).', 'Registros de evaluación de riesgos, impacto y dependencias para solicitudes de cambio (8.5.1).', 'Evidencia documentada de aprobación previa por la autoridad designada antes del despliegue (8.5.1).', 'Registros de revisión post-implementación para verificar el logro de los resultados previstos.']::text[],
      audit_test = 'Tomar una muestra representativa de cambios implementados en entornos operativos y verificar de extremo a extremo la existencia de registros de solicitud, evaluación de impacto, autorización previa y revisión posterior.',
      associated_risk = 'No conformidad mayor por cambios ejecutados al margen del SGS y riesgos operacionales graves por fallas no previstas en servicios en producción.',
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
      'Práctica de gestión general: Gestión de la seguridad de la información (Parte 1, Subsección 1.2; Parte 4, Subsección 4.3, págs. 4, 15)',
      'Proteger la información operativa y estratégica de la organización preservando su confidencialidad, integridad y disponibilidad conforme a las expectativas del negocio.',
      ARRAY['Política general de seguridad de la información formalizada y aprobada por la dirección.', 'Criterios de clasificación y etiquetado de la información según su criticidad.', 'Registros de evaluación de riesgos de seguridad sobre servicios y datos.', 'Pendiente de verificar: estructura documental oficial detallada en la guía de práctica específica de ITIL 4.']::text[],
      'Inspeccionar la política y directrices de seguridad vigentes, comprobando su difusión al personal y su alineación con los requerimientos de garantía comprometidos con los clientes.',
      'Fugas de datos, alteración no autorizada de registros o indisponibilidad del servicio, provocando pérdidas financieras y deterioro de la confianza.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Tríada de seguridad (CID)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Seguridad de la información',
      reference_text = 'Práctica de gestión general: Gestión de la seguridad de la información (Parte 1, Subsección 1.2; Parte 4, Subsección 4.3, págs. 4, 15)',
      control_objective = 'Proteger la información operativa y estratégica de la organización preservando su confidencialidad, integridad y disponibilidad conforme a las expectativas del negocio.',
      expected_evidence = ARRAY['Política general de seguridad de la información formalizada y aprobada por la dirección.', 'Criterios de clasificación y etiquetado de la información según su criticidad.', 'Registros de evaluación de riesgos de seguridad sobre servicios y datos.', 'Pendiente de verificar: estructura documental oficial detallada en la guía de práctica específica de ITIL 4.']::text[],
      audit_test = 'Inspeccionar la política y directrices de seguridad vigentes, comprobando su difusión al personal y su alineación con los requerimientos de garantía comprometidos con los clientes.',
      associated_risk = 'Fugas de datos, alteración no autorizada de registros o indisponibilidad del servicio, provocando pérdidas financieras y deterioro de la confianza.',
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
      'Práctica de gestión general: Gestión de la seguridad de la información (Parte 4, Subsección 4.3, pág. 15)',
      'Restringir el acceso lógico y físico a los recursos tecnológicos garantizando que únicamente usuarios autorizados interactúen con la información requerida.',
      ARRAY['Matriz de roles, perfiles y privilegios de acceso formalizada por servicio.', 'Registros de solicitudes, autorizaciones y altas/bajas de usuarios en plataformas activas.', 'Evidencia de revisiones periódicas de cuentas privilegiadas y administrativas.', 'Pendiente de verificar: guía técnica de mecanismos de autenticación multifactor según publicaciones avanzadas de ITIL 4.']::text[],
      'Muestrear cuentas activas con privilegios elevados en infraestructura crítica y verificar su autorización formal, así como la inmediata deshabilitación de accesos a personal desvinculado.',
      'Accesos no autorizados a información confidencial y modificaciones indebidas en sistemas productivos por debilidades en la segregación de perfiles.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Control de accesos',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Seguridad de la información',
      reference_text = 'Práctica de gestión general: Gestión de la seguridad de la información (Parte 4, Subsección 4.3, pág. 15)',
      control_objective = 'Restringir el acceso lógico y físico a los recursos tecnológicos garantizando que únicamente usuarios autorizados interactúen con la información requerida.',
      expected_evidence = ARRAY['Matriz de roles, perfiles y privilegios de acceso formalizada por servicio.', 'Registros de solicitudes, autorizaciones y altas/bajas de usuarios en plataformas activas.', 'Evidencia de revisiones periódicas de cuentas privilegiadas y administrativas.', 'Pendiente de verificar: guía técnica de mecanismos de autenticación multifactor según publicaciones avanzadas de ITIL 4.']::text[],
      audit_test = 'Muestrear cuentas activas con privilegios elevados en infraestructura crítica y verificar su autorización formal, así como la inmediata deshabilitación de accesos a personal desvinculado.',
      associated_risk = 'Accesos no autorizados a información confidencial y modificaciones indebidas en sistemas productivos por debilidades en la segregación de perfiles.',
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
      'Práctica de gestión general: Gestión de la seguridad de la información (Parte 4, Subsecciones 4.2 y 4.3, págs. 13, 15)',
      'Detectar, analizar y contener de forma oportuna eventos y vulnerabilidades de seguridad para minimizar el impacto de brechas operativas.',
      ARRAY['Procedimiento de escalamiento y atención de incidentes de seguridad de la información.', 'Bitácoras de monitoreo y alertas generadas por herramientas de seguridad.', 'Registros de investigación, contención y cierre de incidentes de seguridad reportados.', 'Pendiente de verificar: especificación de plazos obligatorios de notificación externa en guías oficiales de PeopleCert.']::text[],
      'Seleccionar una muestra de alertas de seguridad del periodo auditado y validar la trazabilidad del ticket de incidente, los tiempos de contención y la aplicación de contramedidas.',
      'Exfiltración sostenida de datos sensibles e impacto regulatorio adverso debido a respuestas tardías ante ataques o intrusiones.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Incidentes de seguridad',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Seguridad de la información',
      reference_text = 'Práctica de gestión general: Gestión de la seguridad de la información (Parte 4, Subsecciones 4.2 y 4.3, págs. 13, 15)',
      control_objective = 'Detectar, analizar y contener de forma oportuna eventos y vulnerabilidades de seguridad para minimizar el impacto de brechas operativas.',
      expected_evidence = ARRAY['Procedimiento de escalamiento y atención de incidentes de seguridad de la información.', 'Bitácoras de monitoreo y alertas generadas por herramientas de seguridad.', 'Registros de investigación, contención y cierre de incidentes de seguridad reportados.', 'Pendiente de verificar: especificación de plazos obligatorios de notificación externa en guías oficiales de PeopleCert.']::text[],
      audit_test = 'Seleccionar una muestra de alertas de seguridad del periodo auditado y validar la trazabilidad del ticket de incidente, los tiempos de contención y la aplicación de contramedidas.',
      associated_risk = 'Exfiltración sostenida de datos sensibles e impacto regulatorio adverso debido a respuestas tardías ante ataques o intrusiones.',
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
      'Práctica de gestión de servicios: Gestión de activos de TI (Parte 4, Subsección 4.2, pág. 14)',
      'Planificar y administrar integralmente el ciclo de vida de los activos de TI para optimizar costos, mitigar riesgos y maximizar el valor organizacional.',
      ARRAY['Política y directrices de gestión de activos de TI formalizadas.', 'Procedimientos de incorporación, asignación, mantenimiento y desincorporación de activos.', 'Informes de análisis financiero y costo total de propiedad (TCO) de activos de TI.', 'Pendiente de verificar: modelos de madurez ITAM específicos en la literatura oficial de Axelos/PeopleCert.']::text[],
      'Examinar la documentación del ciclo de vida de activos y constatar que existan autorizaciones formales en las fases de adquisición y baja de equipamiento tecnológico.',
      'Gastos innecesarios en infraestructura redundante y pérdida de valor por falta de trazabilidad en las etapas de vida de los activos.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Ciclo de vida de activos',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de activos de TI',
      reference_text = 'Práctica de gestión de servicios: Gestión de activos de TI (Parte 4, Subsección 4.2, pág. 14)',
      control_objective = 'Planificar y administrar integralmente el ciclo de vida de los activos de TI para optimizar costos, mitigar riesgos y maximizar el valor organizacional.',
      expected_evidence = ARRAY['Política y directrices de gestión de activos de TI formalizadas.', 'Procedimientos de incorporación, asignación, mantenimiento y desincorporación de activos.', 'Informes de análisis financiero y costo total de propiedad (TCO) de activos de TI.', 'Pendiente de verificar: modelos de madurez ITAM específicos en la literatura oficial de Axelos/PeopleCert.']::text[],
      audit_test = 'Examinar la documentación del ciclo de vida de activos y constatar que existan autorizaciones formales en las fases de adquisición y baja de equipamiento tecnológico.',
      associated_risk = 'Gastos innecesarios en infraestructura redundante y pérdida de valor por falta de trazabilidad en las etapas de vida de los activos.',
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
      'Práctica de gestión de servicios: Gestión de activos de TI (Parte 4, Subsección 4.2, pág. 14)',
      'Mantener un inventario exhaustivo, actualizado y confiable de todos los activos tecnológicos de hardware y software que respaldan los servicios.',
      ARRAY['Registro centralizado o repositorio de inventario de activos de hardware y software.', 'Actas de asignación y responsivas firmadas por los custodios de los activos.', 'Informes periódicos de tomas físicas e inventarios rotativos de equipos tecnológicos.', 'Pendiente de verificar: herramientas de descubrimiento automático homologadas en publicaciones complementarias de ITIL 4.']::text[],
      'Ejecutar una prueba física de doble vía: cotejar una muestra de activos físicos del centro de datos u oficinas contra el inventario y, a la inversa, rastrear activos del inventario en su ubicación física.',
      'Extravío, sustracción no detectada o abandono de activos tecnológicos, además de distorsión en los estados contables de la organización.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Inventario de activos de TI',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de activos de TI',
      reference_text = 'Práctica de gestión de servicios: Gestión de activos de TI (Parte 4, Subsección 4.2, pág. 14)',
      control_objective = 'Mantener un inventario exhaustivo, actualizado y confiable de todos los activos tecnológicos de hardware y software que respaldan los servicios.',
      expected_evidence = ARRAY['Registro centralizado o repositorio de inventario de activos de hardware y software.', 'Actas de asignación y responsivas firmadas por los custodios de los activos.', 'Informes periódicos de tomas físicas e inventarios rotativos de equipos tecnológicos.', 'Pendiente de verificar: herramientas de descubrimiento automático homologadas en publicaciones complementarias de ITIL 4.']::text[],
      audit_test = 'Ejecutar una prueba física de doble vía: cotejar una muestra de activos físicos del centro de datos u oficinas contra el inventario y, a la inversa, rastrear activos del inventario en su ubicación física.',
      associated_risk = 'Extravío, sustracción no detectada o abandono de activos tecnológicos, además de distorsión en los estados contables de la organización.',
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
      'Práctica de gestión de servicios: Gestión de activos de TI (Parte 4, Subsección 4.2, pág. 14)',
      'Controlar el uso y asignación de licencias de software garantizando el cumplimiento contractual y legal frente a proveedores.',
      ARRAY['Balance de posición de licencias (licencias adquiridas frente a software desplegado e instalado).', 'Contratos vigentes, certificados de autenticidad y facturas de compra de licenciamiento.', 'Reportes de auditoría interna de licenciamiento de software.', 'Pendiente de verificar: criterios de métricas de uso de software en la nube (SaaS) en el temario Foundation disponible.']::text[],
      'Comparar el inventario de software instalado obtenido mediante herramientas de descubrimiento contra los derechos contractuales y contratos de licenciamiento adquiridos.',
      'Sanciones financieras severas por uso no autorizado de software o pagos excesivos por licencias inactivas no reclamadas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Cumplimiento de licencias',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de activos de TI',
      reference_text = 'Práctica de gestión de servicios: Gestión de activos de TI (Parte 4, Subsección 4.2, pág. 14)',
      control_objective = 'Controlar el uso y asignación de licencias de software garantizando el cumplimiento contractual y legal frente a proveedores.',
      expected_evidence = ARRAY['Balance de posición de licencias (licencias adquiridas frente a software desplegado e instalado).', 'Contratos vigentes, certificados de autenticidad y facturas de compra de licenciamiento.', 'Reportes de auditoría interna de licenciamiento de software.', 'Pendiente de verificar: criterios de métricas de uso de software en la nube (SaaS) en el temario Foundation disponible.']::text[],
      audit_test = 'Comparar el inventario de software instalado obtenido mediante herramientas de descubrimiento contra los derechos contractuales y contratos de licenciamiento adquiridos.',
      associated_risk = 'Sanciones financieras severas por uso no autorizado de software o pagos excesivos por licencias inactivas no reclamadas.',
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
      'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2; Parte 8, págs. 14, 29)',
      'Identificar y mantener información precisa y estandarizada sobre los componentes requeridos para la entrega y operación de los servicios.',
      ARRAY['Criterios documentados de alcance y definición de Elementos de Configuración (CIs).', 'Estructura estándar de atributos requeridos por tipología de CI (versión, estado, responsable, ubicación).', 'Procedimiento para el alta, modificación y retiro de registros de CIs.', 'Pendiente de verificar: taxonomía detallada de CIs lógicos vs. físicos en la guía de práctica de ITIL 4.']::text[],
      'Seleccionar una muestra de servicios en producción y revisar que sus componentes críticos estén catalogados como CIs con todos sus atributos mandatorios completos en el repositorio.',
      'Errores en la toma de decisiones operativas por falta de visibilidad técnica sobre los componentes que sostienen los servicios.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Elemento de configuración (CI)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2; Parte 8, págs. 14, 29)',
      control_objective = 'Identificar y mantener información precisa y estandarizada sobre los componentes requeridos para la entrega y operación de los servicios.',
      expected_evidence = ARRAY['Criterios documentados de alcance y definición de Elementos de Configuración (CIs).', 'Estructura estándar de atributos requeridos por tipología de CI (versión, estado, responsable, ubicación).', 'Procedimiento para el alta, modificación y retiro de registros de CIs.', 'Pendiente de verificar: taxonomía detallada de CIs lógicos vs. físicos en la guía de práctica de ITIL 4.']::text[],
      audit_test = 'Seleccionar una muestra de servicios en producción y revisar que sus componentes críticos estén catalogados como CIs con todos sus atributos mandatorios completos en el repositorio.',
      associated_risk = 'Errores en la toma de decisiones operativas por falta de visibilidad técnica sobre los componentes que sostienen los servicios.',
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
      'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2; Parte 8, págs. 14, 29)',
      'Mantener en la CMDB las relaciones e interdependencias entre CIs para respaldar la evaluación de impacto en incidentes, problemas y cambios.',
      ARRAY['Repositorio o base de datos de gestión de la configuración (CMDB) operativo y mantenido.', 'Diagramas lógicos de arquitectura o mapas de dependencias de servicios derivados de la CMDB.', 'Evidencia del uso de la CMDB en las solicitudes de cambio para análisis de impacto técnico.', 'Pendiente de verificar: arquitectura de integración con el Sistema de Gestión de la Configuración (CMS).']::text[],
      'Verificar en la CMDB la cadena de dependencias de un servicio crítico (aplicación, base de datos, servidor y red) y corroborar que se utilizó para proyectar impactos en cambios recientes.',
      'Despliegue de cambios fallidos o diagnóstico incorrecto de incidentes graves por desconocimiento de las dependencias e interconexiones de los sistemas.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Base de datos de configuración (CMDB)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2; Parte 8, págs. 14, 29)',
      control_objective = 'Mantener en la CMDB las relaciones e interdependencias entre CIs para respaldar la evaluación de impacto en incidentes, problemas y cambios.',
      expected_evidence = ARRAY['Repositorio o base de datos de gestión de la configuración (CMDB) operativo y mantenido.', 'Diagramas lógicos de arquitectura o mapas de dependencias de servicios derivados de la CMDB.', 'Evidencia del uso de la CMDB en las solicitudes de cambio para análisis de impacto técnico.', 'Pendiente de verificar: arquitectura de integración con el Sistema de Gestión de la Configuración (CMS).']::text[],
      audit_test = 'Verificar en la CMDB la cadena de dependencias de un servicio crítico (aplicación, base de datos, servidor y red) y corroborar que se utilizó para proyectar impactos en cambios recientes.',
      associated_risk = 'Despliegue de cambios fallidos o diagnóstico incorrecto de incidentes graves por desconocimiento de las dependencias e interconexiones de los sistemas.',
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
      'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2, pág. 14)',
      'Validar periódicamente que los registros de la CMDB reflejen con exactitud la infraestructura real instalada en los entornos activos.',
      ARRAY['Programa o procedimiento formal de auditorías periódicas de configuración.', 'Reportes de conciliación entre registros de la CMDB y herramientas automáticas de escaneo de red.', 'Bitácora de discrepancias identificadas y plan de remediación de CIs desactualizados.', 'Pendiente de verificar: umbrales de tolerancia de exactitud recomendados en la documentación técnica de ITIL 4.']::text[],
      'Ejecutar un barrido de red o cotejar un reporte de activos virtualizados en hipervisores frente a la CMDB, identificando elementos en producción no registrados o dados de baja erróneamente.',
      'Degradación de la confianza operativa en la CMDB, provocando ceguera administrativa sobre modificaciones no autorizadas en producción.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Verificación y conciliación de la CMDB',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2, pág. 14)',
      control_objective = 'Validar periódicamente que los registros de la CMDB reflejen con exactitud la infraestructura real instalada en los entornos activos.',
      expected_evidence = ARRAY['Programa o procedimiento formal de auditorías periódicas de configuración.', 'Reportes de conciliación entre registros de la CMDB y herramientas automáticas de escaneo de red.', 'Bitácora de discrepancias identificadas y plan de remediación de CIs desactualizados.', 'Pendiente de verificar: umbrales de tolerancia de exactitud recomendados en la documentación técnica de ITIL 4.']::text[],
      audit_test = 'Ejecutar un barrido de red o cotejar un reporte de activos virtualizados en hipervisores frente a la CMDB, identificando elementos en producción no registrados o dados de baja erróneamente.',
      associated_risk = 'Degradación de la confianza operativa en la CMDB, provocando ceguera administrativa sobre modificaciones no autorizadas en producción.',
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
      'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2; Parte 7, págs. 14, 28)',
      'Establecer y salvaguardar líneas base aprobadas de configuración para permitir reconstrucciones seguras y controlar desviaciones operativas.',
      ARRAY['Registros formales de aprobación de líneas base de configuración (baselines) por versión de servicio.', 'Repositorios seguros de imágenes maestras o plantillas de configuración versionadas.', 'Registros de detección y corrección de desvíos de configuración (configuration drift).', 'Pendiente de verificar: criterios de gestión de configuración inmutable (IaC) en publicaciones avanzadas de ITIL 4.']::text[],
      'Seleccionar servidores o instancias en producción y comparar sus parámetros de configuración y versiones de software instaladas frente a la línea base aprobada.',
      'Desestabilización de entornos por desvíos no documentados y dificultad para recuperar servicios en caso de contingencia.',
      true
    ) RETURNING id INTO v_card_id;
  ELSE
    UPDATE audit_cards SET
      title = 'Línea base de configuración (baseline)',
      framework_id = v_itil_id,
      source_id = v_source_id,
      category = 'Gestión de la configuración del servicio',
      reference_text = 'Práctica de gestión de servicios: Gestión de la configuración del servicio (Parte 4, Subsección 4.2; Parte 7, págs. 14, 28)',
      control_objective = 'Establecer y salvaguardar líneas base aprobadas de configuración para permitir reconstrucciones seguras y controlar desviaciones operativas.',
      expected_evidence = ARRAY['Registros formales de aprobación de líneas base de configuración (baselines) por versión de servicio.', 'Repositorios seguros de imágenes maestras o plantillas de configuración versionadas.', 'Registros de detección y corrección de desvíos de configuración (configuration drift).', 'Pendiente de verificar: criterios de gestión de configuración inmutable (IaC) en publicaciones avanzadas de ITIL 4.']::text[],
      audit_test = 'Seleccionar servidores o instancias en producción y comparar sus parámetros de configuración y versiones de software instaladas frente a la línea base aprobada.',
      associated_risk = 'Desestabilización de entornos por desvíos no documentados y dificultad para recuperar servicios en caso de contingencia.',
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
