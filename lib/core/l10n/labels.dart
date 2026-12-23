import 'package:flutter/widgets.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../features/settings/domain/entities/translator_settings.dart';
import '../../l10n/app_localizations.dart';

/// Pigeon 열거형 → 화면 문구 · 아이콘. 여러 화면에서 같은 이름을 쓰도록 한곳에 둔다.
extension EnumLabels on AppLocalizations {
  String aiToneName(AiTone tone) => switch (tone) {
    AiTone.standard => aiToneStandard,
    AiTone.formal => aiToneFormal,
    AiTone.informal => aiToneInformal,
  };

  String captureModeName(CaptureMode mode) => switch (mode) {
    CaptureMode.fullScreen => captureModeFull,
    CaptureMode.dragRegion => captureModeRegion,
    CaptureMode.fixedRegion => captureModeFixed,
  };

  String displayModeName(DisplayMode mode) => switch (mode) {
    DisplayMode.list => displayModeList,
    DisplayMode.paragraph => displayModeParagraph,
    DisplayMode.overlay => displayModeOverlay,
  };
}

IconData captureModeIcon(CaptureMode mode) => switch (mode) {
  CaptureMode.fullScreen => Symbols.fullscreen_rounded,
  CaptureMode.dragRegion => Symbols.crop_rounded,
  CaptureMode.fixedRegion => Symbols.push_pin_rounded,
};
