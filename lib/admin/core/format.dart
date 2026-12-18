import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

/// Numbers, dates and prices in the panel's language. Prices are always
/// Turkish lira (₺).
class AdminFormat {
  AdminFormat(this.locale);

  /// Languages the number and date library doesn't know (Somali) format
  /// numbers and dates the English way.
  factory AdminFormat.of(BuildContext context) => AdminFormat(
    Intl.verifiedLocale(
          Localizations.localeOf(context).languageCode,
          (l) => NumberFormat.localeExists(l) && DateFormat.localeExists(l),
          onFailure: (_) => 'en',
        ) ??
        'en',
  );

  final String locale;

  String number(num? v) =>
      v == null ? '—' : NumberFormat.decimalPattern(locale).format(v);

  String compact(num? v) =>
      v == null ? '—' : NumberFormat.compact(locale: locale).format(v);

  String percent(num? v) =>
      v == null ? '—' : NumberFormat.percentPattern(locale).format(v);

  String price(num? v) => v == null
      ? '—'
      : NumberFormat.currency(
          locale: locale,
          symbol: '₺',
          name: 'TRY',
          decimalDigits: v == v.roundToDouble() ? 0 : 2,
        ).format(v);

  String date(DateTime? d) =>
      d == null ? '—' : DateFormat.yMMMd(locale).format(d.toLocal());

  String dateTime(DateTime? d) =>
      d == null ? '—' : DateFormat.yMMMd(locale).add_Hm().format(d.toLocal());

  String shortDay(DateTime d) => DateFormat.MMMd(locale).format(d);

  String time(DateTime? d) =>
      d == null ? '—' : DateFormat.Hm(locale).format(d.toLocal());

  /// "5 min ago" style, falling back to the date after a week.
  String ago(
    DateTime? d, {
    required String Function(int) minutes,
    required String Function(int) hours,
    required String Function(int) days,
    required String now,
  }) {
    if (d == null) return '—';
    final diff = DateTime.now().difference(d);
    if (diff.inMinutes < 1) return now;
    if (diff.inHours < 1) return minutes(diff.inMinutes);
    if (diff.inDays < 1) return hours(diff.inHours);
    if (diff.inDays < 7) return days(diff.inDays);
    return date(d);
  }
}

/// A Firestore timestamp, DateTime, millis or ISO string as a DateTime.
DateTime? asDate(Object? raw) => switch (raw) {
  Timestamp t => t.toDate(),
  DateTime d => d,
  num n => DateTime.fromMillisecondsSinceEpoch(n.toInt()),
  String s => DateTime.tryParse(s),
  _ => null,
};

/// `yyyy-MM-dd` in Istanbul time, the id of a statsDaily document.
String dayKey(DateTime d) {
  final ist = d.toUtc().add(const Duration(hours: 3));
  return '${ist.year.toString().padLeft(4, '0')}-'
      '${ist.month.toString().padLeft(2, '0')}-'
      '${ist.day.toString().padLeft(2, '0')}';
}

/// Reads `a.b.c` from nested maps.
Object? pathGet(Map<String, dynamic> m, String path) {
  Object? cur = m;
  for (final k in path.split('.')) {
    if (cur is Map) {
      cur = cur[k];
    } else {
      return null;
    }
  }
  return cur;
}

/// Writes `a.b.c` into nested maps, creating them as needed.
void pathSet(Map<String, dynamic> m, String path, Object? value) {
  final keys = path.split('.');
  var cur = m;
  for (final k in keys.take(keys.length - 1)) {
    final next = cur[k];
    if (next is Map<String, dynamic>) {
      cur = next;
    } else {
      final created = <String, dynamic>{
        ...?(next as Map?)?.cast<String, dynamic>(),
      };
      cur[k] = created;
      cur = created;
    }
  }
  cur[keys.last] = value;
}

/// A web-address-safe id: "Ramazan İndirimi 2027" → "ramazan-indirimi-2027".
String slugify(String s) {
  const map = {
    'ç': 'c',
    'ğ': 'g',
    'ı': 'i',
    'İ': 'i',
    'ö': 'o',
    'ş': 's',
    'ü': 'u',
    'Ç': 'c',
    'Ğ': 'g',
    'Ö': 'o',
    'Ş': 's',
    'Ü': 'u',
  };
  final b = StringBuffer();
  for (final ch in s.trim().split('')) {
    b.write(map[ch] ?? ch.toLowerCase());
  }
  return b
      .toString()
      .replaceAll(RegExp(r'[^a-z0-9]+'), '-')
      .replaceAll(RegExp(r'^-+|-+$'), '');
}
