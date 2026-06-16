# marelli-skills

Skill library for AI coding agents — Marelli industrial automation ecosystem.

## Install

```bash
# All skills
npx skills add YOUR_GITHUB_USERNAME/marelli-skills --all -g

# Single skill
npx skills add YOUR_GITHUB_USERNAME/marelli-skills --skill marelli-numeric-input -g
```

## Skills

### `marelli-numeric-input`

Reusable HTML/JS cluster component for numeric input with:
- Real-time validation per data type (u8, u16, u32, i8, i16, i32, i64, float, double)
- DEC / HEX toggle with two's complement support
- Visual range bar showing current value position
- TS mode (Test String) — accepts any string, FileGlobal placeholder
- Optional type selector (`showType`) — hide at design time, set programmatically
- Marelli Design System tokens (Navy `#001A72`, Blue `#00A3E0`)

Triggers: `numeric input cluster`, `MarelliNumericInput`, `input con tipo dato`,
`range bar input`, `hex dec input`, `flag TS`, `showType`

### `labview-webview2-generic`

Generic skill for any HTML/CSS/JS app embedded in a LabVIEW WebView2 control.
Covers `postMessage`/`RunScript` communication, offline/self-contained constraints
(no CDN, no server), and `window.chrome.webview` patterns.

Triggers: `WebView2`, `LabVIEW frontend`, `postMessage`, `RunScript`,
`app embedded LabVIEW`, `HTML panel LabVIEW`

### `labview-layout-ui`

Visual layout and UI component skill for the JSON DB Editor web app. Includes
reference docs comparing layout strategies, CSS patterns, and component specs.
Use only when explicitly requested.

Triggers: explicit request for layout/UI work on the JSON DB Editor

---

Compatible with: Claude Code, Amp, Cline, Cursor, Codex, Augment, and 60+ other agents.
