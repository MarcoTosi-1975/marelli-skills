# Componenti Condivisi — TopBar, StatusBar, Sidebar, Panel

## TOPBAR — HTML

```html
<header id="topbar">

  <!-- Gruppo sinistra: azioni progetto -->
  <div class="topbar-group topbar-left">
    <span class="app-logo">⚙ DB Editor</span>
    <div class="topbar-separator"></div>

    <!-- Pulsanti principali -->
    <button class="topbar-btn" id="btn-open" title="Apri progetto">
      <span class="btn-icon">📂</span>
      <span class="btn-label">Open</span>
    </button>
    <button class="topbar-btn" id="btn-save" title="Salva progetto">
      <span class="btn-icon">💾</span>
      <span class="btn-label">Save</span>
    </button>

    <div class="topbar-separator"></div>

    <!-- Import / Validate ECATE -->
    <button class="topbar-btn" id="btn-import-ecate" title="Importa file ECATE JSON">
      <span class="btn-icon">⬆</span>
      <span class="btn-label">Import Ecate</span>
    </button>
    <button class="topbar-btn" id="btn-validate-ecate" title="Valida JSON ECATE">
      <span class="btn-icon">✔</span>
      <span class="btn-label">Validate Ecate</span>
    </button>
  </div>

  <!-- Gruppo centrale: switch viste -->
  <div class="topbar-group topbar-center">
    <div class="view-switch">
      <button class="view-switch-btn active"
              data-switch="view-editor"
              title="Signal Editor">
        <span class="btn-icon">🔧</span> Editor
      </button>
      <button class="view-switch-btn"
              data-switch="view-comparison"
              title="DB Comparison">
        <span class="btn-icon">🔍</span> Comparison
      </button>
    </div>
  </div>

  <!-- Gruppo destra: info e stato -->
  <div class="topbar-group topbar-right">
    <!-- Combo Info -->
    <select id="combo-info" class="combo-info">
      <option value="">ℹ Info</option>
      <option value="about">About</option>
      <option value="shortcuts">Scorciatoie</option>
      <option value="log">Log console</option>
      <option value="debug">Debug mode</option>
    </select>

    <!-- Indicatori stato -->
    <span class="status-indicator" id="lv-indicator" title="Stato connessione LabVIEW">
      <span class="indicator-dot" id="lv-dot">●</span>
      <span class="indicator-label">LabVIEW</span>
    </span>

    <span class="status-indicator" id="db-indicator" title="DB caricati">
      <span class="indicator-dot neutral">●</span>
      <span id="db-count-label">0 DB</span>
    </span>
  </div>

</header>
```

## TOPBAR — CSS

```css
#topbar {
  display: flex;
  align-items: center;
  background: var(--surface-topbar);
  border-bottom: 2px solid var(--accent-primary);
  padding: 0 12px;
  gap: 0;
  user-select: none;
  z-index: 100;
}

.topbar-group {
  display: flex;
  align-items: center;
  gap: 4px;
}
.topbar-left  { flex: 1; }
.topbar-center { flex-shrink: 0; }
.topbar-right { flex: 1; justify-content: flex-end; gap: 8px; }

.app-logo {
  font-size: 14px;
  font-weight: 700;
  color: var(--accent-primary);
  letter-spacing: 0.05em;
  white-space: nowrap;
  padding-right: 8px;
}

.topbar-separator {
  width: 1px;
  height: 24px;
  background: var(--border-color);
  margin: 0 6px;
}

/* Pulsanti TopBar */
.topbar-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 5px 10px;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 5px;
  color: var(--text-primary);
  font-size: 12px;
  cursor: pointer;
  transition: all var(--transition);
  white-space: nowrap;
}
.topbar-btn:hover {
  background: var(--surface-hover);
  border-color: var(--accent-primary);
  color: var(--accent-primary);
}
.topbar-btn:active { transform: scale(0.97); }
.topbar-btn .btn-icon { font-size: 13px; }
.topbar-btn .btn-label { font-size: 11px; font-weight: 500; }

/* Switch viste */
.view-switch {
  display: flex;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 6px;
  padding: 2px;
  gap: 2px;
}
.view-switch-btn {
  padding: 4px 14px;
  background: none;
  border: none;
  border-radius: 4px;
  color: var(--text-muted);
  font-size: 12px;
  font-weight: 600;
  cursor: pointer;
  transition: all var(--transition);
  display: flex;
  align-items: center;
  gap: 5px;
}
.view-switch-btn:hover { color: var(--text-primary); background: var(--surface-hover); }
.view-switch-btn.active {
  background: var(--accent-primary);
  color: #fff;
  box-shadow: 0 2px 8px rgba(30,144,255,0.3);
}

/* Combo Info */
.combo-info {
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  color: var(--text-primary);
  padding: 4px 8px;
  border-radius: 5px;
  font-size: 12px;
  cursor: pointer;
}

/* Indicatori stato */
.status-indicator {
  display: flex;
  align-items: center;
  gap: 4px;
  font-size: 11px;
  color: var(--text-muted);
}
.indicator-dot { font-size: 10px; }
.indicator-dot.connected { color: var(--color-ok); }
.indicator-dot.disconnected { color: var(--color-error); }
.indicator-dot.neutral { color: var(--text-muted); }
```

## STATUSBAR — HTML + CSS

```html
<footer id="statusbar">
  <div class="status-left">
    <span class="status-chip" id="status-view">Vista: Editor</span>
    <span class="status-sep">|</span>
    <span class="status-chip" id="status-db">DB: —</span>
    <span class="status-sep">|</span>
    <span class="status-chip" id="status-signals">Segnali: 0</span>
    <span class="status-sep">|</span>
    <span class="status-chip" id="status-aliases">Alias: 0</span>
  </div>
  <div class="status-center">
    <span id="status-message" class="status-message"></span>
  </div>
  <div class="status-right">
    <span class="status-chip" id="status-log">LOG: OFF</span>
    <span class="status-sep">|</span>
    <span class="status-chip" id="status-lv">LV: —</span>
    <span class="status-chip" id="status-clock"></span>
  </div>
</footer>
```

```css
#statusbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  background: var(--surface-0);
  border-top: 1px solid var(--border-color);
  padding: 0 10px;
  font-size: 10px;
  color: var(--text-muted);
  user-select: none;
}
.status-left, .status-right {
  display: flex; align-items: center; gap: 4px;
}
.status-center { flex: 1; text-align: center; }
.status-chip { color: var(--text-muted); font-family: 'Consolas', monospace; }
.status-sep { color: var(--border-color); }
.status-message { font-size: 10px; color: var(--accent-secondary); }
.status-message.error { color: var(--color-error); }
.status-message.ok { color: var(--color-ok); }
```

```js
// StatusBar helpers
const StatusBar = {
  setMessage(msg, type = '') {
    const el = document.getElementById('status-message');
    el.textContent = msg;
    el.className = `status-message ${type}`;
    if (type === 'ok' || type === '') {
      setTimeout(() => el.textContent = '', 4000);
    }
  },
  update(key, value) {
    const el = document.getElementById(`status-${key}`);
    if (el) el.textContent = value;
  },
  initClock() {
    const tick = () => {
      const now = new Date();
      document.getElementById('status-clock').textContent =
        now.toLocaleTimeString('it-IT', { hour12: false });
    };
    tick();
    setInterval(tick, 1000);
  }
};
```

## SIDEBAR — HTML + CSS

```html
<!-- La sidebar è sempre 48px, solo icone -->
<aside id="sidebar">
  <!-- Menu2: Signal Editor -->
  <nav class="sidebar-menu" data-view="view-editor" id="menu2">
    <button class="side-btn active" data-section="signals" title="Signals">
      <span class="side-icon">⚡</span>
    </button>
    <button class="side-btn" data-section="cdd" title="CDD">
      <span class="side-icon">🔌</span>
    </button>
    <button class="side-btn" data-section="data_types" title="Data Types">
      <span class="side-icon">📐</span>
    </button>
    <button class="side-btn" data-section="variables" title="Variables">
      <span class="side-icon">📦</span>
    </button>
    <button class="side-btn" data-section="communication" title="Communication">
      <span class="side-icon">📡</span>
    </button>
    <div class="side-separator"></div>
    <button class="side-btn" data-section="aliases" title="Alias Manager">
      <span class="side-icon">🔗</span>
    </button>
    <div class="side-spacer"></div>
    <button class="side-btn side-btn-bottom" id="btn-side-settings" title="Impostazioni">
      <span class="side-icon">⚙</span>
    </button>
  </nav>

  <!-- Menu3: DB Comparison -->
  <nav class="sidebar-menu hidden" data-view="view-comparison" id="menu3">
    <button class="side-btn active" data-action="run-check" title="Esegui check">
      <span class="side-icon">⚡</span>
    </button>
    <button class="side-btn" data-action="validate-struct" title="Valida struttura">
      <span class="side-icon">✔</span>
    </button>
    <button class="side-btn" data-action="show-only-diff" title="Solo differenze">
      <span class="side-icon">≠</span>
    </button>
    <button class="side-btn" data-action="export-diff" title="Esporta diff">
      <span class="side-icon">⬇</span>
    </button>
    <div class="side-spacer"></div>
    <button class="side-btn" data-action="clear-comparison" title="Reset confronto">
      <span class="side-icon">↺</span>
    </button>
  </nav>
</aside>
```

```css
#sidebar {
  background: var(--surface-topbar);
  border-right: 1px solid var(--border-color);
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.sidebar-menu {
  display: flex;
  flex-direction: column;
  align-items: center;
  padding: 8px 0;
  gap: 2px;
  height: 100%;
}

.side-btn {
  width: 40px;
  height: 40px;
  background: none;
  border: none;
  border-radius: 8px;
  color: var(--text-muted);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  transition: all var(--transition);
  position: relative;
}
.side-btn:hover {
  background: var(--surface-hover);
  color: var(--text-primary);
}
.side-btn.active {
  background: var(--accent-subtle);
  color: var(--accent-primary);
}
.side-icon { font-size: 16px; }

.side-separator {
  width: 28px; height: 1px;
  background: var(--border-color);
  margin: 4px 0;
}
.side-spacer { flex: 1; }

/* Tooltip su hover */
.side-btn::after {
  content: attr(title);
  position: absolute;
  left: calc(100% + 8px);
  top: 50%;
  transform: translateY(-50%);
  background: var(--surface-0);
  border: 1px solid var(--border-color);
  color: var(--text-primary);
  padding: 3px 8px;
  border-radius: 4px;
  font-size: 11px;
  white-space: nowrap;
  opacity: 0;
  pointer-events: none;
  transition: opacity 0.1s;
  z-index: 200;
}
.side-btn:hover::after { opacity: 1; }
```

## PANEL — Componente Base Riusabile

```css
/* Ogni zona/pannello usa questa classe base */
.panel {
  background: var(--surface-1);
  border: 1px solid var(--border-color);
  border-radius: 8px;
  margin: 6px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 6px 10px;
  background: var(--surface-0);
  border-bottom: 1px solid var(--border-color);
  flex-shrink: 0;
  min-height: 34px;
}

.panel-title {
  font-size: 11px;
  font-weight: 700;
  text-transform: uppercase;
  letter-spacing: 0.07em;
  color: var(--text-muted);
}

/* Toolbar icone dentro panel-header */
.zone1-toolbar, .zone2-toolbar, .zone3-toolbar, .zone4-toolbar {
  display: flex;
  align-items: center;
  gap: 2px;
}

.icon-btn {
  width: 26px;
  height: 26px;
  background: none;
  border: none;
  border-radius: 4px;
  color: var(--text-muted);
  cursor: pointer;
  display: flex;
  align-items: center;
  justify-content: center;
  font-size: 13px;
  transition: all var(--transition);
}
.icon-btn:hover { background: var(--surface-hover); color: var(--text-primary); }
.icon-btn:disabled { opacity: 0.3; cursor: not-allowed; }
.icon-btn:disabled:hover { background: none; }

.icon-btn-sm {
  width: 20px; height: 20px;
  font-size: 11px;
  background: none; border: none;
  border-radius: 3px;
  cursor: pointer;
  color: var(--text-muted);
  transition: all var(--transition);
}
.icon-btn-sm:hover { color: var(--accent-primary); background: var(--accent-subtle); }

.separator-v {
  width: 1px; height: 16px;
  background: var(--border-color);
  margin: 0 4px;
}

/* Empty state */
.empty-state {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 100%;
  padding: 24px;
  text-align: center;
  color: var(--text-muted);
  font-size: 12px;
  line-height: 1.6;
}

/* Search bar in Zone1 */
.search-bar {
  display: flex;
  align-items: center;
  padding: 6px 8px;
  background: var(--surface-0);
  border-bottom: 1px solid var(--border-subtle);
  gap: 6px;
  flex-shrink: 0;
}
.search-bar input {
  flex: 1;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 4px;
  padding: 4px 8px;
  color: var(--text-primary);
  font-size: 12px;
  outline: none;
  transition: border-color var(--transition);
}
.search-bar input:focus { border-color: var(--accent-primary); }
.search-icon { color: var(--text-muted); font-size: 14px; }
.search-count {
  font-size: 10px;
  color: var(--text-muted);
  white-space: nowrap;
  font-family: monospace;
}

/* Toggle group (DEC/HEX) */
.toggle-group {
  display: flex;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 4px;
  padding: 1px;
}
.toggle-btn {
  padding: 3px 8px;
  font-size: 10px;
  font-weight: 700;
  background: none;
  border: none;
  border-radius: 3px;
  color: var(--text-muted);
  cursor: pointer;
  transition: all var(--transition);
}
.toggle-btn.active { background: var(--accent-primary); color: #fff; }

/* Tool button (comparison toolbar) */
.tool-btn {
  display: flex;
  align-items: center;
  gap: 4px;
  padding: 4px 10px;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 5px;
  color: var(--text-primary);
  font-size: 11px;
  font-weight: 600;
  cursor: pointer;
  transition: all var(--transition);
}
.tool-btn:hover { background: var(--surface-hover); border-color: var(--accent-primary); }

/* Badge componenti */
.badge {
  display: inline-block;
  padding: 1px 6px;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 3px;
  font-size: 10px;
  font-family: monospace;
  color: var(--accent-primary);
}
.dc-badge { color: var(--accent-secondary); border-color: var(--accent-secondary); }

.asil-badge {
  display: inline-block;
  padding: 1px 5px;
  border-radius: 3px;
  font-size: 9px;
  font-weight: 700;
  text-transform: uppercase;
}
.asil-badge[data-asil="qm"]     { background:#37474f; color:#90a4ae; }
.asil-badge[data-asil="asil_a"] { background:#e65100; color:#fff; }
.asil-badge[data-asil="asil_b"] { background:#c62828; color:#fff; }
.asil-badge[data-asil="asil_c"] { background:#ad1457; color:#fff; }
.asil-badge[data-asil="asil_d"] { background:#6a1b9a; color:#fff; }

/* Flash animation per diff link click */
@keyframes flashHighlight {
  0%   { background: rgba(30,144,255,0.4); }
  100% { background: transparent; }
}
.tree-row-flash { animation: flashHighlight 1.5s ease-out; }
```

## JS — TopBar Event Listeners

```js
function initTopBar() {
  // Pulsanti progetto
  document.getElementById('btn-open').addEventListener('click', () => {
    openProjectDialog();
  });
  document.getElementById('btn-save').addEventListener('click', () => {
    const data = App.Project.toJSON();
    sendToLabVIEW('event', 'projectSaved', { size: JSON.stringify(data).length });
    downloadJSON(data, 'project.dbeditor.json');
  });
  document.getElementById('btn-import-ecate').addEventListener('click', () => {
    openFileDialog('.json', (file, content) => {
      const json = JSON.parse(content);
      App.DB.import(file.name.replace('.json', ''), json);
      sendToLabVIEW('event', 'dbImported', { dbName: file.name });
    });
  });
  document.getElementById('btn-validate-ecate').addEventListener('click', () => {
    const activeDb = App.DB.loaded[App.DB.activeDb];
    if (!activeDb) { StatusBar.setMessage('Nessun DB attivo', 'error'); return; }
    const result = validateDbStructure(activeDb.raw);
    sendToLabVIEW('event', 'validationResult', result);
    StatusBar.setMessage(result.valid ? '✓ Struttura valida' : `✕ ${result.errors.length} errori`, result.valid ? 'ok' : 'error');
  });

  // Switch viste
  document.querySelectorAll('[data-switch]').forEach(btn => {
    btn.addEventListener('click', () => switchView(btn.dataset.switch));
  });

  // Combo Info
  document.getElementById('combo-info').addEventListener('change', (e) => {
    handleInfoAction(e.target.value);
    e.target.value = ''; // reset
  });
}

function handleInfoAction(action) {
  switch (action) {
    case 'log':     App.Logger.setEnabled(!App.Logger.enabled); break;
    case 'debug':   sendToLabVIEW('command', 'toggleDebug', {}); break;
    case 'about':   showModal({ title: 'About', body: 'JSON DB Editor v1.0' }); break;
    case 'shortcuts': showModal({ title: 'Scorciatoie', body: renderShortcutsTable() }); break;
  }
}
```

## JS — File Dialog Helper (no backend, no form)

```js
// Apre file picker SENZA usare <form> o <input> persistente nel DOM
function openFileDialog(accept, onLoad) {
  const input = document.createElement('input');
  input.type = 'file';
  input.accept = accept;
  input.style.display = 'none';

  input.addEventListener('change', () => {
    const file = input.files[0];
    if (!file) return;
    const reader = new FileReader();
    reader.onload = (e) => {
      try {
        onLoad(file, e.target.result);
      } catch (err) {
        StatusBar.setMessage(`Errore lettura file: ${err.message}`, 'error');
        sendToLabVIEW('error', 'fileReadError', { file: file.name, error: err.message });
      }
    };
    reader.readAsText(file, 'utf-8');
    document.body.removeChild(input);
  });

  document.body.appendChild(input);
  input.click();
}

function downloadJSON(data, filename) {
  const blob = new Blob([JSON.stringify(data, null, 2)], { type: 'application/json' });
  const url = URL.createObjectURL(blob);
  const a = document.createElement('a');
  a.href = url;
  a.download = filename;
  document.body.appendChild(a);
  a.click();
  document.body.removeChild(a);
  URL.revokeObjectURL(url);
}
```
