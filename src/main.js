import { supabase } from './supabase.js';

// Estado global de la aplicación
const state = {
  allCards: [],
  filteredCards: [],
  strategicKeywords: [],
  selectedFramework: 'all', // 'all' | 'ITIL 4' | 'ISO/IEC 20000-1'
  searchQuery: '',
  selectedKeyword: null,
  isLoading: true,
  visibleFields: {
    reference: true,
    objective: true,
    evidence: true,
    test: true,
    risk: true
  }
};

// Elementos del DOM
const DOM = {
  searchInput: document.getElementById('search-input'),
  clearSearchBtn: document.getElementById('clear-search-btn'),
  fieldsCheckboxGroup: document.getElementById('fields-checkbox-group'),
  fieldsCountIndicator: document.getElementById('fields-count-indicator'),
  fieldsRuleAlert: document.getElementById('fields-rule-alert'),
  frameworkFilters: document.getElementById('framework-filters'),
  keywordsCloud: document.getElementById('keywords-cloud'),
  resetKeywordsBtn: document.getElementById('reset-keywords-btn'),
  cardsContainer: document.getElementById('cards-container'),
  resultsCount: document.getElementById('results-count'),
  activeFiltersBadges: document.getElementById('active-filters-badges'),
  emptyState: document.getElementById('empty-state'),
  loadingState: document.getElementById('loading-state'),
  resetAllBtn: document.getElementById('reset-all-btn'),
  countAll: document.getElementById('count-all'),
  countItil: document.getElementById('count-itil'),
  countIso: document.getElementById('count-iso')
};

// Utilidad: Normalizar texto para búsqueda insensible a mayúsculas y acentos
function normalizeText(text) {
  if (!text) return '';
  return text
    .toString()
    .normalize('NFD')
    .replace(/[\u0300-\u036f]/g, '')
    .toLowerCase()
    .trim();
}

// Inicialización de la aplicación
async function initApp() {
  setupEventListeners();
  await fetchAuditCards();
}

// Configurar listeners de eventos de la interfaz
function setupEventListeners() {
  // Búsqueda en tiempo real con debounce
  let debounceTimer;
  DOM.searchInput.addEventListener('input', (e) => {
    clearTimeout(debounceTimer);
    const value = e.target.value;
    DOM.clearSearchBtn.classList.toggle('visible', Boolean(value));
    
    debounceTimer = setTimeout(() => {
      state.searchQuery = value;
      applyFiltersAndRender();
    }, 180);
  });

  // Botón para limpiar campo de búsqueda
  DOM.clearSearchBtn.addEventListener('click', () => {
    DOM.searchInput.value = '';
    DOM.clearSearchBtn.classList.remove('visible');
    state.searchQuery = '';
    DOM.searchInput.focus();
    applyFiltersAndRender();
  });

  // Selector interactivo de campos visibles (Mínimo 3, Máximo 5)
  if (DOM.fieldsCheckboxGroup) {
    DOM.fieldsCheckboxGroup.addEventListener('click', (e) => {
      const pill = e.target.closest('.field-check-pill');
      if (!pill) return;
      e.preventDefault(); // Control manual seguro

      const fieldKey = pill.dataset.field;
      const isCurrentlyActive = state.visibleFields[fieldKey];
      const activeCount = Object.values(state.visibleFields).filter(Boolean).length;

      // Si intenta desactivar pero ya quedan solo 3 campos (Requisito: Mínimo 3)
      if (isCurrentlyActive && activeCount <= 3) {
        DOM.fieldsRuleAlert.classList.remove('hidden');
        setTimeout(() => {
          DOM.fieldsRuleAlert.classList.add('hidden');
        }, 4000);
        return;
      }

      // Conmutar estado
      state.visibleFields[fieldKey] = !isCurrentlyActive;
      pill.classList.toggle('active', state.visibleFields[fieldKey]);
      DOM.fieldsRuleAlert.classList.add('hidden');

      const newCount = Object.values(state.visibleFields).filter(Boolean).length;
      DOM.fieldsCountIndicator.textContent = `${newCount} de 5 activos`;

      // Aplicar visibilidad en tiempo real sobre las tarjetas
      applySectionVisibility();
    });
  }

  // Filtros por marco (Todos, ITIL 4, ISO/IEC 20000-1)
  DOM.frameworkFilters.addEventListener('click', (e) => {
    const pill = e.target.closest('.filter-pill');
    if (!pill) return;

    DOM.frameworkFilters.querySelectorAll('.filter-pill').forEach(btn => btn.classList.remove('active'));
    pill.classList.add('active');

    state.selectedFramework = pill.dataset.framework;
    applyFiltersAndRender();
  });

  // Restablecer filtro de palabras clave
  DOM.resetKeywordsBtn.addEventListener('click', () => {
    setKeywordFilter(null);
  });

  // Botón restablecer todo desde estado vacío
  DOM.resetAllBtn.addEventListener('click', () => {
    resetAllFilters();
  });
}

// Cargar fichas publicadas desde Supabase con joins
async function fetchAuditCards() {
  DOM.loadingState.classList.remove('hidden');
  DOM.cardsContainer.innerHTML = '';
  DOM.emptyState.classList.add('hidden');

  try {
    const { data: cards, error } = await supabase
      .from('audit_cards')
      .select(`
        id,
        code,
        title,
        category,
        reference_text,
        control_objective,
        expected_evidence,
        audit_test,
        associated_risk,
        published,
        frameworks ( id, name ),
        sources ( id, title ),
        card_keywords (
          keywords ( id, name, synonyms )
        )
      `)
      .eq('published', true)
      .order('code', { ascending: true });

    if (error) {
      throw error;
    }

    state.allCards = (cards || []).map(formatCardData);
    state.isLoading = false;

    // Extraer índice estratégico de palabras clave (entre 15 y 50 palabras)
    extractStrategicKeywords();
    renderKeywordsIndex();
    updateFrameworkCounts();
    applyFiltersAndRender();

  } catch (err) {
    console.error('Error cargando fichas desde Supabase:', err);
    DOM.loadingState.innerHTML = `
      <div style="color: #ef4444; max-width: 480px; text-align: center;">
        <p style="font-weight: 700; font-size: 1.1rem; margin-bottom: 0.5rem;">Error de conexión con la base de datos</p>
        <p style="font-size: 0.88rem; color: #64748b;">${err.message || 'No fue posible consultar Supabase.'}</p>
      </div>
    `;
  }
}

// Formatear datos de ficha para un uso consistente en la UI
function formatCardData(raw) {
  const frameworkName = raw.frameworks?.name || 'General';
  const sourceTitle = raw.sources?.title || '';

  // Parsear lista de evidencias
  let evidenceList = [];
  if (Array.isArray(raw.expected_evidence)) {
    evidenceList = raw.expected_evidence;
  } else if (typeof raw.expected_evidence === 'string') {
    evidenceList = raw.expected_evidence.split('\n').filter(line => line.trim().length > 0);
  }

  // Parsear palabras clave y sinónimos
  const keywords = [];
  const synonyms = [];

  if (raw.card_keywords && Array.isArray(raw.card_keywords)) {
    raw.card_keywords.forEach(ck => {
      if (ck.keywords?.name) {
        keywords.push(ck.keywords.name);
      }
      if (ck.keywords?.synonyms) {
        if (Array.isArray(ck.keywords.synonyms)) {
          synonyms.push(...ck.keywords.synonyms);
        } else if (typeof ck.keywords.synonyms === 'string') {
          ck.keywords.synonyms.split(',').forEach(s => synonyms.push(s.trim()));
        }
      }
    });
  }

  return {
    id: raw.id,
    code: raw.code || '',
    title: raw.title || '',
    framework: frameworkName,
    category: raw.category || '',
    referenceText: raw.reference_text || '',
    controlObjective: raw.control_objective || '',
    expectedEvidence: evidenceList,
    auditTest: raw.audit_test || '',
    associatedRisk: raw.associated_risk || '',
    sourceTitle: sourceTitle,
    keywords: [...new Set(keywords)],
    synonyms: [...new Set(synonyms.filter(Boolean))]
  };
}

// Extraer entre 15 y 50 palabras clave estratégicas con mayor representatividad
function extractStrategicKeywords() {
  const freqMap = new Map();

  state.allCards.forEach(card => {
    card.keywords.forEach(kw => {
      const clean = kw.trim();
      if (clean) {
        freqMap.set(clean, (freqMap.get(clean) || 0) + 1);
      }
    });
  });

  // Ordenar por frecuencia descendente y luego alfabéticamente
  const sorted = Array.from(freqMap.entries())
    .sort((a, b) => b[1] - a[1] || a[0].localeCompare(b[0]))
    .map(entry => entry[0]);

  // Tomamos hasta 40 palabras clave estratégicas (cumple el rango de 15 a 50 del profesor)
  state.strategicKeywords = sorted.slice(0, 36);
}

// Renderizar el índice de palabras clave
function renderKeywordsIndex() {
  DOM.keywordsCloud.innerHTML = '';

  state.strategicKeywords.forEach(kw => {
    const chip = document.createElement('button');
    chip.type = 'button';
    chip.className = 'keyword-chip';
    chip.textContent = kw;
    chip.setAttribute('data-keyword', kw);

    if (state.selectedKeyword === kw) {
      chip.classList.add('active');
    }

    chip.addEventListener('click', () => {
      if (state.selectedKeyword === kw) {
        setKeywordFilter(null);
      } else {
        setKeywordFilter(kw);
      }
    });

    DOM.keywordsCloud.appendChild(chip);
  });
}

// Establecer o limpiar filtro por palabra clave
function setKeywordFilter(keyword) {
  state.selectedKeyword = keyword;

  // Actualizar estado visual de los chips
  DOM.keywordsCloud.querySelectorAll('.keyword-chip').forEach(chip => {
    chip.classList.toggle('active', chip.dataset.keyword === keyword);
  });

  applyFiltersAndRender();
}

// Actualizar contadores de las pestañas de marco
function updateFrameworkCounts() {
  const itilCount = state.allCards.filter(c => c.framework.includes('ITIL')).length;
  const isoCount = state.allCards.filter(c => c.framework.includes('20000')).length;

  DOM.countAll.textContent = state.allCards.length;
  DOM.countItil.textContent = itilCount;
  DOM.countIso.textContent = isoCount;
}

// Filtrar fichas y renderizar
function applyFiltersAndRender() {
  const query = normalizeText(state.searchQuery);
  const framework = state.selectedFramework;
  const keywordFilter = state.selectedKeyword ? normalizeText(state.selectedKeyword) : null;

  state.filteredCards = state.allCards.filter(card => {
    // 1. Filtro por marco
    if (framework !== 'all') {
      if (!card.framework.toLowerCase().includes(framework.toLowerCase().replace('iso/iec ', ''))) {
        return false;
      }
    }

    // 2. Filtro por palabra clave seleccionada en el índice
    if (keywordFilter) {
      const matchCardKw = card.keywords.some(k => normalizeText(k) === keywordFilter);
      const matchCardSyn = card.synonyms.some(s => normalizeText(s) === keywordFilter);
      if (!matchCardKw && !matchCardSyn) {
        return false;
      }
    }

    // 3. Filtro por texto de búsqueda (código, título, numeral, referencia, control, prueba, riesgo, palabras clave, sinónimos)
    if (query) {
      const inCode = normalizeText(card.code).includes(query);
      const inTitle = normalizeText(card.title).includes(query);
      const inCategory = normalizeText(card.category).includes(query);
      const inReference = normalizeText(card.referenceText).includes(query);
      const inObjective = normalizeText(card.controlObjective).includes(query);
      const inAuditTest = normalizeText(card.auditTest).includes(query);
      const inRisk = normalizeText(card.associatedRisk).includes(query);
      const inKeywords = card.keywords.some(k => normalizeText(k).includes(query));
      const inSynonyms = card.synonyms.some(s => normalizeText(s).includes(query));

      if (!inCode && !inTitle && !inCategory && !inReference && !inObjective && !inAuditTest && !inRisk && !inKeywords && !inSynonyms) {
        return false;
      }
    }

    return true;
  });

  renderCardsList();
  renderResultsMeta();
}

// Renderizar las tarjetas de auditoría en el DOM
function renderCardsList() {
  DOM.loadingState.classList.add('hidden');
  DOM.cardsContainer.innerHTML = '';

  if (state.filteredCards.length === 0) {
    DOM.emptyState.classList.remove('hidden');
    return;
  }

  DOM.emptyState.classList.add('hidden');

  const fragment = document.createDocumentFragment();

  state.filteredCards.forEach(card => {
    const cardEl = createAuditCardElement(card);
    fragment.appendChild(cardEl);
  });

  DOM.cardsContainer.appendChild(fragment);
}

// Aplicar visibilidad de secciones dinámicas en todas las tarjetas
function applySectionVisibility() {
  document.querySelectorAll('.audit-card').forEach(cardEl => {
    Object.entries(state.visibleFields).forEach(([fieldKey, isVisible]) => {
      const sectionEl = cardEl.querySelector(`[data-field-section="${fieldKey}"]`);
      if (sectionEl) {
        sectionEl.style.display = isVisible ? '' : 'none';
      }
    });
  });
}

// Crear el elemento HTML de una ficha de auditoría
function createAuditCardElement(card) {
  const isItil = card.framework.includes('ITIL');
  const cardDiv = document.createElement('article');
  cardDiv.className = `audit-card ${isItil ? 'itil-card' : 'iso-card'}`;
  cardDiv.setAttribute('id', `card-${card.code}`);

  // 1. Norma / Numeral / Apartado
  const referenceHtml = card.referenceText ? `
    <div class="reference-box" data-field-section="reference" style="display: ${state.visibleFields.reference ? '' : 'none'};">
      <div class="section-label" style="color: #475569; margin-bottom: 0.2rem;">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1-0.5-0.05"/>
          <path d="M6 2v20"/>
        </svg>
        <span>1. Norma / Numeral / Apartado</span>
      </div>
      <div class="section-text" style="font-weight: 600; color: #1e293b;">${escapeHtml(card.referenceText)}</div>
    </div>
  ` : '';

  // 2. Objetivo de control (máximo 2 líneas)
  const objectiveHtml = card.controlObjective ? `
    <div class="audit-section objective-box" data-field-section="objective" style="display: ${state.visibleFields.objective ? '' : 'none'};">
      <div class="section-label">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="12" cy="12" r="10"/>
          <circle cx="12" cy="12" r="6"/>
          <circle cx="12" cy="12" r="2"/>
        </svg>
        <span>2. Objetivo de Control</span>
      </div>
      <div class="section-text">${escapeHtml(card.controlObjective)}</div>
    </div>
  ` : '';

  // 3. Evidencias esperadas: viñetas cortas
  let evidenceHtml = '';
  if (card.expectedEvidence && card.expectedEvidence.length > 0) {
    const itemsHtml = card.expectedEvidence.map(item => `
      <li class="evidence-item">
        <span class="evidence-bullet">✓</span>
        <span>${escapeHtml(item)}</span>
      </li>
    `).join('');

    evidenceHtml = `
      <div class="audit-section evidence-box" data-field-section="evidence" style="display: ${state.visibleFields.evidence ? '' : 'none'};">
        <div class="section-label">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M14 2H6a2 2 0 0 0-2 2v16a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2V8z"/>
            <polyline points="14 2 14 8 20 8"/>
            <line x1="16" y1="13" x2="8" y2="13"/>
            <line x1="16" y1="17" x2="8" y2="17"/>
            <polyline points="10 9 9 9 8 9"/>
          </svg>
          <span>3. Evidencia Esperada en Auditoría</span>
        </div>
        <ul class="evidence-list">
          ${itemsHtml}
        </ul>
      </div>
    `;
  }

  // 4. Prueba o técnica de auditoría recomendada
  const testHtml = card.auditTest ? `
    <div class="audit-section test-box" data-field-section="test" style="display: ${state.visibleFields.test ? '' : 'none'};">
      <div class="section-label">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <circle cx="11" cy="11" r="8"/>
          <line x1="21" y1="21" x2="16.65" y2="16.65"/>
          <path d="m9 11 2 2 4-4"/>
        </svg>
        <span>4. Prueba / Técnica Recomendada</span>
      </div>
      <div class="section-text">${escapeHtml(card.auditTest)}</div>
    </div>
  ` : '';

  // 5. Riesgo asociado (máximo 2 líneas)
  const riskHtml = card.associatedRisk ? `
    <div class="audit-section risk-box" data-field-section="risk" style="display: ${state.visibleFields.risk ? '' : 'none'};">
      <div class="section-label">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="m21.73 18-8-14a2 2 0 0 0-3.48 0l-8 14A2 2 0 0 0 4 21h16a2 2 0 0 0 1.73-3Z"/>
          <line x1="12" y1="9" x2="12" y2="13"/>
          <line x1="12" y1="17" x2="12.01" y2="17"/>
        </svg>
        <span>5. Riesgo Asociado</span>
      </div>
      <div class="section-text">${escapeHtml(card.associatedRisk)}</div>
    </div>
  ` : '';

  // Palabras clave en la tarjeta
  const keywordsHtml = card.keywords.map(kw => `
    <button type="button" class="card-kw-tag" data-kw="${escapeHtml(kw)}">${escapeHtml(kw)}</button>
  `).join('');

  cardDiv.innerHTML = `
    <header class="card-header">
      <div class="card-badges">
        <span class="code-badge">${escapeHtml(card.code)}</span>
        <span class="framework-badge ${isItil ? 'itil' : 'iso'}">${escapeHtml(card.framework)}</span>
      </div>
      <h2 class="card-title">${escapeHtml(card.title)}</h2>
      <div class="category-tag">
        <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
          <path d="M22 19a2 2 0 0 1-2 2H4a2 2 0 0 1-2-2V5a2 2 0 0 1 2-2h5l2 3h9a2 2 0 0 1 2 2z"/>
        </svg>
        <span>${escapeHtml(card.category)}</span>
      </div>
    </header>

    <div class="card-body">
      ${referenceHtml}
      ${objectiveHtml}
      ${evidenceHtml}
      ${testHtml}
      ${riskHtml}
    </div>

    <footer class="card-footer">
      <div class="card-keywords-list">
        ${keywordsHtml}
      </div>
      ${card.sourceTitle ? `
        <div class="card-source-info" title="${escapeHtml(card.sourceTitle)}">
          <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
            <path d="M4 19.5v-15A2.5 2.5 0 0 1 6.5 2H20v20H6.5a2.5 2.5 0 0 1-0.5-0.05"/>
          </svg>
          <span>Fuente: ${escapeHtml(card.sourceTitle)}</span>
        </div>
      ` : ''}
    </footer>
  `;

  // Añadir eventos a las etiquetas de palabras clave de la tarjeta
  cardDiv.querySelectorAll('.card-kw-tag').forEach(tag => {
    tag.addEventListener('click', (e) => {
      e.stopPropagation();
      const kw = tag.dataset.kw;
      setKeywordFilter(kw);
      DOM.searchInput.scrollIntoView({ behavior: 'smooth', block: 'center' });
    });
  });

  return cardDiv;
}

// Renderizar barra de metadatos (contador de resultados y badges activos)
function renderResultsMeta() {
  const total = state.filteredCards.length;
  const max = state.allCards.length;

  DOM.resultsCount.innerHTML = `Mostrando <strong>${total}</strong> de <strong>${max}</strong> fichas de auditoría`;

  // Renderizar badges de filtros activos
  DOM.activeFiltersBadges.innerHTML = '';

  if (state.selectedFramework !== 'all') {
    const badge = document.createElement('span');
    badge.className = 'active-badge';
    badge.innerHTML = `Marco: ${state.selectedFramework} <span style="cursor:pointer;" title="Quitar filtro">×</span>`;
    badge.querySelector('span').addEventListener('click', () => {
      DOM.frameworkFilters.querySelector('[data-framework="all"]').click();
    });
    DOM.activeFiltersBadges.appendChild(badge);
  }

  if (state.selectedKeyword) {
    const badge = document.createElement('span');
    badge.className = 'active-badge';
    badge.innerHTML = `Palabra: "${state.selectedKeyword}" <span style="cursor:pointer;" title="Quitar filtro">×</span>`;
    badge.querySelector('span').addEventListener('click', () => {
      setKeywordFilter(null);
    });
    DOM.activeFiltersBadges.appendChild(badge);
  }

  if (state.searchQuery.trim()) {
    const badge = document.createElement('span');
    badge.className = 'active-badge';
    badge.innerHTML = `Búsqueda: "${state.searchQuery}" <span style="cursor:pointer;" title="Limpiar búsqueda">×</span>`;
    badge.querySelector('span').addEventListener('click', () => {
      DOM.clearSearchBtn.click();
    });
    DOM.activeFiltersBadges.appendChild(badge);
  }
}

// Restablecer todos los filtros y búsqueda
function resetAllFilters() {
  state.searchQuery = '';
  state.selectedKeyword = null;
  state.selectedFramework = 'all';

  DOM.searchInput.value = '';
  DOM.clearSearchBtn.classList.remove('visible');

  DOM.frameworkFilters.querySelectorAll('.filter-pill').forEach(btn => {
    btn.classList.toggle('active', btn.dataset.framework === 'all');
  });

  DOM.keywordsCloud.querySelectorAll('.keyword-chip').forEach(chip => {
    chip.classList.remove('active');
  });

  applyFiltersAndRender();
}

// Utilidad simple para escapar HTML y prevenir inyecciones
function escapeHtml(text) {
  if (text === null || text === undefined) return '';
  const map = {
    '&': '&amp;',
    '<': '&lt;',
    '>': '&gt;',
    '"': '&quot;',
    "'": '&#039;'
  };
  return text.toString().replace(/[&<>"']/g, m => map[m]);
}

// Iniciar app al cargar el DOM
document.addEventListener('DOMContentLoaded', initApp);
