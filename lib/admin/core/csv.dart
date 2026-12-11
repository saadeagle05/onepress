import 'dart:convert';
import 'dart:typed_data';

/// CSV reading and writing (RFC 4180: commas, quotes doubled, line breaks
/// inside quotes). Files are UTF-8 with a byte-order mark so Excel shows
/// Turkish and Arabic letters correctly.
abstract final class Csv {
  static String _cell(Object? v) {
    final s = v == null ? '' : '$v';
    // A leading =, +, - or @ would run as a formula in Excel.
    final safe = RegExp(r'^[=+\-@]').hasMatch(s) && double.tryParse(s) == null
        ? "'$s"
        : s;
    return safe.contains(RegExp(r'[",\r\n]'))
        ? '"${safe.replaceAll('"', '""')}"'
        : safe;
  }

  static String encode(List<List<Object?>> rows) =>
      rows.map((r) => r.map(_cell).join(',')).join('\r\n');

  static Uint8List encodeBytes(List<List<Object?>> rows) =>
      Uint8List.fromList([0xEF, 0xBB, 0xBF, ...utf8.encode(encode(rows))]);

  static List<List<String>> decode(String text) {
    if (text.startsWith('﻿')) text = text.substring(1);
    // Turkish Excel saves CSV with semicolons: pick the separator the first
    // line uses most.
    final first = text.split('\n').first;
    final sep = ';'.allMatches(first).length > ','.allMatches(first).length
        ? ';'
        : ',';
    final rows = <List<String>>[];
    var row = <String>[];
    final cell = StringBuffer();
    var quoted = false;
    for (var i = 0; i < text.length; i++) {
      final c = text[i];
      if (quoted) {
        if (c == '"') {
          if (i + 1 < text.length && text[i + 1] == '"') {
            cell.write('"');
            i++;
          } else {
            quoted = false;
          }
        } else {
          cell.write(c);
        }
      } else if (c == '"') {
        quoted = true;
      } else if (c == sep) {
        row.add(cell.toString());
        cell.clear();
      } else if (c == '\n' || c == '\r') {
        if (c == '\r' && i + 1 < text.length && text[i + 1] == '\n') i++;
        row.add(cell.toString());
        cell.clear();
        if (row.any((x) => x.isNotEmpty)) rows.add(row);
        row = <String>[];
      } else {
        cell.write(c);
      }
    }
    row.add(cell.toString());
    if (row.any((x) => x.isNotEmpty)) rows.add(row);
    return rows;
  }

  static List<List<String>> decodeBytes(Uint8List bytes) =>
      decode(utf8.decode(bytes, allowMalformed: true));

  /// Rows as maps keyed by the header row.
  static List<Map<String, String>> records(List<List<String>> rows) {
    if (rows.isEmpty) return const [];
    final header = rows.first.map((h) => h.trim()).toList();
    return [
      for (final r in rows.skip(1))
        {
          for (var i = 0; i < header.length; i++)
            header[i]: i < r.length ? r[i].trim() : '',
        },
    ];
  }
}
