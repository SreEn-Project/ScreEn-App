# core

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
Code shared by all features: the native bridge, use case contracts, the app's own UI components and label helpers.

## Key Files
| File | Description |
|------|-------------|
| `bridge/bridge_providers.dart` | `keepAlive` providers for the Pigeon host APIs, and `TranslatorEventBus`, a single broadcast subscription to native events |
| `bridge/translator_api.g.dart` | Pigeon output; never edit |
| `domain/use_case.dart` | `UseCase<Result, Params>`, `NoParamsUseCase<Result>`, `StreamUseCase<Result>` |
| `l10n/labels.dart` | `EnumLabels` extension on `AppLocalizations` and icon helpers for settings enums |
| `l10n/korean.dart` | Korean particle helpers (`objectParticle`, `directionParticle`) |

## Subdirectories
| Directory | Purpose |
|-----------|---------|
| `bridge/` | Generated Pigeon code and its providers, used from feature data layers |
| `domain/` | Pure Dart contracts |
| `l10n/` | Enum and grammar helpers for UI text (the ARB files are in `../l10n/`) |
| `ui/` | Shared widgets (see `ui/AGENTS.md`) |

## For AI Agents

### Working In This Directory
- `bridge/` is for data sources and `di.dart` only; presentation must not import it.
- The native event channel allows one listener. Listen through `translatorEventBusProvider`, and read current values from a repository query instead of waiting for an event.
- Not every host API has a provider here: `ContactHostApi` is constructed in `features/contact/di.dart` and `SpeechHostApi` defaults inside `SpeechNativeDataSource`.
- `labels.dart` imports the settings domain enums (its header comment still says "Pigeon enums").

### Testing Requirements
- `test/architecture_test.dart` requires `domain/` to stay pure Dart.
- Override the host API providers, or a feature's repository provider, to run without native code.
- Regenerate `bridge_providers.g.dart` with `dart run build_runner build -d`; regenerate the Pigeon file as described in `../../pigeons/AGENTS.md`.

### Common Patterns
- A new host API gets a `@Riverpod(keepAlive: true)` provider in `bridge_providers.dart`.
- Use cases are `final class ... implements` one of the three contracts; inputs beyond one value go in a `...Params` class.

## Dependencies

### Internal
- `../features/settings/domain/` (labels)
- `../../pigeons/translator_api.dart` (source of the bridge)

### External
- `riverpod_annotation`, `material_symbols_icons`

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
