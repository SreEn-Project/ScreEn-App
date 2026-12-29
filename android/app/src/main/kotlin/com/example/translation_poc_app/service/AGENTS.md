# service

**Parent context:** `../AGENTS.md`
**Generated:** 2026-12-29 · **Updated:** 2026-12-29

## Purpose
The `mediaProjection` foreground service that owns a translation session, plus the ways to start and stop it (consent activity, notification, quick settings tile). Runs without a Flutter engine.

## Key Files
| File | Description |
|------|-------------|
| `TranslatorService.kt` | Owns MediaProjection, `ScreenCapturer`, recognizer, engines, overlay; assembles `TranslationPipeline`; records history |
| `CaptureConsentActivity.kt` | Transparent activity that requests capture consent for the whole display |
| `ServiceNotification.kt` | Silent ongoing notification with open and stop actions (plus capture test in debug builds) |
| `TranslateTileService.kt` | Quick settings on/off tile |
| `TileAction.kt` | Pure decision for a tile tap |
| `TranslatorServiceState.kt` | Process-wide `StateFlow<RunState>` (`STOPPED`, `STARTING`, `RUNNING`, `ERROR`) |

## For AI Agents

### Working In This Directory
- Start only through `CaptureConsentActivity`; the consent token is single use, so the service is `START_NOT_STICKY`.
- Call `startForeground` with the mediaProjection type before `getMediaProjection` (Android 14+).
- One `VirtualDisplay` is created per session and kept.
- State changes go through `TranslatorServiceState`; the bridge and tile observe it.
- Anything created here must be closed in `onDestroy`.
- The overlay is skipped without the draw-over-apps permission; the service still runs.
- Engine choice is in `engineFor` / `usesAi`; see `translate/AGENTS.md`.

### Testing Requirements
- Only `TileActionTest` covers this package on the JVM. Verify start, stop, rotation and system-initiated stop on a device.

### Common Patterns
- Decisions worth testing are pulled into pure functions (`decideTileAction`).

## Dependencies

### Internal
- `capture`, `ocr`, `translate`, `overlay`, `data` (through `AppGraph`); started from `bridge/ServiceHostApiImpl`.

### External
- `MediaProjectionManager`, `LifecycleService`, `TileService`, `NotificationCompat`.

## Manual Notes

Notes under this heading are written by humans and preserved on regeneration.
