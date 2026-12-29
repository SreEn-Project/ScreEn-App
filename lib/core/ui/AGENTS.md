# ui

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
The app's own component set (D-015), used by screens in place of Material widgets. Import it through the barrel `ui.dart`.

## Key Files
| File | Description |
|------|-------------|
| `ui.dart` | Barrel that exports every component |
| `app_page.dart`, `app_header.dart` | `AppPage`, `AppSection`, `AppHeader` |
| `app_bottom_nav.dart` | `AppBottomNav` with the raised center action |
| `app_button.dart`, `app_pill_button.dart`, `app_icon_button.dart`, `app_more_link.dart` | Buttons and links |
| `app_card.dart`, `app_section.dart` | `AppCard`, `FlatScope`, `AppSectionBand`, `AppTileGroup`, `AppTileSliver`, `AppPastelCard` |
| `app_list_tile.dart`, `app_setting_row.dart` | `AppListTile`, `AppDivider`, `AppSettingRow`, `AppRowSection` |
| `app_inputs.dart`, `app_field_group.dart`, `app_form.dart` | Text and search fields, `AppSlider`, `AppProgressBar`, field grouping, form label and bottom bar |
| `app_switch.dart`, `app_segmented.dart`, `app_choice_bar.dart`, `app_check_dot.dart`, `app_wheel.dart` | Selection controls, `AppChip` |
| `app_confirm_sheet.dart`, `app_sheet_parts.dart` | `showAppConfirm`, `showAppDialog`, sheet title and choice lists |
| `app_menu.dart`, `app_popup_menu.dart` | `showAppMenu`, `AppPopupMenu` |
| `app_toast.dart`, `app_notice.dart` | `AppToast`, `AppNotice`, `AppMessageKind` |
| `app_loading.dart`, `app_empty_state.dart`, `app_centered.dart` | Spinner, skeleton, progress ring, empty state |
| `app_badge.dart`, `icon_badge.dart`, `section_label.dart`, `section_title.dart`, `accent_title.dart` | Badges, tags and headings |
| `app_image_strip.dart`, `app_ad_slot.dart`, `app_scroll_bar.dart` | Image strip, ad placeholder slot, scroll bar |
| `pressable.dart`, `game_effects.dart` | `Pressable`; `ShakeEffect`, `PopEffect`, `BurstLayer` for study games |

## For AI Agents

### Working In This Directory
- Check the list above and the component table in `../../../docs/design.md` before adding a widget. A new one goes in its own file, is exported from `ui.dart` and gets a row in that table.
- Take colors from `Theme.of(context).colorScheme` and `context.tokens`, sizes from `AppTokens` and `AppType`.
- Components stay feature-agnostic: they receive values and callbacks, and do not read feature providers.
- The native overlay has a parallel set (`overlay/OverlayComponents.kt`); keep shared shapes such as the press effect consistent.

### Testing Requirements
- Widget tests are in `test/core/ui/` and `test/core/app_text_field_test.dart`.
- For visual changes, run the screenshot test (see `../../../test/AGENTS.md`).

### Common Patterns
- `App...` prefix for components; tappable surfaces are built on `Pressable` (no ripple).

## Dependencies

### Internal
- `../../app/theme/` for colors, tokens and type

### External
- Flutter widgets and icon packages

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
