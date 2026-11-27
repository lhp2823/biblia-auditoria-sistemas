# Biblia de Auditoría de Sistemas

> **Aplicación en Vivo:** [https://biblia-auditoria-sistemas.vercel.app](https://biblia-auditoria-sistemas.vercel.app)

Biblioteca digital de consulta académica especializada para auditoría de servicios de TI, enfocada en los marcos de referencia **ITIL 4** e **ISO/IEC 20000-1**.

Desarrollada como proyecto académico de Ingeniería de Sistemas para la asignatura **Auditoría de Sistemas**.

---

## 📌 Descripción del Proyecto

La **Biblia de Auditoría de Sistemas** es una aplicación web consultiva diseñada para estudiantes, docentes y auditores de TI. Funciona como un diccionario y buscador especializado que permite consultar en tiempo real fichas técnicas de auditoría con sus referencias exactas, objetivos de control, evidencias esperadas, pruebas de auditoría y riesgos asociados.

### Marcos de Referencia Soportados
- **ITIL 4:** Prácticas de gestión de incidentes, problemas, habilitación del cambio, seguridad de la información, gestión de activos de TI (ITAM) y gestión de la configuración (CMDB).
- **ISO/IEC 20000-1:** Requisitos auditables del Sistema de Gestión de Servicios (SGS), cláusulas de operación (8.6.1, 8.6.3, 8.5.1), evaluación del desempeño (9.1, 9.4) y mejora continua (10.1).

---

## 🚀 Tecnologías y Arquitectura

La solución sigue una arquitectura limpia, sin sobrecarga de frameworks, altamente mantenible y orientada a rendimiento:

- **HTML5:** Estructura semántica y accesible.
- **CSS3:** Diseño visual adaptativo (*mobile-first*), tipografía sobria y moderna (`Plus Jakarta Sans` y `JetBrains Mono`) y componentes basados en Flexbox y CSS Grid.
- **JavaScript (ES6+):** Lógica reactiva de búsqueda, debounce en tiempo real, normalización fonética/ortográfica y manipulación del DOM.
- **Vite:** Entorno de desarrollo ultrarrápido y compilador optimizado para producción (`dist`).
- **Supabase (PostgreSQL):** Base de datos relacional con Row Level Security (RLS) y cliente oficial `@supabase/supabase-js`.
- **GitHub:** Control de versiones del código fuente.
- **Vercel:** Plataforma de despliegue y alojamiento continuo.

---

## 📋 Requisitos Académicos Cumplidos

1. **Buscador Dinámico:** Búsqueda en tiempo real por palabras clave, numerales normativos (ej. `8.6.1`, `4.2`), códigos de ficha (ej. `AF-ITIL-INC-001`), conceptos y controles.
2. **Índice Estratégico:** Nube interactiva con más de 30 términos clave estratégicos para filtrado con un solo clic.
3. **Fichas de Auditoría Estandarizadas:** Cada ficha contiene los 5 elementos fundamentales:
   - Referencia exacta al estándar, cláusula o práctica.
   - Objetivo de control.
   - Evidencias esperadas de auditoría (como lista estructurada).
   - Prueba o técnica de auditoría recomendada.
   - Riesgo operacional asociado.
4. **Filtros por Marco:** Segmentación instantánea entre ITIL 4, ISO/IEC 20000-1 y vista consolidada.
5. **Cero Transaccionalidad Innecesaria:** Enfoque 100% consultivo y académico.

---

## 📁 Estructura del Repositorio

```text
biblia-auditoria-sistemas/
├── index.html                   # Entrada principal de la aplicación web
├── package.json                 # Metadatos, dependencias y scripts de npm
├── .gitignore                   # Exclusión de node_modules, dist y archivos .env
├── .env.example                 # Plantilla de variables de entorno requeridas
├── README.md                    # Documentación técnica y académica completa
├── data/
│   └── fichas_auditoria_01_20.json   # JSON con el primer bloque de 20 fichas
├── scripts/
│   ├── import-audit-cards.js    # Script Node.js para importación segura vía Supabase
│   ├── generate-sql.js          # Generador de sentencias SQL nativas
│   └── insert_20_fichas.sql     # Script SQL autónomo para carga directa en Supabase
└── src/
    ├── main.js                  # Lógica del cliente, búsqueda en tiempo real y UI
    ├── supabase.js              # Inicialización segura del cliente Supabase
    └── style.css                # Sistema de diseño, tokens CSS y responsividad
```

---

## 🗄️ Esquema de Base de Datos (Supabase)

La base de datos relacional en PostgreSQL está compuesta por 5 tablas conectadas mediante claves foráneas y restricciones de integridad:

```mermaid
erDiagram
    frameworks ||--o{ audit_cards : clasifica
    sources ||--o{ audit_cards : referencia
    audit_cards ||--o{ card_keywords : vincula
    keywords ||--o{ card_keywords : asocia

    frameworks {
        uuid id PK
        text name
        text description
        timestamp created_at
    }

    sources {
        uuid id PK
        text title
        text source_type
        text reference_url
        text notes
        timestamp created_at
    }

    audit_cards {
        uuid id PK
        text code UK
        text title
        uuid framework_id FK
        uuid source_id FK
        text category
        text reference_text
        text control_objective
        text_array expected_evidence
        text audit_test
        text associated_risk
        boolean published
        timestamp created_at
    }

    keywords {
        uuid id PK
        text name UK
        text synonyms
        timestamp created_at
    }

    card_keywords {
        uuid card_id PK, FK
        uuid keyword_id PK, FK
    }
```

---

## ⚙️ Instalación y Ejecución Local

### 1. Clonar el repositorio
```bash
git clone https://github.com/tu-usuario/biblia-auditoria-sistemas.git
cd biblia-auditoria-sistemas
```

### 2. Instalar dependencias
```bash
npm install
```

### 3. Configurar variables de entorno
Crea un archivo `.env.local` en la raíz del proyecto (basado en `.env.example`):

```env
# Variables públicas para Vite (Frontend)
VITE_SUPABASE_URL=https://tu-proyecto.supabase.co
VITE_SUPABASE_PUBLISHABLE_KEY=sb_publishable_tu_clave_anon

# Variable administrativa (únicamente necesaria para ejecutar el script local de importación)
SUPABASE_SERVICE_ROLE_KEY=tu_clave_service_role_secreta
```

### 4. Importar fichas a la base de datos (si no han sido importadas)
Puedes cargar las 20 fichas ejecutando el script de importación:
```bash
npm run import:cards
```
*O alternativamente, ejecutando el archivo `scripts/insert_20_fichas.sql` en el SQL Editor de Supabase.*

### 5. Iniciar servidor de desarrollo
```bash
npm run dev
```
Abre en tu navegador la dirección indicada (por defecto `http://localhost:5173`).

### 6. Compilar para producción
```bash
npm run build
```
Los artefactos optimizados se generarán en la carpeta `dist/`.

---

## 🌐 Despliegue en Vercel

1. Sube el código fuente a un repositorio en **GitHub**.
2. Ingresa a [Vercel](https://vercel.com/) e importa el repositorio de GitHub.
3. Vercel detectará automáticamente que es un proyecto **Vite**:
   - **Build Command:** `npm run build`
   - **Output Directory:** `dist`
   - **Install Command:** `npm install`
4. En la sección **Environment Variables**, agrega las dos variables públicas:
   - `VITE_SUPABASE_URL` = `https://tu-proyecto.supabase.co`
   - `VITE_SUPABASE_PUBLISHABLE_KEY` = `sb_publishable_...`
5. Haz clic en **Deploy**. ¡Tu Biblia de Auditoría estará disponible con una URL pública segura!

---

## 🔒 Consideraciones de Seguridad
- Las políticas de seguridad **Row Level Security (RLS)** están activadas en Supabase.
- El cliente web público utiliza únicamente la clave anon/publishable con permisos exclusivos de lectura (`SELECT`) sobre registros con `published = true`.
- Ninguna clave privada o administrativa (`service_role`) está expuesta en el frontend ni en los commits de Git.

---

**Asignatura:** Auditoría de Sistemas  
**Programa:** Ingeniería de Sistemas  
**Grupo:** Grupo 6 (ITIL 4 e ISO/IEC 20000-1)  

### Integrantes del Grupo
1. **Leth Leyson Herrera Paredes**
2. **César Augusto Roa Díaz**
3. **Luis Carlos Rodriguez Duque**
4. **Lida Vanessa Serrano Marin**

**Año:** 2026
