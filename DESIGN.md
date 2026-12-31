# FiliDesk design system

The interface is built from one design system, shared by desktop and mobile
in light and dark mode. It lives in `flutter/lib/design/filidesk_design.dart`
(`FDColors`, `FDType`, `FDTheme`, and the `FD*`/`Glass*` components);
`MyTheme` in `flutter/lib/common.dart` delegates to the same tokens so older
call sites stay consistent.

## Principles

- **Two layers.** Content — devices, IDs, settings — sits on opaque, quiet
  surfaces. Controls and navigation (tab bar, toolbars, floating buttons,
  sheets) float above it on translucent "glass" surfaces with backdrop blur.
- **One accent per screen.** Chrome is neutral label-grey on system
  backgrounds. Colour marks the primary action (connect), live state
  (green), warnings (orange), and destructive actions (red) — never
  decoration.
- **Concentric geometry.** Corner radii step down as elements nest:
  sheet 38 → grouped card 26 → inner media 18 → field 16. Buttons, chips,
  search fields, and the tab bar are capsules.
- **Type carries hierarchy.** System typeface on every platform (SF Pro,
  Segoe UI, Roboto), large titles, tight tracking at display sizes, and
  tabular figures for IDs and passwords so digits do not jitter.
- **Physical motion.** Presses compress slightly, the tab indicator slides,
  transitions use a spring-like curve, and all of it honours the system
  Reduce Motion setting.

## Colour tokens

| Token | Light | Dark | Use |
|---|---|---|---|
| accent | `#0071E3` | `#2997FF` | primary action |
| background | `#F5F5F7` | `#000000` | grouped canvas |
| card | `#FFFFFF` | `#1C1C1E` | grouped lists, dialogs |
| cardElevated | `#FFFFFF` | `#2C2C2E` | menus, popovers |
| label | `#1D1D1F` | `#F5F5F7` | primary text |
| secondaryLabel | `#6E6E73` | `#98989F` | secondary text |
| tertiaryLabel | `#7A7A80` | `#8E8E93` | hints, disabled |
| separator | `rgba(60,60,67,.14)` | `rgba(84,84,88,.36)` | hairlines |
| fill | `rgba(120,120,128,.12)` | `rgba(120,120,128,.24)` | control backgrounds |
| green | `#30D158` | `#30D158` | live / online |
| red | `#FF3B30` | `#FF453A` | destructive only |
| orange | `#FF9F0A` | `#FF9F0A` | warnings |

## Type scale

largeTitle 34/41 w700 · title1 28 · title2 22 · title3 20 w600 ·
headline 17 w600 · body 17 (15 on desktop) · callout 16 · subhead 15 ·
footnote 13 · caption 12. Tracking tightens as size grows.

## Icon

The mark is an F formed by two cables ("fili") leaving a spine; the top
cable ends in a node — the remote machine — rendered as frosted glass over a
deep blue field. It stays legible at 16 px. Geometry source:
`tools/filidesk/make_icon.py`; regenerate every platform size with
`tools/filidesk/install_icons.py`.

## Rules for new screens

1. Glass only on the functional layer, never on cards, lists, or media.
2. One accent action per screen; keep chrome monochrome.
3. No gradients in the content layer (the icon field is the exception).
4. Compose from `FDColors` / `FDType` / the shared components. If a value
   is not in the system, add it here and to `filidesk_design.dart` first.
5. Touch targets at least 44 pt. Page margins: 20 on mobile, 28–32 on
   desktop.
6. Check both themes and larger text sizes before merging.
