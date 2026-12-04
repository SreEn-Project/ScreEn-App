import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../app/theme/app_tokens.dart';
import '../../../../core/ui/ui.dart';
import '../../../../l10n/app_localizations.dart';

/// 그 해에서 기록이 있는 달(1~12).
typedef RecordedMonths = Future<Set<int>> Function(int year);

/// 과거 제한이 없는 달력의 첫 해 · 앞날을 고를 수 있는 달력이 보여 주는 햇수.
const _firstYear = 2000;
const _yearsAhead = 10;

/// 달력 제목을 눌러 연 · 월을 빠르게 고르는 가운데 창.
/// 연도 휠과 월 휠을 굴려 고른다. 확인하면 그 달 1일, 취소하면 null.
/// [enabled]가 false인 달은 흐리게 보이고, 거기서 멈추면 가장 가까운 고를 수 있는 달로 간다.
/// 고를 수 있는 달이 없는 해는 휠에 없다.
/// [recorded]가 있으면 기록이 있는 달은 민트색, 없는 달은 흐리게 보인다.
Future<DateTime?> showYearMonthPicker(
  BuildContext context, {
  required DateTime initial,
  bool Function(DateTime month)? enabled,
  RecordedMonths? recorded,
}) => showAppDialog<DateTime>(
  context,
  barrierLabel: AppLocalizations.of(context).vocabCancel,
  builder: (_) => _YearMonthDialog(
    initial: DateTime(initial.year, initial.month),
    enabled: enabled ?? (_) => true,
    recorded: recorded,
  ),
);

class _YearMonthDialog extends StatefulWidget {
  const _YearMonthDialog({
    required this.initial,
    required this.enabled,
    required this.recorded,
  });

  final DateTime initial;
  final bool Function(DateTime month) enabled;
  final RecordedMonths? recorded;

  @override
  State<_YearMonthDialog> createState() => _YearMonthDialogState();
}

class _YearMonthDialogState extends State<_YearMonthDialog> {
  late final List<int> _years;
  late int _yearIndex;
  late int _monthIndex;
  late final FixedExtentScrollController _yearController;
  late final FixedExtentScrollController _monthController;

  /// 해 → 기록이 있는 달. 읽는 중이면 값이 아직 없다.
  final _records = <int, Set<int>>{};
  final _requested = <int>{};

  int get _year => _years[_yearIndex];

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    final last = DateTime.now().year + _yearsAhead;
    final years = [
      for (var y = _firstYear; y <= last; y++)
        if (_months(y).any(widget.enabled)) y,
    ];
    _years = years.isEmpty ? [initial.year] : years;
    _yearIndex = 0;
    for (var i = 1; i < _years.length; i++) {
      if ((_years[i] - initial.year).abs() <
          (_years[_yearIndex] - initial.year).abs()) {
        _yearIndex = i;
      }
    }
    _monthIndex = _nearest(_year, initial.month).month - 1;
    _yearController = FixedExtentScrollController(initialItem: _yearIndex);
    _monthController = FixedExtentScrollController(initialItem: _monthIndex);
    _loadRecords();
  }

  @override
  void dispose() {
    _yearController.dispose();
    _monthController.dispose();
    super.dispose();
  }

  static Iterable<DateTime> _months(int year) => [
    for (var m = 1; m <= 12; m++) DateTime(year, m),
  ];

  /// [year]에서 [month]에 가장 가까운 고를 수 있는 달.
  DateTime _nearest(int year, int month) {
    for (var d = 0; d < 12; d++) {
      for (final m in [month - d, month + d]) {
        if (m >= 1 && m <= 12 && widget.enabled(DateTime(year, m))) {
          return DateTime(year, m);
        }
      }
    }
    return DateTime(year, month);
  }

  Future<void> _loadRecords() async {
    final read = widget.recorded;
    final year = _year;
    if (read == null || !_requested.add(year)) return;
    final months = await read(year);
    if (mounted) setState(() => _records[year] = months);
  }

  /// 휠이 멈추면: 그 해의 기록을 읽고, 못 고르는 달이면 가까운 달로 옮긴다.
  bool _settled(ScrollEndNotification _) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _loadRecords();
      final target = _nearest(_year, _monthIndex + 1).month - 1;
      if (target == _monthIndex ||
          _monthController.position.isScrollingNotifier.value) {
        return;
      }
      _monthController.animateToItem(
        target,
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
      );
    });
    // 알림만으로는 새 프레임이 예약되지 않는다.
    WidgetsBinding.instance.scheduleFrame();
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final tokens = context.tokens;
    final mint = tokens.pastel(AppPastel.mint);
    final locale = Localizations.localeOf(context).toString();
    final records = _records[_year];

    Color? monthTint(int i) {
      if (!widget.enabled(DateTime(_year, i + 1))) {
        return tokens.mute.withValues(alpha: 0.4);
      }
      if (records == null) return null;
      if (records.contains(i + 1)) return mint.text;
      // 고른 달은 기록이 없어도 또렷하게 보인다.
      return i == _monthIndex ? null : tokens.mute;
    }

    return AppDialogFrame(
      title: l10n.recordPickMonth,
      cancelLabel: l10n.vocabCancel,
      confirmLabel: l10n.settingsSheetConfirm,
      onCancel: () => Navigator.of(context).pop(),
      // 휠이 아직 구르는 중에 눌러도 못 고르는 달은 나가지 않는다.
      onConfirm: () =>
          Navigator.of(context).pop(_nearest(_year, _monthIndex + 1)),
      child: NotificationListener<ScrollEndNotification>(
        onNotification: _settled,
        child: AppWheelRow(
          wheels: [
            AppWheel(
              key: const ValueKey('yearWheel'),
              controller: _yearController,
              count: _years.length,
              selected: _yearIndex,
              semanticLabel: l10n.recordYearWheel,
              label: (i) => DateFormat.y(locale).format(DateTime(_years[i])),
              onChanged: (i) => setState(() => _yearIndex = i),
            ),
            AppWheel(
              key: const ValueKey('monthWheel'),
              controller: _monthController,
              count: 12,
              selected: _monthIndex,
              semanticLabel: l10n.recordMonthWheel,
              label: (i) =>
                  DateFormat.MMM(locale).format(DateTime(_year, i + 1)),
              tint: monthTint,
              onChanged: (i) => setState(() => _monthIndex = i),
            ),
          ],
        ),
      ),
    );
  }
}
