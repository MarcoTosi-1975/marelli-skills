# Layout — Vista Signal Editor (view-editor)

## Schema Visivo

```
┌──────────────────────────────────┬──────────────────────────────┐
│  COLONNA SINISTRA (flex:1)       │  COLONNA DESTRA (400px)      │
│                                  │                              │
│ ┌── ZONE1 (altezza variabile) ─┐ │ ┌── ZONE3 (flex:1) ────────┐ │
│ │ [Menu2 icons]                │ │ │                          │ │
│ │ Search: [_____________]      │ │ │  Signal Operations       │ │
│ │                              │ │ │  Editor                  │ │
│ │ Lista oggetti dal JSON       │ │ │  (caricato da Zone2)     │ │
│ │ selezionato (filtrata)       │ │ │                          │ │
│ │ • draggable items            │ │ └──────────────────────────┘ │
│ └──────────────────────────────┘ │                              │
│ ────────── resizer ──────────── │ ┌── ZONE4 (220px fissi) ────┐ │
│ ┌── ZONE2 (flex:1) ────────────┐ │ │ CAN Frame Preview        │ │
│ │ Tabella segnali              │ │ │ [DEC] [HEX]              │ │
│ │ (drag-drop da Zone1)         │ │ │ Byte: 00 1A FF ...       │ │
│ │ ┌──┬──────────┬─────────┬──┐ │ │ │ Bit:  ▓▓░░▓▓▓░ ...      │ │
│ │ │# │ Signal   │ DevClass│  │ │ │ └──────────────────────────┘ │
│ │ ├──┼──────────┼─────────┼──┤ │ │                              │
│ │ │01│ ADC1_... │IoHwAb_Iav│✏│ │ │                              │
│ │ └──┴──────────┴─────────┴──┘ │ │                              │
│ └──────────────────────────────┘ │                              │
└──────────────────────────────────┴──────────────────────────────┘
```

## HTML Struttura Completa

```html
<div id="view-editor" class="main-view">

  <!-- Colonna Sinistra -->
  <div class="editor-left">

    <!-- ZONE 1: Browser oggetti JSON -->
    <div class="panel zone1" id="zone1">
      <div class="panel-header">
        <span class="panel-title">Oggetti JSON</span>
        <div class="zone1-toolbar">
          <!-- Icone cambiano in base a Menu2 selection -->
          <button class="icon-btn" data-action="expand-all" title="Espandi tutto">⊞</button>
          <button class="icon-btn" data-action="collapse-all" title="Collassa tutto">⊟</button>
          <button class="icon-btn" data-action="refresh" title="Ricarica">↻</button>
        </div>
      </div>
      <div class="search-bar">
        <input type="text" id="zone1-search"
               placeholder="Cerca parametri..."
               autocomplete="off" spellcheck="false">
        <span class="search-icon">⌕</span>
        <span class="search-count" id="zone1-count">0 / 0</span>
      </div>
      <div class="zone1-list" id="zone1-list">
        <!-- Generato da JS in base alla selezione Menu2 -->
        <!-- Ogni item è draggable verso Zone2 -->
        <!--
        <div class="zone1-item" draggable="true"
             data-key="IoHwAb_Iav|10|ADC1_AN13_VOLTAGEFBKHSD_ADM"
             data-type="signal">
          <span class="item-icon">⚡</span>
          <span class="item-name">ADC1_AN13_VOLTAGEFBKHSD_ADM</span>
          <span class="item-badge">IoHwAb_Iav</span>
        </div>
        -->
      </div>
    </div>

    <!-- Resizer verticale tra Zone1 e Zone2 -->
    <div class="h-resizer" id="resizer-z1z2" title="Trascina per ridimensionare"></div>

    <!-- ZONE 2: Lista segnali da generare -->
    <div class="panel zone2" id="zone2">
      <div class="panel-header">
        <span class="panel-title">Lista Segnali</span>
        <div class="zone2-toolbar">
          <button class="icon-btn" data-action="clear-list" title="Svuota lista">🗑</button>
          <button class="icon-btn" data-action="move-up" title="Su" id="btn-z2-up">↑</button>
          <button class="icon-btn" data-action="move-down" title="Giù" id="btn-z2-down">↓</button>
          <button class="icon-btn" data-action="remove-signal" title="Rimuovi" id="btn-z2-remove">✕</button>
          <span class="separator-v"></span>
          <button class="icon-btn" data-action="export-list" title="Esporta lista">⬇</button>
        </div>
      </div>

      <!-- Drop target zone -->
      <div class="drop-hint" id="zone2-drop-hint">
        ↓ Trascina segnali da Zone1
      </div>

      <div class="zone2-table-wrap" id="zone2-table-wrap">
        <table class="signal-table" id="zone2-table">
          <thead>
            <tr>
              <th class="col-idx">#</th>
              <th class="col-name">Signal</th>
              <th class="col-class">DeviceClass</th>
              <th class="col-idx-dc">Idx</th>
              <th class="col-asil">ASIL</th>
              <th class="col-actions"></th>
            </tr>
          </thead>
          <tbody id="zone2-tbody">
            <!-- Righe generate da JS -->
            <!--
            <tr class="signal-row" draggable="true"
                data-key="IoHwAb_Iav|10|ADC1_AN13_..."
                data-index="0">
              <td class="col-idx">01</td>
              <td class="col-name" title="ADC1_AN13_VOLTAGEFBKHSD_ADM">
                ADC1_AN13_VOLTAGEF…
              </td>
              <td><span class="badge dc-badge">IoHwAb_Iav</span></td>
              <td>10</td>
              <td><span class="asil-badge" data-asil="qm">qm</span></td>
              <td>
                <button class="icon-btn-sm edit-btn" data-key="...">✏</button>
              </td>
            </tr>
            -->
          </tbody>
        </table>
      </div>
    </div>

  </div><!-- /editor-left -->

  <!-- Splitter verticale tra colonne -->
  <div class="v-resizer" id="resizer-cols"></div>

  <!-- Colonna Destra -->
  <div class="editor-right">

    <!-- ZONE 3: Signal Operations Editor -->
    <div class="panel zone3" id="zone3">
      <div class="panel-header">
        <span class="panel-title" id="zone3-title">Operations — nessun segnale</span>
        <div class="zone3-toolbar">
          <button class="icon-btn" id="btn-z3-reset" title="Reset" disabled>↺</button>
          <button class="icon-btn" id="btn-z3-apply" title="Applica" disabled>✔</button>
        </div>
      </div>
      <div class="zone3-body" id="zone3-body">
        <div class="empty-state">
          <p>Seleziona un segnale in Zone2<br>per visualizzare le operazioni disponibili.</p>
        </div>
        <!-- Generato da JS quando segnale selezionato in Zone2 -->
        <!--
        <div class="signal-info-card">
          <div class="info-row"><label>Name</label><span>ADC1_AN13_...</span></div>
          <div class="info-row"><label>DeviceClass</label><span class="badge">IoHwAb_Iav</span></div>
          <div class="info-row"><label>ASIL</label><span class="asil-badge">qm</span></div>
          <div class="info-row"><label>CPU Core</label><span>0</span></div>
          <div class="info-row"><label>Pin</label><span>C1_A14</span></div>
        </div>

        <div class="operations-section">
          <h4>Operazioni CDD</h4>
          <div class="operation-card" data-direction="output">
            <div class="op-header">
              <span class="op-name">SetOutputValue</span>
              <span class="op-dir output">OUTPUT</span>
            </div>
            <div class="op-param">
              <label>targetValue (mV)</label>
              // Se enum:
              <select class="op-input">
                <option>OFF</option><option>STANDBY</option>
              </select>
              // Se numerico:
              <input type="number" class="op-input" min="0" max="65535" step="1">
            </div>
          </div>
        </div>
        -->
      </div>
    </div>

    <!-- ZONE 4: CAN Frame Preview -->
    <div class="panel zone4" id="zone4">
      <div class="panel-header">
        <span class="panel-title">CAN Frame Preview</span>
        <div class="zone4-toolbar">
          <div class="toggle-group">
            <button class="toggle-btn active" data-format="dec" id="btn-dec">DEC</button>
            <button class="toggle-btn" data-format="hex" id="btn-hex">HEX</button>
          </div>
          <button class="icon-btn" id="btn-copy-frame" title="Copia frame">⎘</button>
        </div>
      </div>
      <div class="zone4-body" id="zone4-body">
        <div class="can-frame-display">
          <!-- Header frame -->
          <div class="frame-row frame-header-row">
            <span class="frame-label">ID</span>
            <span class="frame-label">DLC</span>
            <span class="frame-label">D0</span>
            <span class="frame-label">D1</span>
            <span class="frame-label">D2</span>
            <span class="frame-label">D3</span>
            <span class="frame-label">D4</span>
            <span class="frame-label">D5</span>
            <span class="frame-label">D6</span>
            <span class="frame-label">D7</span>
          </div>
          <!-- Valori (generati da JS) -->
          <div class="frame-row frame-values-row" id="can-frame-values">
            <span class="frame-cell id-cell">—</span>
            <span class="frame-cell dlc-cell">—</span>
            <!-- D0..D7 -->
          </div>
          <!-- Visualizzazione bit -->
          <div class="frame-bits" id="can-frame-bits">
            <!-- 8 byte × 8 bit = 64 celle -->
          </div>
          <!-- Byte array testuale -->
          <div class="byte-array-text" id="byte-array-text">
            <code>— — — — — — — —</code>
          </div>
        </div>
        <div class="empty-state zone4-empty">
          <p>Preview disponibile dopo editing in Zone3</p>
        </div>
      </div>
    </div>

  </div><!-- /editor-right -->

</div><!-- /view-editor -->
```

## CSS Layout Vista Editor

```css
/* Layout a 2 colonne con resizer */
#view-editor {
  display: flex;
  flex-direction: row;
  height: 100%;
  overflow: hidden;
  gap: 0;
}

.editor-left {
  display: flex;
  flex-direction: column;
  flex: 1 1 0;
  min-width: 280px;
  overflow: hidden;
}

.editor-right {
  display: flex;
  flex-direction: column;
  width: 400px;
  min-width: 260px;
  max-width: 600px;
  overflow: hidden;
}

/* Zone1 e Zone2 in colonna sinistra */
.zone1 {
  flex: 0 0 auto;
  height: 40%;         /* default, cambia con resizer */
  min-height: 120px;
  display: flex;
  flex-direction: column;
}

.zone2 {
  flex: 1 1 0;
  min-height: 120px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

/* Zone3 e Zone4 in colonna destra */
.zone3 {
  flex: 1 1 0;
  min-height: 150px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
}

.zone4 {
  height: 220px;
  flex-shrink: 0;
  display: flex;
  flex-direction: column;
}

/* Resizer orizzontale (tra Zone1 e Zone2) */
.h-resizer {
  height: 6px;
  background: var(--border-color);
  cursor: row-resize;
  flex-shrink: 0;
  transition: background var(--transition);
}
.h-resizer:hover, .h-resizer.dragging {
  background: var(--accent-primary);
}

/* Resizer verticale (tra colonna sx e dx) */
.v-resizer {
  width: 6px;
  background: var(--border-color);
  cursor: col-resize;
  flex-shrink: 0;
  transition: background var(--transition);
}
.v-resizer:hover, .v-resizer.dragging {
  background: var(--accent-primary);
}

/* Tabella Zone2 */
.signal-table {
  width: 100%;
  border-collapse: collapse;
  font-size: 12px;
}
.signal-table thead th {
  background: var(--surface-2);
  color: var(--text-muted);
  font-weight: 600;
  text-transform: uppercase;
  font-size: 10px;
  letter-spacing: 0.05em;
  padding: 6px 8px;
  text-align: left;
  border-bottom: 1px solid var(--border-color);
  position: sticky;
  top: 0;
  z-index: 1;
}
.signal-row {
  cursor: pointer;
  border-bottom: 1px solid var(--border-subtle);
  transition: background var(--transition);
}
.signal-row:hover   { background: var(--surface-hover); }
.signal-row.selected { background: var(--accent-subtle); }
.signal-row.drag-over { border-top: 2px solid var(--accent-primary); }
.signal-row.dragging  { opacity: 0.4; }
.signal-row td { padding: 5px 8px; }

/* Zone4 CAN Frame */
.can-frame-display {
  padding: 8px;
  display: flex;
  flex-direction: column;
  gap: 6px;
}
.frame-row {
  display: flex;
  gap: 4px;
}
.frame-label {
  width: 36px;
  font-size: 10px;
  color: var(--text-muted);
  text-align: center;
  font-weight: 700;
  text-transform: uppercase;
}
.frame-cell {
  width: 36px;
  height: 28px;
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: 4px;
  display: flex;
  align-items: center;
  justify-content: center;
  font-family: 'Consolas', monospace;
  font-size: 11px;
  color: var(--accent-primary);
}
.frame-cell.highlighted {
  background: rgba(30, 144, 255, 0.2);
  border-color: var(--accent-primary);
}
.frame-bits {
  display: grid;
  grid-template-columns: repeat(8, 1fr);
  gap: 2px;
}
.bit-cell {
  height: 10px;
  border-radius: 2px;
  background: var(--border-color);
}
.bit-cell.bit-1 { background: var(--accent-primary); }
.byte-array-text {
  padding: 6px 8px;
  background: var(--surface-2);
  border-radius: 4px;
  font-family: 'Consolas', monospace;
  font-size: 12px;
  color: var(--accent-secondary);
  letter-spacing: 0.1em;
}

/* Drop hint */
.drop-hint {
  display: flex;
  align-items: center;
  justify-content: center;
  height: 40px;
  border: 2px dashed var(--border-color);
  border-radius: 6px;
  margin: 8px;
  color: var(--text-muted);
  font-size: 12px;
  transition: all var(--transition);
}
.drop-hint.drag-active {
  border-color: var(--accent-primary);
  background: var(--accent-subtle);
  color: var(--accent-primary);
}
```

## JS — Resizer Pannelli

```js
function initResizer(resizerEl, prevEl, nextEl, direction) {
  // direction: 'horizontal' | 'vertical'
  let startPos = 0, startSize = 0;

  resizerEl.addEventListener('mousedown', (e) => {
    e.preventDefault();
    startPos = direction === 'horizontal' ? e.clientY : e.clientX;
    startSize = direction === 'horizontal'
      ? prevEl.getBoundingClientRect().height
      : prevEl.getBoundingClientRect().width;
    resizerEl.classList.add('dragging');

    const onMove = (e) => {
      const delta = direction === 'horizontal'
        ? e.clientY - startPos
        : e.clientX - startPos;
      const newSize = Math.max(80, startSize + delta);
      if (direction === 'horizontal') prevEl.style.height = newSize + 'px';
      else prevEl.style.width = newSize + 'px';
    };

    const onUp = () => {
      resizerEl.classList.remove('dragging');
      document.removeEventListener('mousemove', onMove);
      document.removeEventListener('mouseup', onUp);
    };

    document.addEventListener('mousemove', onMove);
    document.addEventListener('mouseup', onUp);
  });
}

// Inizializzazione:
// initResizer(document.getElementById('resizer-z1z2'), zone1, zone2, 'horizontal');
// initResizer(document.getElementById('resizer-cols'), editorLeft, editorRight, 'vertical');
```

## JS — Drag & Drop Zone1 → Zone2

```js
function initZone1Zone2DragDrop() {
  const zone1List = document.getElementById('zone1-list');
  const zone2Tbody = document.getElementById('zone2-tbody');
  const dropHint = document.getElementById('zone2-drop-hint');
  let dragData = null;

  // Drag START da Zone1
  zone1List.addEventListener('dragstart', (e) => {
    const item = e.target.closest('.zone1-item');
    if (!item) return;
    dragData = {
      key: item.dataset.key,
      type: item.dataset.type,
      label: item.querySelector('.item-name')?.textContent
    };
    e.dataTransfer.effectAllowed = 'copy';
    item.classList.add('dragging');
  });

  zone1List.addEventListener('dragend', (e) => {
    e.target.closest('.zone1-item')?.classList.remove('dragging');
    dragData = null;
  });

  // Drop in Zone2
  const zone2Wrap = document.getElementById('zone2-table-wrap');
  [zone2Wrap, dropHint].forEach(el => {
    el.addEventListener('dragover', (e) => {
      e.preventDefault();
      e.dataTransfer.dropEffect = 'copy';
      dropHint.classList.add('drag-active');
    });
    el.addEventListener('dragleave', () => dropHint.classList.remove('drag-active'));
    el.addEventListener('drop', (e) => {
      e.preventDefault();
      dropHint.classList.remove('drag-active');
      if (!dragData) return;

      const signal = App.DB.resolve.signal(
        App.DB.activeDb,
        ...dragData.key.split('|') // [deviceClass, indexInDeviceClass, name]
      );
      if (!signal) return;

      App.SignalEditor.add(signal);
      renderZone2Table();

      sendToLabVIEW('event', 'signalAddedToList', {
        key: dragData.key,
        signal
      });
    });
  });
}

// Selezione riga Zone2 → carica Zone3
document.getElementById('zone2-tbody').addEventListener('click', (e) => {
  const row = e.target.closest('.signal-row');
  if (!row) return;

  document.querySelectorAll('.signal-row').forEach(r => r.classList.remove('selected'));
  row.classList.add('selected');

  const key = row.dataset.key;
  const signal = App.SignalEditor.userList.find(s => signalKey(s) === key);
  if (signal) loadZone3(signal);
});
```

## JS — Formato Toggle DEC/HEX in Zone4

```js
function initZone4FormatToggle() {
  document.querySelectorAll('[data-format]').forEach(btn => {
    btn.addEventListener('click', () => {
      document.querySelectorAll('[data-format]').forEach(b => b.classList.remove('active'));
      btn.classList.add('active');
      App.state.canFrameFormat = btn.dataset.format; // 'dec' | 'hex'
      refreshZone4Display();
    });
  });
}

function refreshZone4Display() {
  const fmt = App.state.canFrameFormat ?? 'dec';
  const bytes = App.state.canFrameBytes ?? [];  // Uint8Array o array di numeri

  document.querySelectorAll('.frame-cell:not(.id-cell):not(.dlc-cell)').forEach((cell, i) => {
    if (bytes[i] !== undefined) {
      cell.textContent = fmt === 'hex'
        ? bytes[i].toString(16).toUpperCase().padStart(2, '0')
        : bytes[i].toString(10).padStart(3, '0');
    }
  });

  // Byte array testuale
  const text = bytes.map(b => fmt === 'hex'
    ? b.toString(16).toUpperCase().padStart(2, '0')
    : b.toString(10)
  ).join(' ');
  document.getElementById('byte-array-text').querySelector('code').textContent =
    text || '— — — — — — — —';

  // Bit visualization
  const bitContainer = document.getElementById('can-frame-bits');
  bitContainer.innerHTML = '';
  bytes.forEach(byte => {
    for (let i = 7; i >= 0; i--) {
      const bit = (byte >> i) & 1;
      const cell = document.createElement('div');
      cell.className = `bit-cell ${bit ? 'bit-1' : ''}`;
      bitContainer.appendChild(cell);
    }
  });
}
```

## JS — Search/Filtro Zone1

```js
function initZone1Search() {
  const input = document.getElementById('zone1-search');
  const countEl = document.getElementById('zone1-count');

  input.addEventListener('input', () => {
    const query = input.value.toLowerCase().trim();
    const items = document.querySelectorAll('#zone1-list .zone1-item');
    let visible = 0;

    items.forEach(item => {
      const name = item.querySelector('.item-name')?.textContent.toLowerCase() ?? '';
      const badge = item.querySelector('.item-badge')?.textContent.toLowerCase() ?? '';
      const match = !query || name.includes(query) || badge.includes(query);
      item.classList.toggle('hidden', !match);
      if (match) visible++;
    });

    countEl.textContent = `${visible} / ${items.length}`;
  });
}
```
