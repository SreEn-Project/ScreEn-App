# app

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Application composition: the root widget, routing, the bottom-tab frame and the theme.

## Key Files
| File | Description |
|------|-------------|
| `app.dart` | `App`: waits for `startLocationProvider`, builds `MaterialApp.router`, forwards the theme choice to native, wraps in `StudyTimeTracker`; unsupported device languages fall back to Korean |
| `router.dart` | `AppRoutes` path constants and builders, `startLocation` (onboarding or home), `router` provider, `createRouter()` |
| `app_shell.dart` | `AppShell`: tabs home / vocabulary / study record / settings, center translate button with run/stop and settings bubbles, hosts `AiDownloadPromptHost` |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `theme/` | `app_theme.dart` (`AppTheme.light`/`dark`), `app_colors.dart`, `app_pastel.dart` (6 pastels), `app_tokens.dart` (`context.tokens` ThemeExtension), `app_type.dart` (text sizes), `theme_mode_provider.dart` |

## For AI Agents

### Working In This Directory
- Add a path to `AppRoutes` and a `GoRoute` in `createRouter`; use the `...Path(id)` helpers for parameterized paths.
- Screens inside the vocabulary tab that must cover the tab bar set `parentNavigatorKey: rootKey`. Bottom sheets opened above tabs use `useRootNavigator: true` (D-071).
- Learning routes take comma-joined wordbook ids in `:id` and an optional `?n=` limit (`_selection`).
- The history tab (`AppRoutes.history`) shows `StudyRecordScreen`; the translation log `HistoryScreen` is at `AppRoutes.translations`.
- Design values come from `theme/`; see `../../docs/design.md` for the meaning of each token and `AppType` name.
- The theme choice is stored in `shared_preferences` (default light) and pushed to native so the overlay matches.

### Testing Requirements
- `test/widget_test.dart` walks the first-run flow through `App`.
- `test/app/theme_mode_test.dart` and `test/app/native_theme_test.dart` cover theme handling.
- Tests and screenshots open a specific screen with `createRouter(initialLocation: ...)`.
- `router.g.dart` is generated: `dart run build_runner build -d`.

### Common Patterns
- `AppShell` checks `permissionViewModelProvider` before starting the service and pushes the permission screen when something is missing; it does not block while permissions are still loading.
- Unread or unwritable preferences are swallowed and the default is used.

## Dependencies

### Internal
- `../core/ui/` (`AppBottomNav`, `Pressable`), `../l10n/`
- `../features/*/presentation/` screens; `features/settings/di.dart`; `home`, `permission` view models; `study_goal` tracker widget

### External
- `go_router`, `flutter_riverpod`, `riverpod_annotation`, `shared_preferences`, `lucide_icons_flutter`

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
