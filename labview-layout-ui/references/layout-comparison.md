# Layout — Vista DB Comparison (view-comparison)

## Modello Pannelli

La vista supporta **N pannelli JSON** caricati simultaneamente.  
**3 pannelli** sono visibili contemporaneamente a schermo; gli altri sono raggiungibili con scroll orizzontale.  
Non c'è limite al numero di DB aperti in parallelo.

```
┌─────────────────────────────────────────────────────────────────────┐
│  Toolbar: [⚡ Confronta] [✔ Valida] [⬇ Esporta] [Scroll sync] [+ DB]│
├──────────────┬──────────────┬──────────────┬ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─┤
│  DB A        │  DB B        │  DB C        │  DB D … (scroll →)    │
│  ▸ signals   │  ▸ signals   │  ▸ signals   │                       │
│    ▸ ADC1…   │    ▸ ADC1…   │    ▸ ADC1…   │                       │
│  ▸ cdd       │  ▸ cdd       │  ▸ cdd       │                       │
│  (scroll sync)│(scroll sync) │(scroll sync) │                       │
├──────────────┴──────────────┴──────────────┴ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─ ─┤
│  PANNELLO DIFF (collassabile, ~200px)                               │
│  [⚡ Differenti] [Solo A] [Solo B] [Solo C] … [✓ Identici]         │
└─────────────────────────────────────────────────────────────────────┘
```

---

## HTML Struttura

```html
<div id="view-comparison" class="main-view hidden">

  <!-- Toolbar -->
  <div class="comparison-toolbar" id="comparison-toolbar">
    <div class="toolbar-left">
      <button class="tool-btn" id="btn-comp-run">⚡ Confronta</button>
      <button class="tool-btn" id="btn-comp-validate">✔ Valida</button>
      <button class="tool-btn" id="btn-comp-export">⬇ Esporta</button>
      <span class="separator-v"></span>
      <label class="check-label">
        <input type="checkbox" id="chk-sync-scroll" checked> Scroll sync
      </label>
      <label class="check-label">
        <input type="checkbox" id="chk-highlight-diff" checked> Evidenzia diff
      </label>
    </div>
    <div class="toolbar-right">
      <button class="tool-btn tool-btn-accent" id="btn-add-db">＋ Aggiungi DB</button>
    </div>
  </div>

  <!-- Pannelli JSON — generati dinamicamente da JS (vedi addCompPanel) -->
  <div class="comparison-columns" id="comparison-columns">
    <!-- <div class="comp-panel" data-slot="slot-0"> … </div>
         <div class="v-resizer-comp"></div>
         <div class="comp-panel" data-slot="slot-1"> … </div>
         …                                                   -->
  </div>

  <div class="h-resizer" id="resizer-diff-panel"></div>

  <!-- Pannello Diff -->
  <div class="diff-panel" id="diff-panel">

    <div class="diff-summary-bar" id="diff-summary-bar">
      <button class="diff-tab active" data-filter="different">
        ⚡ Differenti <span class="badge-count" id="cnt-different">0</span>
      </button>
      <!-- Tab "Solo X" generati da buildDiffSummaryTabs() -->
      <button class="diff-tab" data-filter="identical">
        ✓ Identici <span class="badge-count" id="cnt-identical">0</span>
      </button>
      <div class="diff-tab-spacer"></div>
      <button class="icon-btn" id="btn-diff-collapse">▴</button>
      <button class="icon-btn" id="btn-diff-export">⬇</button>
    </div>

    <div class="diff-table-scroll" id="diff-table-scroll">
      <table class="diff-table" id="diff-table">
        <thead id="diff-thead">
          <!-- Colonne generate da buildDiffTableHeader() -->
          <!-- Signal Key | Campo | DB 0 | DB 1 | … | Link -->
        </thead>
        <tbody id="diff-tbody"></tbody>
      </table>
      <div class="diff-empty" id="diff-empty">
        <p>Aggiungi almeno due DB e premi "Confronta".</p>
      </div>
    </div>

  </div>

</div>
```

---

## CSS

```css
#view-comparison {
  display: flex;
  flex-direction: column;
  height: 100%;
  overflow: hidden;
}

.comparison-toolbar {
  display: flex;
  align-items: center;
  justify-content: space-between;
  height: 44px;
  padding: 0 12px;
  background: var(--surface-0);
  border-bottom: 1px solid var(--border-color);
  flex-shrink: 0;
  gap: 8px;
}
.toolbar-left, .toolbar-right { display: flex; align-items: center; gap: 8px; }

/* Contenitore pannelli — scroll orizzontale se > 3 pannelli */
.comparison-columns {
  display: flex;
  flex-direction: row;
  flex: 1 1 0;
  overflow-x: auto;
  overflow-y: hidden;
  min-height: 0;
  scroll-snap-type: x mandatory;
}

/* Ogni pannello: larghezza controllata da CSS custom property */
/* Default: 3 pannelli visibili → 33.33%                       */
/* JS chiama updatePanelWidth() quando i pannelli cambiano       */
.comp-panel {
  flex: 0 0 var(--comp-panel-width, 33.33%);
  min-width: 200px;
  display: flex;
  flex-direction: column;
  overflow: hidden;
  scroll-snap-align: start;
  border-right: 1px solid var(--border-color);
}

.comp-panel-header {
  display: flex;
  align-items: center;
  justify-content: space-between;
  padding: 6px 10px;
  background: var(--surface-1);
  border-bottom: 1px solid var(--border-color);
  flex-shrink: 0;
  gap: 6px;
}
.comp-db-label {
  font-size: 12px; font-weight: 700;
  color: var(--accent-primary);
  flex: 1; overflow: hidden; text-overflow: ellipsis; white-space: nowrap;
}
.comp-panel-close {
  background: none; border: none;
  color: var(--text-muted); cursor: pointer; font-size: 14px;
}
.comp-panel-close:hover { color: var(--color-error); }
.comp-stats { font-size: 10px; color: var(--text-muted); }

.comp-panel-body {
  flex: 1 1 0; overflow-y: auto; overflow-x: hidden; padding: 4px 0;
}

.v-resizer-comp {
  width: 4px; flex-shrink: 0;
  background: var(--border-color); cursor: col-resize;
  transition: background var(--transition);
}
.v-resizer-comp:hover,
.v-resizer-comp.dragging { background: var(--accent-primary); }

/* Pannello Diff */
.diff-panel {
  flex-shrink: 0; height: 200px; min-height: 36px; max-height: 50vh;
  display: flex; flex-direction: column;
  border-top: 2px solid var(--accent-primary);
  background: var(--surface-0); overflow: hidden;
}
.diff-summary-bar {
  display: flex; align-items: center; gap: 4px;
  padding: 4px 8px; background: var(--surface-1);
  border-bottom: 1px solid var(--border-color);
  flex-shrink: 0; overflow-x: auto;
}
.diff-tab {
  background: none; border: 1px solid transparent;
  color: var(--text-muted); padding: 3px 10px;
  border-radius: 4px; cursor: pointer; font-size: 11px;
  white-space: nowrap; transition: all var(--transition);
}
.diff-tab:hover { border-color: var(--border-color); color: var(--text-primary); }
.diff-tab.active {
  background: var(--accent-subtle); border-color: var(--accent-primary);
  color: var(--accent-primary); font-weight: 700;
}
.badge-count {
  background: var(--surface-2); border-radius: 8px;
  padding: 0 5px; font-size: 10px; margin-left: 3px;
}
.diff-tab-spacer { flex: 1; }

.diff-table-scroll { flex: 1 1 0; overflow: auto; }
.diff-table { width: 100%; border-collapse: collapse; font-size: 11px; }
.diff-table th {
  padding: 5px 8px; text-align: left; font-size: 10px;
  font-weight: 700; text-transform: uppercase; color: var(--text-muted);
  border-bottom: 1px solid var(--border-color);
  position: sticky; top: 0; background: var(--surface-1); z-index: 1;
}
.diff-row td { padding: 4px 8px; border-bottom: 1px solid var(--border-subtle); }
.diff-row:hover { background: var(--surface-hover); }
.diff-row.diff-row-changed { background: rgba(244,67,54,0.05); }
.diff-changed { color: var(--color-error); font-weight: 700; }
.diff-val { font-family: 'Consolas', monospace; font-size: 11px; }
.diff-signal-key {
  max-width: 200px; overflow: hidden; text-overflow: ellipsis;
  white-space: nowrap; color: var(--text-muted);
  font-family: monospace; font-size: 10px;
}
.diff-links { display: flex; gap: 4px; flex-wrap: wrap; }
.diff-link {
  padding: 2px 6px; background: var(--accent-subtle);
  color: var(--accent-primary); border-radius: 3px;
  text-decoration: none; font-size: 10px; font-weight: 700;
  transition: background var(--transition);
}
.diff-link:hover { background: var(--accent-primary); color: #fff; }
```

---

## JS — Gestione Pannelli Dinamici

```js
const CompState = {
  panels: [],   // [{ slot, label, data, el, bodyEl, treeEl }]
  nextSlot: 0,
};

// Aggiunge un pannello per un DB caricato
function addCompPanel(label, data) {
  const slot   = `slot-${CompState.nextSlot++}`;
  const columns = document.getElementById('comparison-columns');

  if (CompState.panels.length > 0) {
    const resizer = document.createElement('div');
    resizer.className = 'v-resizer-comp';
    columns.appendChild(resizer);
    initColumnResizer(resizer);
  }

  const panel = document.createElement('div');
  panel.className = 'comp-panel';
  panel.dataset.slot = slot;
  panel.innerHTML = `
    <div class="comp-panel-header">
      <span class="comp-db-label" title="${label}">${label}</span>
      <span class="comp-stats" id="stats-${slot}">—</span>
      <button class="comp-panel-close" title="Rimuovi">✕</button>
    </div>
    <div class="comp-panel-body" id="body-${slot}">
      <div class="json-tree" id="tree-${slot}"></div>
    </div>
  `;
  columns.appendChild(panel);

  panel.querySelector('.comp-panel-close').addEventListener('click', () => removeCompPanel(slot));

  const treeEl = panel.querySelector(`#tree-${slot}`);
  const bodyEl = panel.querySelector(`#body-${slot}`);

  CompState.panels.push({ slot, label, data, el: panel, bodyEl, treeEl });

  renderJsonTree(data, treeEl, slot);
  updatePanelWidth();
  initScrollSync();
  buildDiffSummaryTabs();
  buildDiffTableHeader();

  sendToLabVIEW('event', 'panelAdded', { slot, label });
}

// Rimuove un pannello
function removeCompPanel(slot) {
  const idx = CompState.panels.findIndex(p => p.slot === slot);
  if (idx === -1) return;

  const panel = CompState.panels[idx].el;
  const prev  = panel.previousElementSibling;
  const next  = panel.nextElementSibling;
  if (prev?.classList.contains('v-resizer-comp'))  prev.remove();
  else if (next?.classList.contains('v-resizer-comp')) next.remove();

  panel.remove();
  CompState.panels.splice(idx, 1);

  updatePanelWidth();
  initScrollSync();
  buildDiffSummaryTabs();
  buildDiffTableHeader();

  sendToLabVIEW('event', 'panelRemoved', { slot });
}

// Mantiene sempre 3 pannelli visibili a schermo; gli altri escono con scroll
function updatePanelWidth() {
  const n   = CompState.panels.length;
  const vis = Math.min(n, 3);
  const pct = vis > 0 ? (100 / vis).toFixed(2) + '%' : '33.33%';
  document.documentElement.style.setProperty('--comp-panel-width', pct);
}
```

---

## JS — Scroll Sync (N pannelli)

```js
function initScrollSync() {
  const panels = CompState.panels
    .map(p => document.getElementById(`body-${p.slot}`))
    .filter(Boolean);

  let syncing = false;

  panels.forEach(panel => {
    panel.addEventListener('scroll', () => {
      if (syncing) return;
      if (!document.getElementById('chk-sync-scroll')?.checked) return;
      syncing = true;
      const top = panel.scrollTop;
      panels.forEach(other => { if (other !== panel) other.scrollTop = top; });
      requestAnimationFrame(() => { syncing = false; });
    });
  });
}
```

---

## JS — Albero JSON (renderJsonTree)

```js
function renderJsonTree(data, containerEl, slotId, diffKeys = new Set()) {
  containerEl.innerHTML = '';

  function buildNode(obj, path = '', level = 0) {
    const wrapper = document.createElement('div');
    wrapper.className = 'tree-node';
    wrapper.style.paddingLeft = (level * 14) + 'px';
    if (Array.isArray(obj)) {
      obj.forEach((item, i) => wrapper.appendChild(buildRow(`${path}[${i}]`, `[${i}]`, item, level)));
    } else if (typeof obj === 'object' && obj !== null) {
      Object.entries(obj).forEach(([k, v]) =>
        wrapper.appendChild(buildRow(path ? `${path}.${k}` : k, k, v, level)));
    }
    return wrapper;
  }

  function buildRow(fullPath, label, value, level) {
    const row = document.createElement('div');
    row.className = 'tree-row';
    row.dataset.path = fullPath;
    if ([...diffKeys].some(dk => fullPath.includes(dk))) row.classList.add('tree-row-diff');
    const isComplex = typeof value === 'object' && value !== null;
    row.innerHTML = `
      <span class="tree-toggle">${isComplex ? '▸' : ''}</span>
      <span class="tree-key">${label}</span>
      <span class="tree-colon">:</span>
      <span class="tree-value ${isComplex ? 'tree-complex' : 'tree-primitive'} ${typeof value}">
        ${isComplex
          ? (Array.isArray(value) ? `[${value.length}]` : `{${Object.keys(value).length}}`)
          : JSON.stringify(value)}
      </span>
    `;
    if (isComplex) {
      const children = buildNode(value, fullPath, level + 1);
      children.classList.add('hidden');
      row.querySelector('.tree-toggle').addEventListener('click', () => {
        const exp = !children.classList.contains('hidden');
        children.classList.toggle('hidden', exp);
        row.querySelector('.tree-toggle').textContent = exp ? '▸' : '▾';
        row.classList.toggle('expanded', !exp);
      });
      const c = document.createElement('div');
      c.appendChild(row);
      c.appendChild(children);
      return c;
    }
    return row;
  }

  containerEl.appendChild(buildNode(data));
}
```

---

## JS — Diff Dinamica (N DB)

```js
// Costruisce i tab "Solo X" in base ai pannelli aperti
function buildDiffSummaryTabs() {
  const bar = document.getElementById('diff-summary-bar');
  bar.querySelectorAll('[data-dynamic]').forEach(el => el.remove());

  const anchor = bar.querySelector('[data-filter="different"]');
  CompState.panels.forEach(p => {
    const tab = document.createElement('button');
    tab.className = 'diff-tab';
    tab.dataset.filter  = `only-${p.slot}`;
    tab.dataset.dynamic = '1';
    tab.innerHTML = `Solo ${p.label} <span class="badge-count" id="cnt-only-${p.slot}">0</span>`;
    anchor.insertAdjacentElement('afterend', tab);
  });

  initDiffTabs();
}

// Costruisce le colonne <th> della tabella diff
function buildDiffTableHeader() {
  const thead = document.getElementById('diff-thead');
  thead.innerHTML = '';
  const tr = document.createElement('tr');
  tr.innerHTML = '<th>Signal Key</th><th>Campo</th>';
  CompState.panels.forEach(p => { tr.innerHTML += `<th>${p.label}</th>`; });
  tr.innerHTML += '<th>Link</th>';
  thead.appendChild(tr);
}

// Genera una riga diff — valuesBySlot: { 'slot-0': val, 'slot-1': val, … }
function buildDiffRow(signalKey, field, valuesBySlot) {
  const tr = document.createElement('tr');
  tr.className = 'diff-row';
  tr.dataset.key   = signalKey;
  tr.dataset.field = field;

  const vals = Object.values(valuesBySlot);
  const isDiff = new Set(vals).size > 1;
  tr.dataset.filter = isDiff ? 'different' : 'identical';
  if (isDiff) tr.classList.add('diff-row-changed');

  tr.innerHTML = `
    <td class="diff-signal-key" title="${signalKey}">${signalKey}</td>
    <td class="diff-field-name">${field}</td>
  `;

  CompState.panels.forEach(p => {
    const val     = valuesBySlot[p.slot] ?? '—';
    const changed = isDiff && val !== '—';
    tr.innerHTML += `<td class="diff-val${changed ? ' diff-changed' : ''}">${val}</td>`;
  });

  const linksCell = document.createElement('td');
  linksCell.className = 'diff-links';
  CompState.panels.forEach(p => {
    if (valuesBySlot[p.slot] !== undefined) {
      const a = document.createElement('a');
      a.className = 'diff-link';
      a.dataset.slot  = p.slot;
      a.dataset.key   = signalKey;
      a.dataset.field = field;
      a.href = '#';
      a.textContent = p.label;
      linksCell.appendChild(a);
    }
  });
  tr.appendChild(linksCell);
  return tr;
}
```

---

## JS — Link Diff → Scroll a Posizione

```js
function initDiffLinks() {
  document.getElementById('diff-tbody').addEventListener('click', e => {
    const link = e.target.closest('.diff-link');
    if (!link) return;
    e.preventDefault();

    const slot      = link.dataset.slot;
    const signalKey = link.closest('tr').dataset.key;
    const field     = link.closest('tr').dataset.field;
    const treeEl    = document.getElementById(`tree-${slot}`);
    const targetRow = treeEl?.querySelector(`[data-path*="${field}"]`);

    if (targetRow) {
      let parent = targetRow.parentElement;
      while (parent && parent !== treeEl) {
        const sibling = parent.previousElementSibling;
        if (sibling?.classList.contains('tree-row')) {
          const toggle = sibling.querySelector('.tree-toggle');
          if (toggle?.textContent === '▸') toggle.click();
        }
        parent = parent.parentElement;
      }
      targetRow.scrollIntoView({ behavior: 'smooth', block: 'center' });
      targetRow.classList.add('tree-row-flash');
      setTimeout(() => targetRow.classList.remove('tree-row-flash'), 1500);
      sendToLabVIEW('event', 'diffLinkClicked', { slot, key: signalKey, field });
    }
  });
}
```

---

## JS — Tab Diff e Collapse

```js
function initDiffTabs() {
  document.querySelectorAll('.diff-tab').forEach(tab => {
    tab.addEventListener('click', () => {
      document.querySelectorAll('.diff-tab').forEach(t => t.classList.remove('active'));
      tab.classList.add('active');
      filterDiffRows(tab.dataset.filter);
    });
  });
}

function filterDiffRows(filter) {
  document.querySelectorAll('#diff-tbody .diff-row').forEach(row => {
    row.classList.toggle('hidden', filter !== 'all' && row.dataset.filter !== filter);
  });
}

function initDiffPanelCollapse() {
  const btn    = document.getElementById('btn-diff-collapse');
  const panel  = document.getElementById('diff-panel');
  const scroll = document.getElementById('diff-table-scroll');
  let collapsed = false;

  btn.addEventListener('click', () => {
    collapsed = !collapsed;
    scroll.style.display = collapsed ? 'none' : '';
    panel.style.height   = collapsed ? '36px' : '200px';
    btn.textContent      = collapsed ? '▾' : '▴';
  });
}
```

---

## CSS — Albero JSON

```css
.tree-row {
  display: flex; align-items: center; gap: 4px;
  padding: 2px 4px; border-radius: 3px; cursor: default;
  font-size: 12px; font-family: 'Consolas', monospace;
  transition: background var(--transition); min-height: 22px;
}
.tree-row:hover          { background: var(--surface-hover); }
.tree-row-diff           { background: rgba(244,67,54,0.12) !important; }
.tree-row-diff .tree-value { color: var(--color-error); }
.tree-row-flash          { background: rgba(30,144,255,0.25) !important; }
.tree-toggle  { width: 14px; color: var(--text-muted); cursor: pointer; font-size: 10px; }
.tree-key     { color: var(--accent-primary); font-weight: 600; }
.tree-colon   { color: var(--text-muted); }
.tree-value.string   { color: #ce9178; }
.tree-value.number   { color: #b5cea8; }
.tree-value.boolean  { color: #569cd6; }
.tree-value.tree-complex { color: var(--text-muted); font-style: italic; }
```
