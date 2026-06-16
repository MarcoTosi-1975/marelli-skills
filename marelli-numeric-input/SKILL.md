---
name: marelli-numeric-input
description: >
  Componente HTML/JS riutilizzabile "MarelliNumericInput" — cluster per input numerico
  con validazione real-time, toggle DEC/HEX, selezione tipo dato (u8 u16 u32 i8 i16 i32 i64 float double),
  range bar visivo, flag TS per accettare stringhe, selettore tipo opzionale (showType).
  Usare quando si crea o modifica questo controllo in qualsiasi progetto WebView2/LabVIEW o pagina HTML Marelli.
  Trigger: "numeric input cluster", "controllo numerico Marelli", "MarelliNumericInput",
  "input con tipo dato", "range bar input", "flag TS input", "hex dec input", "showType".
---

# Marelli Numeric Input — Cluster

Componente JS vaniglia (class-based), auto-contenuto, progettato per essere embedded in
WebView2/LabVIEW o in qualsiasi pagina HTML con Tailwind CDN e Marelli Design System.

---

## Anatomia visiva

```
[TS] [──── input 250px ────────] [DEC|HEX] [type▾] [?]
     [min ═══●══════════════ max]   ← range bar (12px, sotto input)
```

Altezza riga controlli: **30px**. Altezza totale cluster (con range bar): ~46px.
Il cluster usa `align-items: flex-start` per permettere la range bar sotto l'input.

---

## Opzioni costruttore

| Opzione | Tipo | Default | Descrizione |
|---|---|---|---|
| `defaultType` | string | `'u32'` | Tipo dato iniziale |
| `defaultFormat` | string | `'dec'` | Formato iniziale: `'dec'` o `'hex'` |
| `defaultTS` | boolean | `false` | TS mode attivo all'avvio |
| `showType` | boolean | `true` | **Se `false`, il selettore tipo è nascosto** (tipo fissato a design time) |
| `defaultValue` | string | `''` | Valore iniziale |
| `onChange` | function | null | Callback `(state, parsed) => void` |

---

## Tipi di dato supportati

| Tipo | Range dec | Hex pad | Note |
|---|---|---|---|
| `u8` | 0 … 255 | 2 | — |
| `u16` | 0 … 65535 | 4 | — |
| `u32` | 0 … 4,294,967,295 | 8 | — |
| `i8` | −128 … 127 | 2 | two's complement |
| `i16` | −32768 … 32767 | 4 | two's complement |
| `i32` | −2,147,483,648 … 2,147,483,647 | 8 | two's complement |
| `i64` | −9.2E18 … 9.2E18 | 16 | BigInt internamente |
| `float` | −3.40e+38 … 3.40e+38 | — | HEX N/A |
| `double` | −1.80e+308 … 1.80e+308 | — | HEX N/A |

---

## Stati di validità

| Stato | Colore bordo | Icona | Condizione |
|---|---|---|---|
| `empty` | grigio (default) | — | input vuoto |
| `ok` | `#10B981` verde | ✓ | valore nel range del tipo |
| `err` | `#EF4444` rosso | ✗ | formato non valido per tipo/formato corrente |
| `oor` | `#F59E0B` arancio | ⚠ | valore fuori range |
| `ts` | `#00A3E0` blu Marelli | T | TS mode ON, qualsiasi stringa accettata (placeholder: `FileGlobal`) |

---

## API pubblica

```javascript
const x = new MarelliNumericInput('#container', { ...opts });

x.getValue()         // → string (valore grezzo nel campo)
x.getParsed()        // → number | BigInt | null (solo se vld === 'ok')
x.isValid()          // → boolean (true se 'ok' o 'ts')
x.getState()         // → { type, fmt, ts, val, vld }
x.setValue('255')    // imposta valore programmatico
x.setType('i16')     // cambia tipo a runtime
x.setTS(true)        // abilita/disabilita TS mode
x.toggleType(false)  // mostra/nasconde selettore tipo
x.onChange(cb)       // registra callback
```

### Callback `onChange`

```javascript
onChange: (state, parsed) => {
  // state.type   → 'u32' | 'i16' | 'float' | ...
  // state.fmt    → 'dec' | 'hex'
  // state.ts     → boolean
  // state.val    → string (raw)
  // state.vld    → 'empty' | 'ok' | 'err' | 'oor' | 'ts'
  // parsed       → number | BigInt | null
}
```

---

## Utilizzo base

```html
<!-- Dipendenze -->
<link href="https://fonts.googleapis.com/css2?family=Space+Grotesk:wght@400;600;700&family=Urbanist:wght@400;500;600&display=swap" rel="stylesheet"/>
<script src="https://cdn.tailwindcss.com"></script>

<!-- Container -->
<div id="myInput"></div>

<!-- Istanza -->
<script>
const voltage = new MarelliNumericInput('#myInput', {
  defaultType: 'float',
  showType: false,          // tipo fissato, selettore nascosto
  defaultFormat: 'dec',
  onChange: (state, parsed) => {
    if (state.vld === 'ok') console.log('Voltage:', parsed);
  }
});
</script>
```

---

## Pattern showType

`showType: false` è la modalità di produzione: il tipo è deciso a design time,
l'utente non lo può cambiare. Il selettore sparisce, il cluster è più compatto.

```javascript
// Design time: l'ingegnere sceglie il tipo
const canId  = new MarelliNumericInput('#canId',  { defaultType:'u32', defaultFormat:'hex', showType:false });
const speed  = new MarelliNumericInput('#speed',  { defaultType:'float', showType:false });
const label  = new MarelliNumericInput('#label',  { defaultType:'u8',  defaultTS:true, showType:false });
```

---

## Range bar

La range bar (3px, sotto l'input, larga 250px) mostra la posizione del valore corrente
nel range totale del tipo selezionato. I label min/max usano formato compatto:
- Interi grandi: `4.3G`, `−2.1G`, `65.5k`
- Float: `−3.4e+38`, `3.4e+38`
- i64: `−9.2E18`, `9.2E18`

Il dot (cerchio blu) si sposta in tempo reale con la transizione CSS `left .2s ease`.
Scompare se il valore è `empty`, `err`, `oor` o in `ts` mode.

---

## Design system Marelli (token usati)

```css
:root {
  --mn:  #001A72;   /* Navy — TS attivo, DEC/HEX attivo, range fill */
  --mb:  #00A3E0;   /* Blue — focus, TS border, tooltip, range dot  */
  --mbg: #F8FAFC;   /* Sfondo pannello                               */
  --mt:  #1E293B;   /* Testo principale                              */
  --mbd: #E2E8F0;   /* Bordi controlli                               */
  --mbt: #E0F5FC;   /* Blue tint — background TS mode                */
}
```

Font: `font-family: 'Courier New', monospace; font-size: 11px; text-align: right`
per l'input numerico. `'Urbanist'` per label. `'Space Grotesk'` per heading.

---

## Dimensioni

| Elemento | Width | Height |
|---|---|---|
| TS button | ~46px | 30px |
| Input field | 250px | 30px |
| Range bar row | 250px | 12px |
| DEC/HEX toggle | ~70px | 30px |
| Type select | ~72px | 30px |
| Info button | 26px | 30px |

---

## Note implementative

- **BigInt** usato per validazione precisa di i64 e per tutte le comparazioni intere
  (evita float overflow su u32 max)
- **Hex signed** = two's complement: `0x80` per i8 = −128, `0xFF` = −1
- **HEX disabilitato** automaticamente per `float` e `double`
- **TS mode** bypass della validazione: il campo accetta qualsiasi stringa,
  font torna `Urbanist`, allineamento rimane `text-align: right`,
  placeholder mostra `FileGlobal`, pulsanti DEC/HEX → `opacity: 0.12` + `disabled`
- **getParsed()** restituisce `BigInt` per i64, `number` per tutti gli altri
- Il file HTML di riferimento è `marelli-numeric-input.html`

---

## Dove trovare il file sorgente

```
/mnt/user-data/outputs/marelli-numeric-input.html
```

Contiene la demo completa con tutte le istanze e la documentazione API inline.
