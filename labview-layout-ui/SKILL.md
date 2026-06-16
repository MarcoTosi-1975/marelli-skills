---
name: labview-layout-ui
description: >
  Skill per il layout visivo e i componenti UI della web app JSON DB Editor (WebView2/LabVIEW).
  Da usare solo quando richiesto esplicitamente dall'utente.
---

# Layout UI — JSON DB Editor (WebView2/LabVIEW)

## Due Viste Principali

L'app ha **due macro-viste** selezionabili dalla TopBar:

| Vista | Nome interno | Descrizione |
|-------|-------------|-------------|
| 🔧 | `view-editor` | Signal Editor — 4 zone per editing segnali |
| 🔍 | `view-comparison` | DB Comparison — N pannelli JSON scorrevoli + diff panel |

Leggi `references/layout-editor.md` per il dettaglio della Vista Editor.
Leggi `references/layout-comparison.md` per il dettaglio della Vista Comparison.
Leggi `references/layout-components.md` per TopBar, StatusBar, sidebar, componenti riusabili.
Leggi `references/layout-css.md` per tutte le variabili CSS, grid system e temi.

---

## Schema Generale (Entrambe le Viste)

```
┌─────────────────────────────────────────────────────────────────┐
│  TOPBAR  (56px fissi)                                           │
│  Menu1: [open][save][import][validate] ───── [combo Info] [🔧🔍]│
├──┬──────────────────────────────────────────────────────────────┤
│  │                                                               │
│SI│          AREA CONTENUTO VISTA ATTIVA                         │
│DE│          (vista-editor  |  vista-comparison)                 │
│BA│                                                               │
│R │                                                               │
│  │                                                               │
├──┴──────────────────────────────────────────────────────────────┤
│  STATUSBAR  (28px fissi)                                        │
└─────────────────────────────────────────────────────────────────┘
```

**Sidebar sinistra:** 48px di larghezza fissa, solo icone (no testo).
Cambia contenuto (Menu2 o Menu3) in base alla vista attiva.

---

## Regole CSS Fondamentali

```css
/* Root layout — SEMPRE questo, mai modificare */
body {
  display: grid;
  grid-template-rows: 56px 1fr 28px;
  grid-template-columns: 48px 1fr;
  grid-template-areas:
    "topbar  topbar"
    "sidebar content"
    "status  status";
  height: 100vh;
  overflow: hidden;
  font-family: 'Segoe UI', system-ui, sans-serif;
  background: var(--bg-app);
  color: var(--text-primary);
}

#topbar    { grid-area: topbar; }
#sidebar   { grid-area: sidebar; }
#content   { grid-area: content; overflow: hidden; }
#statusbar { grid-area: status; }
```

---

## Switching Viste

```js
// Cambio vista — unico punto di controllo
function switchView(viewId) {
  // 'view-editor' | 'view-comparison'
  document.querySelectorAll('.main-view').forEach(v => {
    v.classList.toggle('hidden', v.id !== viewId);
  });
  document.querySelectorAll('.sidebar-menu').forEach(m => {
    m.classList.toggle('hidden', m.dataset.view !== viewId);
  });
  document.querySelectorAll('[data-switch]').forEach(btn => {
    btn.classList.toggle('active', btn.dataset.switch === viewId);
  });
  App.state.activeView = viewId;
  App.Logger.log('switchView →', viewId);
  sendToLabVIEW('event', 'viewChanged', { view: viewId });
}
```

---

## Convenzioni Colori Vista

| Elemento | Colore |
|----------|--------|
| Sfondo app | `#0d1b2a` (blu notte) |
| Pannelli/card | `#1a2f45` |
| Bordo pannelli | `#2a4a6b` |
| TopBar/Sidebar | `#0a1628` |
| Accent primario | `#1e90ff` |
| Accent secondario | `#00c9a7` |
| Testo primario | `#e8f0fe` |
| Testo muted | `#7a96b0` |
| OK/match | `#4caf50` |
| Warning | `#ff9800` |
| Error/diff | `#f44336` |
| Highlight diff | `rgba(244,67,54,0.15)` |

---

## Struttura File HTML

```html
<body>
  <header id="topbar"><!-- vedi layout-components.md --></header>

  <aside id="sidebar">
    <!-- Menu2: visibile solo in view-editor -->
    <nav class="sidebar-menu" data-view="view-editor" id="menu2">
      <!-- icone: file JSON, alias, signal list, settings -->
    </nav>
    <!-- Menu3: visibile solo in view-comparison -->
    <nav class="sidebar-menu hidden" data-view="view-comparison" id="menu3">
      <!-- icone: check, diff, validate, export -->
    </nav>
  </aside>

  <main id="content">
    <!-- Vista 1: Signal Editor -->
    <div id="view-editor" class="main-view">
      <!-- Zone1 + Zone2 a sinistra, Zone3 + Zone4 a destra -->
      <!-- Vedi references/layout-editor.md -->
    </div>

    <!-- Vista 2: DB Comparison -->
    <div id="view-comparison" class="main-view hidden">
      <!-- 3 colonne JSON + pannello diff in basso -->
      <!-- Vedi references/layout-comparison.md -->
    </div>
  </main>

  <footer id="statusbar"><!-- vedi layout-components.md --></footer>

  <!-- Modal globale (riusato da entrambe le viste) -->
  <div id="modal-overlay" class="hidden">
    <div id="modal-box">
      <div id="modal-header"></div>
      <div id="modal-body"></div>
      <div id="modal-footer"></div>
    </div>
  </div>
</body>
```

---

## Priorità di Implementazione

1. Struttura grid `body` + aree named
2. TopBar con tutti i pulsanti e switch vista
3. Sidebar con Menu2 e Menu3
4. Vista Editor (4 zone) — più complessa
5. Vista Comparison (3 colonne + diff)
6. StatusBar
7. Modal globale
8. Interazioni: drag&drop, resize pannelli, filtro search
