# JoDesx brand guidelines

## 1. Brand platform

| | |
| --- | --- |
| **Positioning statement** | For international businesses whose operational workload is outgrowing their internal teams, JoDesx is the Jordan-based operations partner that designs, staffs and runs structured remote teams — so the work gets done consistently and visibly, without the client having to manage it. |
| **Brand idea** | Operational support, intelligently connected. |
| **Brand promise** | Clear responsibilities. Structured workflows. Consistent execution. |
| **Personality** | Intelligent, calm, confident, precise, modern, approachable, international, organised, technologically aware. |
| **We are not** | A call centre, a staffing marketplace, a cybersecurity startup, an AI company. |

### Values

1. **Clarity before capacity** — define the work before adding people.
2. **Human judgment, supported by structure** — people decide; process makes good decisions repeatable.
3. **Transparency by default** — volumes, quality and open issues are visible to the client.
4. **Say what is true** — no inflated claims, no commitments we cannot staff.

### Messaging hierarchy

1. **What we do** — build and run operational teams in four areas, remote or on-site at our offices in Jordan.
2. **How we do it** — written scope, documented procedures, quality review, reporting.
3. **Why it matters** — operations stop competing with the work that moves the business forward.
4. **Proof** — shown, not claimed: workflows, checkpoints, responsibilities, honest FAQs.

## 2. The logo

### Concept — the Signal Mark

The symbol joins a **J** and a **D** around a single square:

- **J (Signal Cyan)** — the connection to the client; the stroke that brings work in.
- **D (white / navy)** — the structure JoDesx builds around that work.
- **The unit (Digital Violet)** — the operation itself, held inside the structure: defined, contained, visible.

The J and D never touch. The **5-unit channel** between them is the signal path — a deliberate gap that keeps the mark legible at 16px and expresses "connected, not merged".

### Construction (48-unit grid)

| Element | Geometry |
| --- | --- |
| J stem | x 10–16, from cap line y = 5 to y = 31 |
| J hook | Quarter-turn, outer radius 12 / inner radius 6, terminating on the baseline bar y 37–43 |
| D bars | Start at x = 21 (5-unit channel after the J stem), thickness 6 |
| D bowl | Outer radius 19, inner radius 13, centred on y = 24 |
| Signal unit | 6 × 6 square; left edge on the D-bar line (x = 21); centred on the bowl axis (y = 24) |
| Visual bounds | x 4–45, y 5–43 |

Stroke weight is constant (6 units) across J, D bars and bowl. All geometry lives in one place: `scripts/build-brand.mjs`.

### Wordmark

"JoDesx" set in **Instrument Sans SemiBold**, tracking −1.5%, converted to outlines. Capitalisation is always **JoDesx** — never JODESX, Jodesx or JoDesX.

**Two-tone (owner decision, 23 Dec 2026):** "Jo" carries the signal gradient, from the J's colour to the unit's colour (Signal Cyan `#35D6E8` → Digital Violet `#786BFF` on dark; Cyan 700 `#0E8FA0` → Violet `#5B4FE0` on light), left to right across "Jo" only. "Desx" takes the D's flat colour (Soft White on dark, Midnight Navy on light). This is the only gradient in the logo; mono versions stay one ink.

### Lockups

| Lockup | Use | Proportions |
| --- | --- | --- |
| Primary (stacked) | Covers, social headers, square formats | Symbol height = 2.6 × cap height; gap = 0.9 × cap height |
| Horizontal | Website header, documents, email signatures | Symbol height = 1.45 × cap height; gap = 0.42 × symbol height |
| Symbol only | Favicon, avatars, small spaces, decorative sign-off | — |

**Clear space:** at least the width of the J stem (6 grid units, scaled) on all sides; for the horizontal lockup, use the height of the signal unit × 2.
**Minimum size:** horizontal lockup 96px wide on screen; symbol 16px.

### Asset files (`public/brand/`)

| File | Description |
| --- | --- |
| `jodesx-logo-primary-dark.svg` / `-light.svg` | Stacked lockup for dark / light backgrounds |
| `jodesx-logo-horizontal-dark.svg` / `-light.svg` (+ `.png`) | Horizontal lockup |
| `jodesx-logo-mono-white.svg` / `-mono-navy.svg` | Single-colour versions (one ink, including the unit) |
| `jodesx-symbol-dark.svg` / `-light.svg` / `-mono-navy.svg` | Symbol only |
| `jodesx-favicon.svg` | Symbol on a rounded navy tile (also `src/app/icon.svg`, `src/app/apple-icon.png`) |
| `jodesx-social-avatar.svg` / `.png` | 400/800px square avatar |

Regenerate with `npm run brand:build` (SVG) and `node scripts/export-brand-png.cjs` (PNG). Never edit the SVGs by hand.

### Misuse

Do not: recolour the J and D the same cyan; close the channel between J and D; rotate, skew or outline the mark; add effects (glow, shadows, or any gradient other than the "Jo" gradient); place the full-colour mark on mid-tone or busy backgrounds — use a mono version instead; retype the wordmark in another font.

## 3. Colour

| Token | Hex | Role |
| --- | --- | --- |
| Petrol 900 | `#0B3A42` | The one dark field: heroes, main button on light |
| Petrol 950 | `#06262C` | Footer |
| Petrol 600 | `#0B6572` | Accent text and focus ring on light (meets WCAG AA) |
| Marker | `#FFD84A` | The reviewer's highlighter: marks what was checked. Also the main button on petrol and the closing band |
| Paper | `#FFFFFF` | Main background |
| Soft White | `#EDF3F3` | Alternate sections |
| Ink | `#0D1F23` | Text on light and on the marker |
| Ink muted | `#45595D` | Secondary text on light |

**Rules**
- Website palette since 27 Dec 2026 (redesign). The logo keeps its own cyan and violet; no other element on the site uses them. On petrol and in the footer the logo is one ink (white).
- Marker always means “checked” or “act here”. Never use it as a bullet or for decoration.
- No gradients, glows, background grids, pulsing dots, icon tiles, eyebrow labels, or decorative 01/02 numbers. Number only real steps.
- Prefer hairline-ruled lists to boxes. A box is for something you can use (a form, the worked example, the team outline).
- Interactive states: focus is a 2px outline (marker on petrol, petrol on light) with 3px offset; error `#B3263E` on light.
- Every text pairing used on the site passes WCAG 2.2 AA (verified with axe-core).

Tokens: `src/styles/tokens.css`. Surface-aware variables (`--fg`, `--accent`, `--line`…) switch automatically inside `.surface-dark` and `.surface-light`.

## 4. Typography

One family: **Instrument Sans** (variable, OFL-1.1), self-hosted.

- **Display** — weight 600, **width axis 80** (condensed), tight leading (0.98–1.08), tracking −2 to −2.8%. The condensed width is the typographic signature: it reads engineered and precise without needing a second typeface.
- **Titles** — 600, width 92.
- **Body** — 400, width 100, 17px, line-height 1.65, measure ≤ 62–68ch.

Scale (fluid, `clamp`): Display XL 42→86px · Display L 34→62px · Display M 27→42px · Title 19→23px · Lead 17→20px · Body 17px · Small 14px.

Avoid: all-caps labels, accenting a single word in a headline, monospace for labels.

## 5. The worked example (signature)

The site shows the work instead of a picture of it: one message, what the team does with it, and the reviewer's note with one phrase highlighted. One example per service lives in `src/content/examples.ts` and `src/content/ar/examples.ts`. They are written by us, labelled as examples on the page, and never describe a real client, customer or result. Keep exactly one `[[marked]]` phrase per note.

## 6. Motion

| Token | Value | Use |
| --- | --- | --- |
| `--ease-signal` | `cubic-bezier(.22,.8,.24,1)` | Signals, reveals, indicator fills |
| `--ease-out-soft` | `cubic-bezier(.25,.6,.3,1)` | Hover, colour, small UI changes |
| `--dur-fast / base / slow` | 160 / 260 / 480 ms | Hover · panels · detail transitions |

Animations pause off-screen and are replaced by a composed still frame under `prefers-reduced-motion`. The route fade runs only on client-side navigation (never on first load, which would delay LCP).

## 7. Voice

Precise, understated, plain. Write from the client's side of the table. Specific over impressive. See `CONTENT-STRATEGY.md`.
