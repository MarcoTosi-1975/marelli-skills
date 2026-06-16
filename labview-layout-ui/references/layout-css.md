# CSS — Variabili, Temi e Reset Globale

## Variabili CSS Completo

```css
/* ============================================================
   DESIGN TOKENS — usare SEMPRE queste variabili, mai colori raw
   ============================================================ */
:root {
  /* --- Superfici (dalla più scura alla più chiara) --- */
  --bg-app:          #0a0f1a;   /* sfondo body */
  --surface-topbar:  #0a1628;   /* topbar e sidebar */
  --surface-0:       #0d1b2a;   /* pannello base */
  --surface-1:       #122236;   /* card/panel primario */
  --surface-2:       #1a2f45;   /* elementi interni */
  --surface-hover:   #1f3a58;   /* hover state */
  --surface-active:  #243f5e;   /* active/pressed */

  /* --- Bordi --- */
  --border-color:    #2a4a6b;   /* bordi principali */
  --border-subtle:   #1e3a56;   /* bordi leggeri */

  /* --- Accent --- */
  --accent-primary:  #1e90ff;   /* blu principale */
  --accent-secondary:#00c9a7;   /* verde/teal */
  --accent-subtle:   rgba(30, 144, 255, 0.1);

  /* --- Testo --- */
  --text-primary:    #e8f0fe;
  --text-secondary:  #b0c4de;
  --text-muted:      #6a89a0;

  /* --- Stato --- */
  --color-ok:        #4caf50;
  --color-warning:   #ff9800;
  --color-error:     #f44336;
  --color-diff:      #f44336;   /* colore highlight differenze */
  --color-diff-bg:   rgba(244, 67, 54, 0.12);

  /* --- Dimensioni fisse (NON modificare) --- */
  --topbar-height:   56px;
  --statusbar-height:28px;
  --sidebar-width:   48px;
  --zone4-height:    220px;
  --diff-panel-height: 200px;

  /* --- Misc --- */
  --border-radius:   8px;
  --border-radius-sm:4px;
  --transition:      150ms ease;
  --shadow-panel:    0 2px 12px rgba(0, 0, 0, 0.3);
  --font-mono:       'Consolas', 'Courier New', monospace;
  --font-ui:         'Segoe UI', system-ui, -apple-system, sans-serif;
}
```

## Reset e Base Globale

```css
/* ============================================================
   RESET
   ============================================================ */
*, *::before, *::after {
  box-sizing: border-box;
  margin: 0;
  padding: 0;
}

html, body {
  height: 100%;
  overflow: hidden;   /* fondamentale per layout WebView2 */
}

body {
  font-family: var(--font-ui);
  font-size: 13px;
  color: var(--text-primary);
  background: var(--bg-app);

  /* Layout principale */
  display: grid;
  grid-template-rows: var(--topbar-height) 1fr var(--statusbar-height);
  grid-template-columns: var(--sidebar-width) 1fr;
  grid-template-areas:
    "topbar  topbar"
    "sidebar content"
    "status  status";
}

/* Aree grid */
#topbar    { grid-area: topbar; overflow: hidden; }
#sidebar   { grid-area: sidebar; overflow: hidden; }
#content   { grid-area: content; overflow: hidden; min-height: 0; }
#statusbar { grid-area: status; overflow: hidden; }

/* Scrollbar globale personalizzata */
::-webkit-scrollbar { width: 6px; height: 6px; }
::-webkit-scrollbar-track { background: var(--surface-0); }
::-webkit-scrollbar-thumb {
  background: var(--border-color);
  border-radius: 3px;
}
::-webkit-scrollbar-thumb:hover { background: var(--accent-primary); }

/* Utility */
.hidden { display: none !important; }
.flex   { display: flex; }
.flex-col { display: flex; flex-direction: column; }
.flex-1 { flex: 1 1 0; }

/* Testo overflow */
.text-ellipsis {
  white-space: nowrap;
  overflow: hidden;
  text-overflow: ellipsis;
}

/* Focus outline accessibile */
button:focus-visible, input:focus-visible, select:focus-visible {
  outline: 2px solid var(--accent-primary);
  outline-offset: 1px;
}

/* Selezione testo */
::selection {
  background: var(--accent-primary);
  color: #fff;
}

/* Input base */
input, select, textarea {
  font-family: var(--font-ui);
  font-size: 12px;
  color: var(--text-primary);
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: var(--border-radius-sm);
}
input:focus, select:focus { outline: none; border-color: var(--accent-primary); }

/* Code/pre */
code, pre {
  font-family: var(--font-mono);
  font-size: 11px;
}

/* Vista attiva (main-view) */
.main-view {
  width: 100%;
  height: 100%;
  overflow: hidden;
}
```

## Animazioni

```css
/* Fade-in pannelli */
@keyframes fadeIn {
  from { opacity: 0; transform: translateY(4px); }
  to   { opacity: 1; transform: translateY(0); }
}
.panel { animation: fadeIn 0.15s ease; }

/* Pulse per loading */
@keyframes pulse {
  0%, 100% { opacity: 1; }
  50%       { opacity: 0.4; }
}
.loading { animation: pulse 1.2s infinite; }

/* Flash highlight per link diff */
@keyframes flashHighlight {
  0%   { background: rgba(30, 144, 255, 0.5); }
  100% { background: transparent; }
}
.flash { animation: flashHighlight 1.5s ease-out; }

/* Slide-in pannello diff */
@keyframes slideUp {
  from { transform: translateY(100%); }
  to   { transform: translateY(0); }
}

/* Shake per errori */
@keyframes shake {
  0%, 100% { transform: translateX(0); }
  25%       { transform: translateX(-4px); }
  75%       { transform: translateX(4px); }
}
.shake { animation: shake 0.3s ease; }
```

## Responsive Breakpoints (WebView2)

```css
/* WebView2 può essere ridimensionata — supporta almeno 3 breakpoints */

/* Larghezza ridotta: nasconde label pulsanti TopBar */
@media (max-width: 900px) {
  .topbar-btn .btn-label { display: none; }
  .topbar-btn { padding: 5px 8px; }
  .editor-right { width: 320px; }
}

/* Molto stretto: collassa colonna destra editor */
@media (max-width: 700px) {
  .editor-right { width: 260px; min-width: 200px; }
  .view-switch-btn span:not(.btn-icon) { display: none; }
}

/* Altezza ridotta: riduce zone4 */
@media (max-height: 600px) {
  .zone4 { height: 160px; }
  --diff-panel-height: 140px;
}
```

## Classi UI di Stato Aggiuntive

```css
/* Segnale con diff nella lista Zone2 */
.signal-row.has-diff { 
  border-left: 3px solid var(--color-diff);
}

/* Riga hover con tooltip colonna destra */
.signal-row td.col-name {
  max-width: 180px;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
}

/* Operation card in Zone3 */
.operation-card {
  background: var(--surface-2);
  border: 1px solid var(--border-color);
  border-radius: var(--border-radius-sm);
  padding: 10px;
  margin-bottom: 8px;
}
.operation-card[data-direction="output"] {
  border-left: 3px solid var(--accent-primary);
}
.operation-card[data-direction="input"] {
  border-left: 3px solid var(--accent-secondary);
}
.op-header { display: flex; justify-content: space-between; margin-bottom: 8px; }
.op-name { font-weight: 700; font-size: 12px; }
.op-dir {
  font-size: 9px; font-weight: 700;
  padding: 2px 6px; border-radius: 3px;
  text-transform: uppercase;
}
.op-dir.output { background: rgba(30,144,255,0.2); color: var(--accent-primary); }
.op-dir.input  { background: rgba(0,201,167,0.2); color: var(--accent-secondary); }
.op-param { display: flex; flex-direction: column; gap: 6px; }
.op-param label { font-size: 11px; color: var(--text-muted); }
.op-input {
  width: 100%;
  padding: 5px 8px;
  background: var(--surface-1);
  border: 1px solid var(--border-color);
  border-radius: var(--border-radius-sm);
  color: var(--text-primary);
  font-size: 12px;
}
.op-input:focus { border-color: var(--accent-primary); outline: none; }

/* Signal info card in Zone3 */
.signal-info-card {
  background: var(--surface-0);
  border: 1px solid var(--border-subtle);
  border-radius: var(--border-radius-sm);
  padding: 8px 10px;
  margin-bottom: 12px;
  display: grid;
  grid-template-columns: 1fr 1fr;
  gap: 4px 12px;
}
.info-row { display: flex; flex-direction: column; gap: 2px; }
.info-row label { font-size: 9px; text-transform: uppercase; color: var(--text-muted); }
.info-row span { font-size: 12px; font-family: var(--font-mono); }

/* Zone1 items */
.zone1-item {
  display: flex;
  align-items: center;
  gap: 6px;
  padding: 5px 8px;
  border-radius: var(--border-radius-sm);
  cursor: grab;
  transition: background var(--transition);
  font-size: 12px;
}
.zone1-item:hover { background: var(--surface-hover); }
.zone1-item.dragging { opacity: 0.4; cursor: grabbing; }
.zone1-item .item-icon { font-size: 11px; flex-shrink: 0; }
.zone1-item .item-name {
  flex: 1;
  overflow: hidden;
  text-overflow: ellipsis;
  white-space: nowrap;
  font-family: var(--font-mono);
  font-size: 11px;
  color: var(--text-secondary);
}
.zone1-item .item-badge {
  font-size: 9px;
  padding: 1px 4px;
  background: var(--surface-2);
  border-radius: 3px;
  color: var(--accent-secondary);
  flex-shrink: 0;
}
```
