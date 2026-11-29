import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../di.dart';

/// 앱을 앞에 띄워 둔 시간을 오늘 학습 시간에 더한다 (AD-23, 시안 "학습 시간 = 앱을 사용한 시간").
/// 앱이 뒤로 가거나 닫힐 때 그동안의 초를 저장한다. 5초 미만은 버린다.
class StudyTimeTracker extends ConsumerStatefulWidget {
  const StudyTimeTracker({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<StudyTimeTracker> createState() => _StudyTimeTrackerState();
}

class _StudyTimeTrackerState extends ConsumerState<StudyTimeTracker> {
  late final AppLifecycleListener _listener;
  DateTime? _since = DateTime.now();

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(
      onResume: () => _since = DateTime.now(),
      onHide: _flush,
      onDetach: _flush,
    );
  }

  void _flush() {
    final since = _since;
    _since = null;
    if (since == null) return;
    final seconds = DateTime.now().difference(since).inSeconds;
    if (seconds < 5) return;
    ref.read(addStudyTimeProvider)(seconds).ignore();
  }

  @override
  void dispose() {
    _flush();
    _listener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
