int _i(dynamic v) => (v as num).toInt();

class IncomeEntry {
  IncomeEntry({required this.id, required this.amount, required this.note, required this.ts, required this.extra});
  final String id;
  final int amount;
  final String note;
  final DateTime ts;
  final bool extra;
  Map<String, dynamic> toJson() => {'id': id, 'a': amount, 'n': note, 't': ts.toIso8601String(), 'x': extra};
  factory IncomeEntry.fromJson(Map<String, dynamic> j) => IncomeEntry(
      id: j['id'] as String, amount: _i(j['a']), note: (j['n'] as String?) ?? '', ts: DateTime.parse(j['t'] as String), extra: (j['x'] as bool?) ?? false);
}

class Category {
  Category({required this.id, required this.name, required this.budget, required this.icon});
  final String id;
  String name;
  int budget;
  int icon;
  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'b': budget, 'i': icon};
  factory Category.fromJson(Map<String, dynamic> j) =>
      Category(id: j['id'] as String, name: j['n'] as String, budget: _i(j['b']), icon: _i(j['i']));
}

class Txn {
  Txn({required this.id, required this.cat, required this.amount, required this.note, required this.ts});
  final String id;
  final String cat;
  final int amount;
  final String note;
  final DateTime ts;
  Map<String, dynamic> toJson() => {'id': id, 'c': cat, 'a': amount, 'n': note, 't': ts.toIso8601String()};
  factory Txn.fromJson(Map<String, dynamic> j) => Txn(
      id: j['id'] as String, cat: j['c'] as String, amount: _i(j['a']), note: (j['n'] as String?) ?? '', ts: DateTime.parse(j['t'] as String));
}

class Target {
  Target({required this.id, required this.name, required this.amount, this.doneAt});
  final String id;
  String name;
  int amount;
  DateTime? doneAt;
  Map<String, dynamic> toJson() => {'id': id, 'n': name, 'a': amount, 'd': doneAt?.toIso8601String()};
  factory Target.fromJson(Map<String, dynamic> j) => Target(
      id: j['id'] as String, name: j['n'] as String, amount: _i(j['a']), doneAt: j['d'] == null ? null : DateTime.parse(j['d'] as String));
}

class MonthCard {
  MonthCard({required this.key, required this.income, required this.spent, required this.saved, required this.breakdown, required this.closedAt});
  final String key;
  final int income, spent, saved;
  final Map<String, int> breakdown;
  final DateTime closedAt;
  Map<String, dynamic> toJson() => {'k': key, 'i': income, 's': spent, 'v': saved, 'b': breakdown, 't': closedAt.toIso8601String()};
  factory MonthCard.fromJson(Map<String, dynamic> j) => MonthCard(
        key: j['k'] as String, income: _i(j['i']), spent: _i(j['s']), saved: _i(j['v']),
        breakdown: (j['b'] as Map<String, dynamic>).map((k, v) => MapEntry(k, _i(v))),
        closedAt: DateTime.parse(j['t'] as String),
      );
}
