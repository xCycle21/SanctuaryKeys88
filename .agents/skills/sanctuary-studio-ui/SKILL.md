---
name: sanctuary-studio-ui
description: Design system, layout rules and verification workflow for the Sanctuary Keys 88 web UI (PWA/Electron/Capacitor). Use when editing index.html UI, styles, or adding features.
---

# Sanctuary Keys 88 — Pro Max Studio UI System

Use this skill whenever editing `01-PWA-Web-App/index.html`, adding UI controls, or adjusting layout/themes across the shared web UI (PWA, Windows Electron `.EXE`, iOS Capacitor `.IPA`, Android Capacitor `.APK`).

Read [PRODUCT.md](../../PRODUCT.md), [DESIGN.md](../../DESIGN.md), and [MASTER.md](../../design-system/sanctuary-keys-88/MASTER.md) before changing surfaces.

## Design Direction & Token System

The web UI uses the **Pro Max Studio** design layer (`html[data-ui="studio"]` + `<style id="sk-studio-ui">`), generated via `ui-ux-pro-max` (`Dark Mode (OLED)` + `Music Creation & Beat Maker`):

| Token | Pro Max Dark (`gold` / default) | Light Studio (`ivory`) | Purpose |
|---|---|---|---|
| `--bg` | `#090d16` | `#f4f6fa` | Page canvas, input fill, piano keywell |
| `--surface` | `#111827` | `#ffffff` | Topbar, cards, modals |
| `--surface-2` | `#192234` | `#eef2f7` | Nested modules, secondary buttons, mixer channels |
| `--surface-3` | `#233049` | `#e2e8f0` | Hover fill |
| `--border` | `rgba(255,255,255,0.09)` | `#d8e0ea` | Default 1px card/control border |
| `--border-strong` | `rgba(255,255,255,0.17)` | `#cbd5e1` | Hover/active borders |
| `--text` | `#f8fafc` | `#0f172a` | Primary copy & headings |
| `--text-muted` | `#94a3b8` | `#475569` | Secondary labels & metadata |
| `--accent` | `#7c3aed` | `#6d28d9` | Primary CTA, active keys, active borders |
| `--accent-bright` | `#a78bfa` | `#6d28d9` | Bright accent text/thumbs on dark surfaces |
| `--accent-ink` | `#ffffff` | `#ffffff` | Text on solid `--accent` buttons |
| `--signal` | `#22c55e` | `#15803d` | Connected MIDI/audio active, FX ON, beat steps |
| `--danger` | `#ef4444` | `#dc2626` | Recording state, panic / all-notes-off |

## Component & Responsive Rules

- **Topbar (`56px` sticky):** Brand mark + title + version badge on left; status pills (`#midi-badge`, sibling `#v762-rescan-midi-btn`, `#latency-badge`, `#voice-count`) and action buttons with `15px` inline stroke SVGs (`aria-hidden="true"`) + `<span class="btn-label">` on right.
- **Hierarchy & Layout Order:** `#song-ribbon` -> `#setlist-ribbon` -> `.piano-centerpiece` (toolbar -> `#v76-voice-strip` -> `#piano-scroll` directly visible above the fold) -> `#studio-mixer-strip` -> `nav.mobile-tabs` -> `main.workspace` (2-col on `768px+` tablet/desktop, optional 4-col `>= 1200px`, 1-col mobile tabs `<= 767px`) -> `#studio-tools` -> `#scripture-banner`.
- **Typography:** System sans for UI and `ui-monospace` with `font-variant-numeric: tabular-nums` for BPM, latency, voice counts, and chords. Never load external Google Fonts at runtime.
- **Focus & Touch Targets:** `scroll-padding-top: 72px; scroll-padding-bottom: 84px;`, `cursor: pointer`, `2px solid var(--ring)` `:focus-visible`. Mobile (`<= 767px`) enforces `>= 44px` action buttons and `48px` bottom tabs with `8px` spacing and `env(safe-area-inset-bottom)`.

## Banned Patterns

- **No gradients or glowing halos** on cards, buttons, or backgrounds (preserve realistic key styling in `.key-design-*` only, with flat `--accent` active states).
- **No `backdrop-filter` / glassmorphism** blurs.
- **No emoji or Unicode pictographs** in UI labels, buttons, or JS toggle strings (use inline `1.75px` stroke SVGs or plain words).
- **No all-caps letter-spaced labels** or decorative serif headings.
- **No fake static equalizer bars/meters** (keep `#v72-daw-rack` hidden).
- **No bare text replacement on icon buttons:** Always update `.btn-label` inside icon buttons so dynamic i18n/JS text never deletes inline SVGs.

## ID, Storage & Parity Preservation

- **Never rename or remove** existing element `id`s, JS-queried classes, `data-i18n` keys, `data-theme` values (`gold`, `modern`, `worship`, `black`, `emerald`, `midnight`, `ivory`), or `localStorage` keys (`sanctuary88_*`).
- **Single-file parity:** Edit only `01-PWA-Web-App/index.html` (and `manifest.json` / `icons/`), then run `tools/sync-web.ps1` to mirror to Electron (`02-Windows-EXE-Desktop/app/`), iOS Capacitor (`03-iOS-IPA-App/capacitor-ios/www/`), and Android Capacitor (`04-Android-APK-App/www/`).

## Mandatory Verification

After every change to `01-PWA-Web-App/index.html`:

1. `node tools/check-syntax.mjs 01-PWA-Web-App/index.html`
2. `node tools/smoke-test.mjs 01-PWA-Web-App/index.html` (verifies 1440px desktop, 768px tablet, 390px & 375px mobile, audio signal, pointer/MIDI, click sweep, and screenshots)
3. `powershell -ExecutionPolicy Bypass -File tools/sync-web.ps1`
