# Teryaq brand (shared by every Teryaq product)

Teryaq Maps, Teryaq Market and Teryaq Bank use **one** visual identity. All of it comes from `../logo.png`. Each product changes only its accent; everything else stays the same.

## Logo files

| File | Use |
|---|---|
| `mark.png` | Colour mark (transparent) on light backgrounds |
| `mark_white.png` | White mark on the deep green, or as a faint watermark |
| `logo_full.png` | Mark + «ترياق» + TERYAG + tagline, for splash and about screens |

They were cut from `logo.png` with `python cut_logo.py ../logo.png .`. Never stretch the whole brand sheet into an icon.

## Colours (from the logo)

| Token | Hex | Use |
|---|---|---|
| `forest` | `#0F4C42` | Headers, balance card, the deep brand surface |
| `teal` (primary) | `#107262` | Buttons, links, selected states |
| `emerald` | `#1A9C7E` | Gradient end, positive highlights |
| `leaf` (accent) | `#8CC152` | Small accents only (badges, the leaf dot), never body text |
| `mint` | `#E7F3EE` | Tinted icon tiles, selected nav pill |
| `background` | `#F4F7F5` | App background |
| `surface` | `#FFFFFF` | Cards |
| `ink` | `#0F1F1B` | Main text |
| `muted` | `#5F6F6A` | Secondary text |
| `border` | `#E2E9E5` | Card and input borders |
| `success` | `#0E8A5F` | Money in, done |
| `warning` | `#B4630A` on `#FDF3E1` | Notices |
| `danger` | `#C62828` on `#FDECEC` | Errors, money-out warnings |

**Product accents** (a small touch: the active tab, a chip):
- Bank `#107262`, the brand teal.
- Market `#E08A1E`, a warm orange next to the greens.
- Maps `#1E6FD9`, blue for routes.

## Type and shape

- **Font.** Cairo (bundled; no network). Use 800 for amounts and titles, 700 for headings, 600 for labels and 400 for body. Amounts use tabular figures.
- **Corners.** 12 for inputs, 16 for cards and buttons, 24 for hero cards and sheets.
- **Spacing.** 4 / 8 / 12 / 16 / 24 / 32.
- **Shadows.** Soft only (`0 8 24 rgba(15,76,66,.08)`). Prefer borders.
- **Icons.** Material rounded, inside a 44–52 px mint tile.
- **Money.** The number stays left-to-right, with its sign next to it; «ل.س» is smaller and muted. Money in is `success` with `+`; money out is `ink` with `−`.
