const String kAppVersion = '1.0.0';
const String kContactEmail = 'goucem.meriemmalak.001@gmail.com';

String _two(int n) => n.toString().padLeft(2, '0');
String fmtDateTime(DateTime d) => '${_two(d.day)}/${_two(d.month)} ${_two(d.hour)}:${_two(d.minute)}';
String fmtDate(DateTime d) => '${_two(d.day)}/${_two(d.month)}/${d.year}';

String _group(int units) {
  final s = units.toString();
  final b = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
    b.write(s[i]);
  }
  return b.toString();
}

String _trim(double v) {
  var s = v.toStringAsFixed(2);
  if (s.contains('.')) s = s.replaceFirst(RegExp(r'\.?0+$'), '');
  return s;
}

/// Amounts are stored as integer hundredths ("cents").
String fmtMoney(int cents, String symbol, {bool compact = false}) {
  final neg = cents < 0;
  final a = cents.abs();
  String body;
  if (compact && a >= 100 * 1000000000) {
    body = '${_trim(a / 1e11)}B';
  } else if (compact && a >= 100 * 1000000) {
    body = '${_trim(a / 1e8)}M';
  } else if (compact && a >= 100 * 10000) {
    body = '${_trim(a / 1e5)}K';
  } else {
    final frac = a % 100;
    body = _group(a ~/ 100) + (frac == 0 ? '' : '.${_two(frac)}');
  }
  final prefix = symbol.length == 1 && !RegExp(r'\p{L}', unicode: true).hasMatch(symbol);
  final sign = neg ? '\u2212' : '';
  return prefix ? '$sign$symbol$body' : '$sign$body $symbol';
}

String plainAmount(int cents) {
  final frac = cents % 100;
  return '${cents ~/ 100}${frac == 0 ? '' : '.${_two(frac)}'}';
}

int? parseAmount(String raw, {bool allowZero = false}) {
  const arabic = '\u0660\u0661\u0662\u0663\u0664\u0665\u0666\u0667\u0668\u0669';
  var t = raw.trim().replaceAll(' ', '').replaceAll(',', '.').replaceAll('\u066B', '.');
  for (var i = 0; i < 10; i++) {
    t = t.replaceAll(arabic[i], '$i');
  }
  if (t.isEmpty) return null;
  final v = double.tryParse(t);
  if (v == null || v.isNaN || v.isInfinite || v < 0 || v > 1e11) return null;
  if (v == 0 && !allowZero) return null;
  return (v * 100).round();
}
