---
name: labview-webview2-generic
description: >
  Skill generico per sviluppare applicazioni HTML/CSS/JS embedded in WebView2 all'interno
  di LabVIEW. Usare SEMPRE questo skill quando si crea o modifica qualsiasi web app che:
  - gira dentro un controllo WebView2 di LabVIEW
  - comunica con LabVIEW tramite postMessage / RunScript
  - riceve dati da LabVIEW (JSON payloads, comandi, aggiornamenti stato)
  - deve funzionare offline e self-contained (no CDN, no server)
  Triggera su: WebView2, LabVIEW frontend, postMessage, RunScript, window.chrome.webview,
  app embedded LabVIEW, HTML panel LabVIEW, web app offline LabVIEW.
  NON contiene logica di progetto specifica: per quella usare lo skill di progetto dedicato.
---

# LabVIEW WebView2 — Generic HTML/CSS/JS App Skill

## Contesto Architetturale

Questo skill descrive i **pattern invarianti** per qualsiasi app HTML/CSS/JS
embedded in un controllo WebView2 di LabVIEW.

```
┌────────────────────────────────────────────────────────────┐
│                      LabVIEW (host)                        │
│                                                            │
│   ┌────────────────────────────────────────────────────┐   │
│   │              WebView2 Control                      │   │
│   │                                                    │   │
│   │   index.html ─── style.css ─── script.js          │   │
│   │          │                         │               │   │
│   │     UI / DOM                  App Logic            │   │
│   │          │                         │               │   │
│   │          └─────── postMessage ──────┘              │   │
│   │                        │                           │   │
│   └────────────────────────┼───────────────────────────┘   │
│                            │ ↕ JSON strings                 │
│               LabVIEW Message Handler / RunScript           │
└────────────────────────────────────────────────────────────┘
```

**Regola fondamentale:** LabVIEW è il **backend**. La web app è uno **stateless display
layer** che riceve dati, li visualizza e notifica eventi utente. Non fa I/O diretto.

---

## Stack Tecnico — Vincoli Assoluti

| Regola | Motivo |
|--------|--------|
| Solo Vanilla JS (ES6+) | Nessun build step, funziona offline |
| Solo HTML5 + CSS3 | Self-contained, nessuna dipendenza CDN |
| Nessun `<form>` HTML | Usare `addEventListener` espliciti |
| Comunicazione SOLO via `postMessage` | Unico canale garantito da WebView2 |
| **Tutti gli I/O sono stringhe JSON** | `JSON.stringify()` in uscita, `JSON.parse()` in entrata — sempre, senza eccezioni |
| **Mai `JSON.parse()` senza `try/catch`** | Backslash malformati o escaping errato causano crash silenziosi |
| **Mai costruire JSON per concatenazione** | Usare sempre `JSON.stringify()` — mai template string o concatenazione manuale |
| Funzioni RunScript su `window.*` | Scope globale obbligatorio per RunScript |
| Nessun `alert()` / `confirm()` | Bloccano il thread UI di WebView2 |
| Nessun `localStorage` per dati critici | Non persistente tra sessioni WebView2 |

---

## Canale di Comunicazione WebView2

### JS → LabVIEW  (`postMessage`)

```js
// LabVIEW riceve il messaggio nel suo event handler "Web Message Received"
window.chrome.webview.postMessage(JSON.stringify({
  type: "event",       // "event" | "command" | "response" | "error"
  action: "nomeAzione",
  payload: { /* dati */ },
  timestamp: new Date().toISOString(),
  requestId: crypto.randomUUID()   // opzionale, per request-response tracking
}));
```

### LabVIEW → JS  (`addEventListener`)

```js
// LabVIEW invia tramite il metodo "Post Web Message As String"
window.chrome.webview.addEventListener('message', function(event) {
  let msg;
  try { msg = JSON.parse(event.data); } catch(e) { return; }
  App.LabVIEW.dispatch(msg);
});
```

### LabVIEW → JS  (RunScript)

```js
// LabVIEW chiama: RunScript("window.lvMyFunction('" + jsonString + "')")
// Le funzioni RunScript DEVONO essere su window.* (scope globale)
window.lvMyFunction = function(jsonString) {
  let params;
  try { params = JSON.parse(jsonString); } catch(e) { return; }
  // logica...
  App.LabVIEW.send('response', 'myFunctionResult', { ok: true });
};
```

### Graceful Fallback (sviluppo fuori WebView2)

```js
// Wrapper sicuro — sempre usare questo, mai postMessage diretto
const LabVIEW = {
  isAvailable() {
    return typeof window.chrome !== 'undefined' &&
           typeof window.chrome.webview !== 'undefined';
  },
  send(type, action, payload = {}) {
    if (!this.isAvailable()) {
      console.info('[LabVIEW MOCK] send:', type, action, payload);
      return;
    }
    window.chrome.webview.postMessage(JSON.stringify({
      type, action, payload,
      timestamp: new Date().toISOString()
    }));
  },
  on(handler) {
    if (!this.isAvailable()) return;
    window.chrome.webview.addEventListener('message', (e) => {
      try { handler(JSON.parse(e.data)); } catch(err) { /* ignore malformed */ }
    });
  }
};
```

---

## Schema Messaggio Standard

```json
{
  "type":      "event | command | response | error",
  "action":    "nomeAzioneCamelCase",
  "payload":   {},
  "timestamp": "2025-01-15T10:30:00.000Z",
  "requestId": "uuid-opzionale"
}
```

| type | Direzione | Uso |
|------|-----------|-----|
| `event` | JS → LabVIEW | Notifica azione utente o cambio stato |
| `command` | LabVIEW → JS | LabVIEW ordina un'azione alla UI |
| `response` | JS → LabVIEW | Risposta a una richiesta di LabVIEW |
| `error` | Bidirezionale | Segnalazione errore con dettagli |

---

## Gestione Stringhe JSON — Regole Critiche

> **Regola assoluta:** tutti gli input e output tra LabVIEW e WebView2 sono
> **stringhe JSON**. Non oggetti, non numeri raw, non XML. Sempre e solo stringhe JSON.
> Il punto più fragile del canale è la gestione dei **backslash** e delle **virgolette**
> durante la costruzione delle chiamate RunScript in LabVIEW.

---

### Il Problema: RunScript è una stringa dentro una stringa

Quando LabVIEW costruisce una chiamata RunScript, il JSON da passare alla funzione JS
viene **incapsulato come argomento stringa** all'interno dello script stesso:

```
RunScript( "window.lvLoadData('" & jsonPayload & "')" )
```

Se `jsonPayload` contiene backslash o apici singoli, la stringa JS risultante è **rotta**
prima ancora che `JSON.parse()` venga invocato.

---

### Livelli di Escaping in Gioco

```
Livello 1 — JSON encoding:
  Il valore  C:\path\file.txt
  diventa in JSON:  "C:\\path\\file.txt"

Livello 2 — Incapsulamento in RunScript (apici singoli):
  La stringa JSON  {"path":"C:\\path\\file.txt"}
  dentro RunScript diventa:
  window.lvFn('{"path":"C:\\\\path\\\\file.txt"}')
  ^^^^^ ogni \ deve essere raddoppiato di nuovo per la stringa JS
```

**Regola pratica:** ogni `\` nel valore originale diventa `\\\\` nella stringa RunScript
(4 backslash nella sorgente LabVIEW, se LabVIEW stesso ne consuma uno strato).

---

### Soluzione Raccomandata — Lato LabVIEW

**Usare sempre `Post Web Message As String`** (postMessage) invece di RunScript
per payload con dati arbitrari: evita completamente il problema dell'incapsulamento.

Se RunScript è obbligatorio, usare un'**escape function in LabVIEW** prima di
costruire la stringa dello script:

```
// Pseudocodice LabVIEW — sequenza di Replace String
1. Sostituisci  \   →  \\      (escape backslash)
2. Sostituisci  '   →  \'      (escape apice singolo se usi apici singoli)
   oppure
   Sostituisci  "   →  \"      (escape virgolette se usi apici doppi)
3. Concatena:  "window.lvFn('" & escapedJson & "')"
```

---

### Soluzione Raccomandata — Lato JS

**Mai fidarsi del payload grezzo.** Ogni funzione RunScript deve passare per
`safeParse()` con gestione esplicita degli errori e logging del payload originale:

```js
// ─── Utility: parse sicuro con diagnostica ─────────────────────
function safeParse(str, context = '') {
  try {
    return JSON.parse(str);
  } catch (e) {
    App.Logger.error(`[safeParse] Errore in "${context}":`, e.message);
    App.Logger.error(`[safeParse] Input ricevuto:`, JSON.stringify(str));
    App.LabVIEW.send('error', 'jsonParseError', {
      context,
      message: e.message,
      // NON inviare il payload raw se può contenere dati sensibili
      inputLength: str?.length ?? 0
    });
    return null;
  }
}
```

```js
// ─── Template RunScript con escaping awareness ──────────────────
window.lvLoadData = function(jsonString) {
  // jsonString arriva già come stringa JS (WebView2 ha già fatto un livello di unquoting)
  // Se LabVIEW ha usato apici singoli: window.lvLoadData('...json...')
  //   → jsonString è la stringa JSON grezza, pronta per JSON.parse
  // Se LabVIEW ha usato apici doppi: window.lvLoadData("...json...")
  //   → attenzione alle virgolette interne nel JSON, devono essere escaped

  const params = safeParse(jsonString, 'lvLoadData');
  if (!params) return;   // errore già notificato a LabVIEW da safeParse

  // ... logica ...
  App.LabVIEW.send('response', 'dataLoaded', { ok: true });
};
```

---

### Strategia Alternativa — Base64 per Payload Complessi

Per payload che contengono percorsi Windows, JSON annidati, o qualsiasi stringa
con caratteri speciali, usare **Base64** come trasporto:

**Lato LabVIEW (mittente):**
```
// Codifica il JSON in Base64 prima di passarlo a RunScript
encodedPayload = Base64Encode(jsonPayload)
RunScript("window.lvLoadData('" & encodedPayload & "')")
// Base64 non contiene backslash né apici → nessun problema di escaping
```

**Lato JS (ricevente):**
```js
window.lvLoadData = function(base64String) {
  let jsonString;
  try {
    jsonString = atob(base64String);          // decode Base64 → stringa JSON
  } catch(e) {
    App.LabVIEW.send('error', 'base64DecodeError', { message: e.message });
    return;
  }
  const params = safeParse(jsonString, 'lvLoadData');
  if (!params) return;
  // ... logica ...
};
```

**Lato JS (mittente verso LabVIEW via postMessage):**
```js
// Per postMessage non serve Base64: JSON.stringify gestisce tutto correttamente
App.LabVIEW.send('event', 'dataReady', { value: "C:\\path\\file.txt" });
// JSON.stringify produce automaticamente: {"value":"C:\\path\\file.txt"} ✓
```

---

### Tabella Riepilogativa — Cosa Fare in Ogni Direzione

| Direzione | Metodo | Azione JS | Azione LabVIEW |
|-----------|--------|-----------|----------------|
| JS → LV | `postMessage` | `JSON.stringify(obj)` — **sempre** | Riceve stringa, fare `Unflatten From JSON` |
| LV → JS | `Post Web Message As String` | `JSON.parse(event.data)` via `safeParse()` | Inviare JSON già serializzato (es. `Flatten To JSON`) |
| LV → JS | `RunScript` con payload semplice | `JSON.parse(jsonString)` via `safeParse()` | Escape `\` → `\\` e `'` → `\'` prima di concatenare |
| LV → JS | `RunScript` con payload complesso | `atob(base64String)` poi `JSON.parse()` | Codificare in Base64 prima di passare a RunScript |

---

### Anti-pattern da Non Usare Mai

```js
// ❌ MAI — costruire JSON a mano con concatenazione
const msg = '{"path":"' + filepath + '","value":' + val + '}';
// Se filepath contiene \ o " → JSON invalido

// ✅ SEMPRE — usare JSON.stringify
const msg = JSON.stringify({ path: filepath, value: val });


// ❌ MAI — eval() di stringhe provenienti da LabVIEW
eval(window.chrome.webview.postMessage);

// ❌ MAI — accesso a event.data senza try/catch
window.chrome.webview.addEventListener('message', (e) => {
  const data = JSON.parse(e.data);   // ← crash se malformed
});

// ✅ SEMPRE — safeParse con fallback
window.chrome.webview.addEventListener('message', (e) => {
  const data = safeParse(e.data, 'incomingMessage');
  if (!data) return;
});
```

---

## Architettura JS Consigliata

```js
// Namespace principale — evita collisioni con scope globale
const App = {

  // ─── Stato globale centralizzato ───────────────────────────────
  state: {
    initialized: false,
    // ... campi specifici dell'app
  },

  // ─── Comunicazione LabVIEW ─────────────────────────────────────
  LabVIEW: {
    isAvailable() {
      return typeof window.chrome?.webview !== 'undefined';
    },
    send(type, action, payload = {}) {
      const msg = JSON.stringify({ type, action, payload, timestamp: new Date().toISOString() });
      if (this.isAvailable()) {
        window.chrome.webview.postMessage(msg);
      } else {
        App.Logger.log('[MOCK send]', type, action, payload);
      }
    },
    dispatch(msg) {
      // Router messaggi in arrivo da LabVIEW
      const handler = App._commandHandlers[msg.action];
      if (handler) {
        handler(msg.payload);
      } else {
        App.Logger.warn('Unhandled command:', msg.action);
      }
    },
    listen() {
      if (!this.isAvailable()) return;
      window.chrome.webview.addEventListener('message', (e) => {
        try { App.LabVIEW.dispatch(JSON.parse(e.data)); } catch {}
      });
    }
  },

  // ─── Registro handler comandi LabVIEW → JS ─────────────────────
  _commandHandlers: {
    // Esempio: 'loadData': (payload) => { App.Data.load(payload); }
    // Popolare qui o con App.registerCommand()
  },
  registerCommand(action, fn) {
    this._commandHandlers[action] = fn;
  },

  // ─── Logger controllabile da LabVIEW ───────────────────────────
  Logger: {
    enabled: false,
    log(...args)  { if (this.enabled) console.log('[APP]', ...args); },
    warn(...args) { if (this.enabled) console.warn('[APP]', ...args); },
    error(...args){ console.error('[APP]', ...args); },   // error sempre visibile
    setEnabled(bool) { this.enabled = bool; }
  },

  // ─── UI helpers ────────────────────────────────────────────────
  UI: {
    toast: {
      show(message, type = 'info', durationMs = 3000) {
        // type: 'info' | 'success' | 'warning' | 'error'
        const el = document.getElementById('toast');
        if (!el) return;
        el.textContent = message;
        el.className = `toast toast--${type} toast--visible`;
        setTimeout(() => el.classList.remove('toast--visible'), durationMs);
      }
    },
    modal: {
      open(title, bodyHTML, onConfirm = null) {
        document.getElementById('modal-title').textContent = title;
        document.getElementById('modal-body').innerHTML = bodyHTML;
        document.getElementById('modal-overlay').classList.remove('hidden');
        if (onConfirm) {
          document.getElementById('modal-confirm').onclick = () => {
            onConfirm();
            this.close();
          };
        }
      },
      close() {
        document.getElementById('modal-overlay').classList.add('hidden');
      }
    },
    setLoading(bool) {
      document.getElementById('loading-overlay')?.classList.toggle('hidden', !bool);
    }
  },

  // ─── Init ──────────────────────────────────────────────────────
  init() {
    App.LabVIEW.listen();
    App.state.initialized = true;
    App.Logger.log('App initialized, LabVIEW available:', App.LabVIEW.isAvailable());
    App.LabVIEW.send('event', 'appReady', { version: '1.0' });
  }
};

// Avvio
document.addEventListener('DOMContentLoaded', () => App.init());
```

---

## Funzioni RunScript — Template

Le funzioni RunScript sono richiamate da LabVIEW con:
`RunScript("window.nomeFunzione('" & escapedJson & "'")`

```js
// ─── Template funzione RunScript ───────────────────────────────
window.lvSetLogLevel = function(jsonString) {
  try {
    const { enabled } = JSON.parse(jsonString);
    App.Logger.setEnabled(!!enabled);
    App.LabVIEW.send('response', 'logLevelSet', { enabled });
  } catch(e) {
    App.LabVIEW.send('error', 'logLevelSet', { message: e.message });
  }
};

window.lvGetState = function() {
  const snapshot = { ...App.state, timestamp: new Date().toISOString() };
  App.LabVIEW.send('response', 'stateSnapshot', snapshot);
};

window.lvNavigateTo = function(jsonString) {
  try {
    const { view } = JSON.parse(jsonString);
    App.UI.router?.navigate(view);
  } catch(e) {}
};

// Pattern standard per ogni RunScript:
// 1. try/catch sempre
// 2. JSON.parse del parametro
// 3. Azione sull'app
// 4. App.LabVIEW.send() di conferma o risposta
// 5. In caso errore: App.LabVIEW.send('error', ...)
```

---

## Struttura HTML Base

```html
<!DOCTYPE html>
<html lang="it">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>App Name</title>
  <link rel="stylesheet" href="style.css">
</head>
<body>

  <!-- TopBar -->
  <header id="topbar"></header>

  <!-- Sidebar (opzionale) -->
  <aside id="sidebar"></aside>

  <!-- Area contenuto principale -->
  <main id="content"></main>

  <!-- StatusBar (opzionale) -->
  <footer id="statusbar"></footer>

  <!-- Toast notifiche -->
  <div id="toast" class="toast" role="alert" aria-live="polite"></div>

  <!-- Loading overlay -->
  <div id="loading-overlay" class="hidden">
    <div class="spinner"></div>
  </div>

  <!-- Modal globale -->
  <div id="modal-overlay" class="hidden" role="dialog">
    <div id="modal-box">
      <div id="modal-header">
        <span id="modal-title"></span>
        <button id="modal-close">✕</button>
      </div>
      <div id="modal-body"></div>
      <div id="modal-footer">
        <button id="modal-cancel">Annulla</button>
        <button id="modal-confirm">Conferma</button>
      </div>
    </div>
  </div>

  <script src="script.js"></script>
</body>
</html>
```

---

## CSS Base — Variabili e Layout

```css
/* ─── Reset e variabili ────────────────────────────────────── */
*, *::before, *::after { box-sizing: border-box; margin: 0; padding: 0; }

:root {
  /* Palette neutra — sovrascrivere per il progetto specifico */
  --bg-app:         #0d1b2a;
  --bg-surface:     #1a2f45;
  --bg-surface-2:   #243b55;
  --border-color:   #2a4a6b;
  --accent:         #1e90ff;
  --accent-hover:   #3aa0ff;
  --text-primary:   #e8f0fe;
  --text-muted:     #7a96b0;
  --color-ok:       #4caf50;
  --color-warning:  #ff9800;
  --color-error:    #f44336;
  --color-info:     #2196f3;

  /* Dimensioni layout */
  --topbar-height:   48px;
  --sidebar-width:   48px;     /* solo icone */
  --statusbar-height:24px;
  --border-radius:   6px;
  --transition:      150ms ease;

  /* Typography */
  font-family: 'Segoe UI', system-ui, sans-serif;
  font-size: 13px;
  line-height: 1.4;
}

html, body {
  height: 100%;
  width: 100%;
  overflow: hidden;              /* WebView2: no scrollbar su body */
  background: var(--bg-app);
  color: var(--text-primary);
}

/* ─── Root grid layout (con sidebar e statusbar) ──────────── */
body {
  display: grid;
  grid-template-rows: var(--topbar-height) 1fr var(--statusbar-height);
  grid-template-columns: var(--sidebar-width) 1fr;
  grid-template-areas:
    "topbar  topbar"
    "sidebar content"
    "status  status";
}

/* Se l'app non ha sidebar: usare grid-template-columns: 1fr */
/* Se l'app non ha statusbar: usare grid-template-rows: var(--topbar-height) 1fr */

#topbar    { grid-area: topbar;   background: #0a1628; border-bottom: 1px solid var(--border-color); display: flex; align-items: center; padding: 0 12px; gap: 8px; }
#sidebar   { grid-area: sidebar;  background: #0a1628; border-right: 1px solid var(--border-color);  overflow-y: auto; display: flex; flex-direction: column; align-items: center; padding: 8px 0; gap: 4px; }
#content   { grid-area: content;  overflow: hidden; position: relative; }
#statusbar { grid-area: status;   background: #0a1628; border-top: 1px solid var(--border-color); display: flex; align-items: center; padding: 0 12px; font-size: 11px; color: var(--text-muted); }

/* ─── Toast ──────────────────────────────────────────────── */
.toast {
  position: fixed; bottom: 32px; right: 16px; z-index: 9999;
  padding: 8px 16px; border-radius: var(--border-radius);
  font-size: 13px; opacity: 0; pointer-events: none;
  transition: opacity var(--transition);
  background: var(--bg-surface-2);
  border: 1px solid var(--border-color);
}
.toast--visible { opacity: 1; pointer-events: auto; }
.toast--info    { border-left: 3px solid var(--color-info); }
.toast--success { border-left: 3px solid var(--color-ok); }
.toast--warning { border-left: 3px solid var(--color-warning); }
.toast--error   { border-left: 3px solid var(--color-error); }

/* ─── Modal ──────────────────────────────────────────────── */
#modal-overlay {
  position: fixed; inset: 0; z-index: 1000;
  background: rgba(0,0,0,0.6);
  display: flex; align-items: center; justify-content: center;
}
#modal-box {
  background: var(--bg-surface); border: 1px solid var(--border-color);
  border-radius: var(--border-radius); min-width: 360px; max-width: 600px;
  box-shadow: 0 8px 32px rgba(0,0,0,0.4);
}
#modal-header { display: flex; align-items: center; justify-content: space-between; padding: 12px 16px; border-bottom: 1px solid var(--border-color); }
#modal-body   { padding: 16px; }
#modal-footer { display: flex; justify-content: flex-end; gap: 8px; padding: 12px 16px; border-top: 1px solid var(--border-color); }

/* ─── Loading overlay ────────────────────────────────────── */
#loading-overlay {
  position: absolute; inset: 0; z-index: 500;
  background: rgba(13,27,42,0.7);
  display: flex; align-items: center; justify-content: center;
}
.spinner {
  width: 32px; height: 32px;
  border: 3px solid var(--border-color);
  border-top-color: var(--accent);
  border-radius: 50%;
  animation: spin 0.8s linear infinite;
}
@keyframes spin { to { transform: rotate(360deg); } }

/* ─── Utility ────────────────────────────────────────────── */
.hidden { display: none !important; }

.btn {
  padding: 5px 12px; border-radius: var(--border-radius);
  border: 1px solid var(--border-color);
  background: var(--bg-surface-2); color: var(--text-primary);
  cursor: pointer; font-size: 12px; transition: background var(--transition);
}
.btn:hover { background: var(--accent); border-color: var(--accent); }
.btn--primary { background: var(--accent); border-color: var(--accent); }
.btn--danger  { background: var(--color-error); border-color: var(--color-error); }

.icon-btn {
  width: 36px; height: 36px; border-radius: var(--border-radius);
  display: flex; align-items: center; justify-content: center;
  border: none; background: transparent; color: var(--text-muted);
  cursor: pointer; font-size: 16px; transition: all var(--transition);
}
.icon-btn:hover  { background: var(--bg-surface-2); color: var(--text-primary); }
.icon-btn.active { color: var(--accent); }

/* Scrollbar personalizzata */
::-webkit-scrollbar       { width: 6px; height: 6px; }
::-webkit-scrollbar-track { background: transparent; }
::-webkit-scrollbar-thumb { background: var(--border-color); border-radius: 3px; }
::-webkit-scrollbar-thumb:hover { background: var(--text-muted); }
```

---

## Router SPA Minimale

```js
// Per app con viste multiple — senza dipendenze
const Router = {
  views: {},          // { 'view-name': HTMLElement }
  current: null,

  register(name, el) {
    this.views[name] = el;
  },

  navigate(name) {
    if (!this.views[name]) { App.Logger.warn('View not found:', name); return; }
    Object.entries(this.views).forEach(([k, el]) => {
      el.classList.toggle('hidden', k !== name);
    });
    this.current = name;
    App.LabVIEW.send('event', 'viewChanged', { view: name });
  }
};

// Uso:
// Router.register('dashboard', document.getElementById('view-dashboard'));
// Router.register('settings',  document.getElementById('view-settings'));
// Router.navigate('dashboard');
```

---

## Gestione Errori — Regole

```js
// 1. safeParse — mai JSON.parse diretto, sempre questa utility
//    Vedi versione completa con logging nella sezione "Gestione Stringhe JSON"
function safeParse(str, context = '') {
  try {
    return JSON.parse(str);
  } catch (e) {
    App.Logger.error(`[safeParse] Errore in "${context}":`, e.message);
    App.LabVIEW.send('error', 'jsonParseError', { context, message: e.message, inputLength: str?.length ?? 0 });
    return null;
  }
}

// 2. Accessi a proprietà nested sempre con optional chaining
const value = msg?.payload?.data?.field ?? defaultValue;

// 3. Funzioni RunScript sempre blindate tramite safeParse
window.lvExample = function(jsonString) {
  const params = safeParse(jsonString, 'lvExample');
  if (!params) return;   // errore già notificato a LabVIEW da safeParse
  // logica...
  App.LabVIEW.send('response', 'lvExampleResult', { ok: true });
};

// 4. Errori critici sempre segnalati a LabVIEW
window.addEventListener('error', (e) => {
  App.LabVIEW.send('error', 'uncaughtError', {
    message: e.message, filename: e.filename, line: e.lineno
  });
});
```

---

## Azioni Standard (sempre implementare)

Queste azioni sono comuni a qualsiasi app WebView2/LabVIEW:

| action | Direzione | Quando |
|--------|-----------|--------|
| `appReady` | JS → LV | Al termine di `DOMContentLoaded` + init |
| `setLogLevel` | LV → JS | `{ enabled: bool }` — RunScript o postMessage |
| `getState` | LV → JS | Richiede snapshot stato UI |
| `stateSnapshot` | JS → LV | Risposta a `getState` |
| `viewChanged` | JS → LV | Cambio vista/schermata |
| `userAction` | JS → LV | Azione generica utente (generico fallback) |
| `error` | JS → LV | Qualsiasi errore JS catturato |

---

## Checklist Implementazione

Prima di consegnare qualsiasi file HTML/JS/CSS per WebView2/LabVIEW:

- [ ] `body` ha `overflow: hidden` — nessun scroll sul documento
- [ ] Nessun tag `<form>` — solo `addEventListener`
- [ ] Nessun `alert()` / `confirm()` / `prompt()`
- [ ] Tutte le RunScript sono su `window.*`
- [ ] Ogni RunScript ha `try/catch` tramite `safeParse()` e risponde sempre a LabVIEW
- [ ] Nessun `JSON.parse()` diretto — sempre `safeParse(str, context)` con nome contesto
- [ ] Nessuna costruzione JSON per concatenazione — sempre `JSON.stringify()`
- [ ] Payload RunScript con percorsi Windows o caratteri speciali: usare Base64 o `postMessage`
- [ ] `App.LabVIEW.isAvailable()` verificato prima di ogni `postMessage`
- [ ] Nessun CDN esterno — tutto self-contained
- [ ] `App.LabVIEW.send('event', 'appReady', ...)` al termine dell'init
- [ ] Logger usa `App.Logger.log()`, mai `console.log()` diretto
- [ ] Gli errori JS globali vengono notificati a LabVIEW via `uncaughtError`

---

## Note su WebView2 — Comportamenti da Ricordare

| Comportamento | Dettaglio |
|---------------|-----------|
| `window.chrome.webview` | Disponibile solo dentro WebView2, non nel browser normale |
| Encoding messaggi | I messaggi postMessage arrivano come `event.data` (stringa) |
| RunScript timing | Può essere chiamato prima del `DOMContentLoaded` — usare flag `initialized` |
| Focus e tastiera | WebView2 gestisce il focus — non usare `tabindex` aggressivi |
| Zoom | WebView2 può scalare il contenuto — usare `vw/vh` con cautela |
| DevTools | Attivabili da LabVIEW — utili in sviluppo, disabilitare in produzione |
| CORS | Non applicabile — app locale, nessuna origin restriction interna |
| Sicurezza | Non eseguire mai `eval()` su input provenienti da LabVIEW senza sanificazione |
