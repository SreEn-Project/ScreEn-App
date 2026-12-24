import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app/app.dart';

void main() {
  LicenseRegistry.addLicense(_wordListLicense);
  LicenseRegistry.addLicense(_builtInWordbookLicense);
  LicenseRegistry.addLicense(_paddleOcrLicense);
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

/// 기본 제공 단어장의 출처 (#209, CC BY-SA 4.0 표기 의무).
Stream<LicenseEntry> _builtInWordbookLicense() async* {
  yield const LicenseEntryWithLineBreaks(
    [
      'Built-in wordbooks (Wiktionary, NGSL, JLPT Resources, CC-CEDICT, wordfreq)',
    ],
    'Pronunciations and example sentences are from Wiktionary (Wiktionary '
    'contributors, via Wiktextract / kaikki.org). English word selection and '
    'order are from the NGSL, NGSL-Spoken, TSL, BSL and NAWL word lists by Browne, '
    'Culligan & Phillips (newgeneralservicelist.com). Japanese '
    'words and readings are based on the JLPT Resources lists by Jonathan '
    'Waller (http://www.tanos.co.uk/jlpt/, CC BY); they are not an official '
    'JLPT list. Chinese pinyin and simplified forms use CC-CEDICT, and '
    'the word order of the other languages is from wordfreq by Robyn Speer '
    '(both CC BY-SA 4.0). Changes: words matched '
    'and filtered, Korean meanings written for this app.\n\n'
    'The wordbook files are licensed under CC BY-SA 4.0: '
    'https://creativecommons.org/licenses/by-sa/4.0/',
  );
}

/// 보조 문자 인식에 쓰는 PaddleOCR 모델과 실행기 (#239).
Stream<LicenseEntry> _paddleOcrLicense() async* {
  yield const LicenseEntryWithLineBreaks(
    ['PaddleOCR (PP-OCRv6, PP-OCRv5 models)'],
    'Copyright (c) PaddlePaddle Authors.\n\n'
    'Licensed under the Apache License, Version 2.0: '
    'https://www.apache.org/licenses/LICENSE-2.0',
  );
  yield const LicenseEntryWithLineBreaks(
    ['ONNX Runtime'],
    'Copyright (c) Microsoft Corporation.\n\n'
    'Licensed under the MIT License: '
    'https://github.com/microsoft/onnxruntime/blob/main/LICENSE',
  );
}
