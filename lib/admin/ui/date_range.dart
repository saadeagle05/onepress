import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../core/admin_data.dart';
import '../core/format.dart';
import 'table.dart';

/// Preset ranges (7, 30, 90 days) and a custom one.
class DateRangeButton extends StatelessWidget {
  const DateRangeButton({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final DayRange value;
  final ValueChanged<DayRange> onChanged;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final fmt = AdminFormat.of(context);
    final presets = {
      7: l.admLast7Days,
      30: l.admLast30Days,
      90: l.admLast90Days,
    };
    final now = DateRange.today;
    final preset = presets.keys
        .where((d) => value == DayRange.last(d) && value.to == now)
        .firstOrNull;
    return FilterDropdown<int>(
      label: preset == null
          ? '${fmt.date(value.from)} – ${fmt.date(value.to)}'
          : presets[preset]!,
      value: preset ?? -1,
      options: [
        for (final e in presets.entries) (e.key, e.value),
        (
          -1,
          preset == null
              ? '${fmt.date(value.from)} – ${fmt.date(value.to)}'
              : l.admCustomRange,
        ),
      ],
      onChanged: (v) async {
        if (v != null && v > 0) {
          onChanged(DayRange.last(v));
          return;
        }
        final picked = await showDateRangePicker(
          context: context,
          firstDate: DateTime(2025),
          lastDate: now,
          initialDateRange: DateTimeRange(start: value.from, end: value.to),
        );
        if (picked != null) onChanged(DayRange(picked.start, picked.end));
      },
    );
  }
}

abstract final class DateRange {
  static DateTime get today {
    final n = DateTime.now();
    return DateTime(n.year, n.month, n.day);
  }
}
