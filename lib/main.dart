import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  LicenseRegistry.addLicense(_wordListLicense);
  runApp(const ProviderScope(child: App()));
}

/// 오인식 보정용 영어 단어 목록의 출처 (#235, CC BY-SA 4.0 표기 의무).
Stream<LicenseEntry> _wordListLicense() async* {
  yield const LicenseEntryWithLineBreaks(
    ['English word list (Wiktionary, NGSL)'],
    'Words and counts selected from Wiktionary glosses and examples '
    '(Wiktionary contributors, via Wiktextract / kaikki.org) and from the '
    'NGSL, NAWL, TSL and BSL word lists by Browne, Culligan & Phillips '
    '(newgeneralservicelist.com). Changes: words extracted and counted.\n\n'
    'Licensed under CC BY-SA 4.0: '
    'https://creativecommons.org/licenses/by-sa/4.0/',
  );
}
