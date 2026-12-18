# Design System — Sanctuary Keys 88

Canonical `ui-ux-pro-max` reference: [MASTER.md](design-system/sanctuary-keys-88/MASTER.md)

## Direction

**Pro Max Studio** — grounded in `ui-ux-pro-max` (`Dark Mode (OLED)` + `Music Creation & Beat Maker`), built for low-light church sanctuaries and dense desktop/mobile studio control. Deep midnight slate canvas (`#090d16`), `#111827` cards, `#192234` nested modules, crisp `1px` borders, zero gradients/blur/emoji, sentence-case UI labels, Studio Violet (`#7c3aed` / `#a78bfa`) interactive focus, and Waveform Green (`#22c55e`) live audio/MIDI/step-sequencer signal, plus an accessible **Light Studio** (`ivory`) theme.

## Color Tokens

Defined in `01-PWA-Web-App/index.html` inside `<style id="sk-studio-ui">` under `html[data-ui="studio"]` (bridged to legacy `--bg-*` / `--gold-*` / `--emerald` variables).

| Role | Pro Max Studio Dark (`gold`, default) | Light Studio (`ivory`) | Usage |
|---|---|---|---|
| Canvas (`--bg`) | `#090d16` | `#f4f6fa` | Page background, input fill, piano keywell |
| Surface (`--surface`) | `#111827` | `#ffffff` | Sticky topbar, primary cards, ribbons, modals |
| Surface 2 (`--surface-2`) | `#192234` | `#eef2f7` | Nested modules, mixer channels, secondary buttons |
| Surface 3 (`--surface-3`) | `#233049` | `#e2e8f0` | Interactive hover state |
| Border (`--border`) | `rgba(255,255,255,0.09)` | `#d8e0ea` | `1px` card, button, and input borders |
| Strong Border (`--border-strong`) | `rgba(255,255,255,0.17)` | `#cbd5e1` | Hover borders, active FX modules, dropdowns |
| Text (`--text`) | `#f8fafc` | `#0f172a` | Primary labels, headings, values |
| Muted Text (`--text-muted`) | `#94a3b8` | `#475569` | Subtitles, slider labels, secondary metadata |
| Primary Accent (`--accent`) | `#7c3aed` | `#6d28d9` | Primary CTA, active keys, active pad/scene borders |
| Bright Accent (`--accent-bright`) | `#a78bfa` | `#6d28d9` | Text/icons on `--accent-soft` surfaces, range thumbs |
| Accent Ink (`--accent-ink`) | `#ffffff` | `#ffffff` | Text on solid `--accent` buttons |
| Signal (`--signal`) | `#22c55e` | `#166534` | Live MIDI/audio status, active Live Monitor, active FX ON, beat sequencer steps |
| Danger (`--danger`) | `#ef4444` | `#dc2626` | Recording state, panic / all-notes-off |

### Theme Map

All seven `data-theme` IDs remain supported:
- `gold` — **Pro Max Studio (Violet & Green)** (default `#7c3aed` + `#22c55e`)
- `modern` — **Electric Blue** (`#3b82f6`)
- `worship` — **Royal Indigo** (`#6366f1`)
- `black` — **OLED Pitch Black** (`#000000` canvas, `#7c3aed` accent)
- `emerald` — **Studio Emerald** (`#10b981`)
- `midnight` — **Midnight Navy** (`#060a14` canvas, `#2563eb` accent)
- `ivory` — **Light Studio** (`#f4f6fa` canvas, `#ffffff` cards, `#6d28d9` accent, `#166534` signal)

## Typography

- **UI Sans (`--font-sans`):** `-apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, "Helvetica Neue", Arial, sans-serif` — zero external Google Fonts requests, offline-first.
- **Monospace (`--font-mono`):** `ui-monospace, SFMono-Regular, Menlo, Consolas, "Liberation Mono", monospace` with `font-variant-numeric: tabular-nums` for BPM, latency, voice count, chord badges, and mixer readouts.
- **Scale & Weight:** Base `14px` (`1.45` line-height), topbar title `15px / 700` (`-0.02em`), modal titles `16px / 700` (`-0.015em`), card titles `14px / 600` (sentence case), control labels `13px / 500`, secondary metadata `12px`.
- **Font Presets (`data-font`):** `editorial` & `modern` map to system sans; `classic` maps to system serif; `rounded` maps to `ui-rounded`; `mono` maps to system monospace.

## Spacing & Responsive Layout

- **Density 8/10 scale:** `4px`, `6px`, `8px`, `12px`, `14px`, `16px`, `24px`.
- **Breakpoints:**
  - **Desktop (`>= 1200px`):** `1520px` max-width container, 2-col (or optional 4-col compact) workspace grid, 5-channel horizontal mixer strip, sticky `56px` topbar.
  - **Tablet (`768px–1199px`):** Defaults to **All in 1** 2-column `.workspace` grid with the `#view-mode-bar` segmented switcher (`All in 1 | Keys | Pads | Beats | Mix & FX | Studio`) so iPad users can view everything or toggle into any single full-width focused view.
  - **Mobile (`<= 767px`) & Small Phone (`<= 375px`):** Defaults to full-view **Tabs** mode (`data-view-mode="tabs"`, starting on `Keys`) with a 5-tab fixed bottom navigation bar (`Keys | Pads | Beats | Mix/FX | Studio`, `48px` touch targets + `env(safe-area-inset-bottom)`) where switching tabs replaces the entire stage view, plus a 1-tap `Tabs | All in 1` toggle in `#view-mode-bar` to view all panels on one scrollable page. Landscape phones (`max-height: 500px`) unstick the topbar so vertical viewport space stays free.

## Motion, Icons & Accessibility

- `150ms` non-layout-shifting hover/active transitions; `#sanctuary-halo` disabled; `@media (prefers-reduced-motion: reduce)` collapses transitions/animations.
- `scroll-padding-top: 72px; scroll-padding-bottom: 84px;` prevents sticky header/bottom nav from obscuring keyboard focus (`WCAG 2.2 AA`).
- Visible `2px` solid `--ring` `:focus-visible` outline (`2px` offset) on all interactive controls; `cursor: pointer` on clickable elements.
- Consistent inline stroke SVG icons (`15px` header, `14px` `.btn-ico-sm` mixer/monitoring controls, `20px` mobile tabs, `stroke-width="1.75"`, `aria-hidden="true"`, wrapped beside `.btn-label` spans so i18n/JS updates never erase icons).
- Mixer routing uses grouped sub-bars (`.mixer-monitor-group` separated from `.mixer-rec-group`) and `.live-mon-active` (`--signal-soft` fill + `--signal` text/border) with synced `aria-pressed` states for 0-delay software monitoring and MIDI Thru pass-through.
- `@media (pointer: coarse)` enforces `>= 44px` primary button height (`40px` `.mini-pill`).
