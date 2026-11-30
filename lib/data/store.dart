import 'dart:convert';
import 'dart:ui' show PlatformDispatcher;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'models.dart';

String monthKeyOf(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}';

class Store extends ChangeNotifier {
  Store(this._p);
  final SharedPreferences _p;
  static const _k = 'budgedz_v1';
  static int _n = 0;
  static String _id() => '${DateTime.now().microsecondsSinceEpoch}${_n++}';

  String lang = 'en';
  static const Map<String, String> currencies = {'DZD': 'DA', 'USD': '\$', 'EUR': '€', 'GBP': '£'};
  String currency = 'DZD';
  String get symbol => currencies[currency] ?? 'DA';
  int? rolloverSaved;
  ThemeMode mode = ThemeMode.system;
  String monthKey = monthKeyOf(DateTime.now());
  List<IncomeEntry> income = [];
  List<Category> cats = [];
  List<Txn> txns = [];
  int pool = 0;
  List<Target> targets = [];
  List<Target> archive = [];
  List<MonthCard> history = [];

  void load() {
    final raw = _p.getString(_k);
    if (raw == null) {
      final dl = PlatformDispatcher.instance.locale.languageCode;
      lang = const ['en', 'ar', 'fr'].contains(dl) ? dl : 'en';
      return;
    }
    try {
      final m = jsonDecode(raw) as Map<String, dynamic>;
      List<T> list<T>(String k, T Function(Map<String, dynamic>) f) =>
          ((m[k] as List?) ?? const []).map((e) => f(e as Map<String, dynamic>)).toList();
      lang = (m['lang'] as String?) ?? 'en';
      final c = (m['cur'] as String?) ?? 'DZD';
      currency = currencies.containsKey(c) ? c : (const {'\$': 'USD', '€': 'EUR', '£': 'GBP'}[c] ?? 'DZD');
      mode = ThemeMode.values.firstWhere((x) => x.name == m['mode'], orElse: () => ThemeMode.system);
      monthKey = (m['month'] as String?) ?? monthKey;
      pool = (m['pool'] as num?)?.toInt() ?? 0;
      income = list('income', IncomeEntry.fromJson);
      cats = list('cats', Category.fromJson);
      txns = list('txns', Txn.fromJson);
      targets = list('targets', Target.fromJson);
      archive = list('archive', Target.fromJson);
      history = list('history', MonthCard.fromJson);
    } catch (_) {
      // Corrupted data: keep defaults rather than crash.
    }
    autoRollover();
  }

  Map<String, dynamic> toJson() => {
        'v': 1, 'lang': lang, 'cur': currency, 'mode': mode.name, 'month': monthKey, 'pool': pool,
        'income': income.map((e) => e.toJson()).toList(), 'cats': cats.map((e) => e.toJson()).toList(),
        'txns': txns.map((e) => e.toJson()).toList(), 'targets': targets.map((e) => e.toJson()).toList(),
        'archive': archive.map((e) => e.toJson()).toList(), 'history': history.map((e) => e.toJson()).toList(),
      };

  String exportJson() => const JsonEncoder.withIndent('  ').convert(toJson());

  void _save() {
    _p.setString(_k, jsonEncode(toJson()));
    notifyListeners();
  }

  // ---- derived ----
  int get startedWith => income.fold(0, (a, e) => a + e.amount);
  int get totalBudgeted => cats.fold(0, (a, c) => a + c.budget);
  int get totalSpent => txns.fold(0, (a, t) => a + t.amount);
  int get projectedLeft => startedWith - totalBudgeted;
  int get actualLeft => startedWith - totalSpent;
  bool get isNewMonth => monthKey != monthKeyOf(DateTime.now());
  int spentIn(String catId) => txns.where((t) => t.cat == catId).fold(0, (a, t) => a + t.amount);
  int remaining(Category c) => c.budget - spentIn(c.id);
  List<Txn> txnsOf(String catId) => txns.where((t) => t.cat == catId).toList()..sort((a, b) => b.ts.compareTo(a.ts));

  /// Waterfall: the pool fills targets in priority order.
  Map<String, int> allocations() {
    var left = pool;
    final out = <String, int>{};
    for (final t in targets) {
      final a = left < t.amount ? left : t.amount;
      out[t.id] = a;
      left -= a;
    }
    return out;
  }

  // ---- settings ----
  void setLang(String v) { lang = v; _save(); }
  void setMode(ThemeMode v) { mode = v; _save(); }
  void setCurrency(String v) {
    if (!currencies.containsKey(v)) return;
    currency = v;
    _save();
  }

  // ---- income ----
  void setStarting(int cents, String note) {
    income = [IncomeEntry(id: _id(), amount: cents, note: note, ts: DateTime.now(), extra: false)];
    _save();
  }
  void addExtra(int cents, String note) {
    income.add(IncomeEntry(id: _id(), amount: cents, note: note, ts: DateTime.now(), extra: true));
    _save();
  }

  // ---- categories & expenses ----
  void addCategory(String name, int budget, int icon) {
    cats.add(Category(id: _id(), name: name, budget: budget, icon: icon));
    _save();
  }
  void updateCategory(Category c, String name, int budget, int icon) {
    c.name = name; c.budget = budget; c.icon = icon;
    _save();
  }
  void deleteCategory(String id) {
    cats.removeWhere((c) => c.id == id);
    txns.removeWhere((t) => t.cat == id);
    _save();
  }
  Txn addExpense(String catId, int cents, String note) {
    final t = Txn(id: _id(), cat: catId, amount: cents, note: note, ts: DateTime.now());
    txns.add(t);
    _save();
    return t;
  }
  void removeTxn(String id) { txns.removeWhere((t) => t.id == id); _save(); }
  void restoreTxn(Txn t) {
    if (txns.any((x) => x.id == t.id) || !cats.any((c) => c.id == t.cat)) return;
    txns.add(t);
    _save();
  }

  // ---- savings ----
  void addTarget(String name, int cents) { targets.add(Target(id: _id(), name: name, amount: cents)); _save(); }
  void updateTarget(Target t, String name, int cents) { t.name = name; t.amount = cents; _save(); }
  void deleteTarget(String id) { targets.removeWhere((t) => t.id == id); _save(); }
  void reorder(int oldIndex, int newIndex) {
    if (newIndex > oldIndex) newIndex -= 1;
    final t = targets.removeAt(oldIndex);
    targets.insert(newIndex, t);
    _save();
  }
  void adjustPool(int delta) {
    final v = pool + delta;
    pool = v < 0 ? 0 : v;
    _save();
  }
  bool markPurchased(String id) {
    final i = targets.indexWhere((t) => t.id == id);
    if (i < 0) return false;
    final t = targets[i];
    if ((allocations()[id] ?? 0) < t.amount) return false;
    pool -= t.amount;
    targets.removeAt(i);
    t.doneAt = DateTime.now();
    archive.insert(0, t);
    _save();
    return true;
  }

  // ---- month ----
  /// Returns the amount added to the savings pool.
  int closeMonth() {
    final spent = totalSpent;
    final left = startedWith - spent;
    final saved = left > 0 ? left : 0;
    final br = <String, int>{};
    for (final c in cats) {
      final s = spentIn(c.id);
      if (s > 0) br[c.name] = (br[c.name] ?? 0) + s;
    }
    history.insert(0, MonthCard(key: monthKey, income: startedWith, spent: spent, saved: saved, breakdown: br, closedAt: DateTime.now()));
    pool += saved;
    txns = [];
    income = [];
    monthKey = monthKeyOf(DateTime.now());
    _save();
    return saved;
  }

  /// At the start of a new calendar month, the previous month closes by itself
  /// and whatever is left goes into the savings pool.
  void autoRollover() {
    if (!isNewMonth) return;
    if (startedWith > 0 || txns.isNotEmpty) {
      rolloverSaved = closeMonth();
    } else {
      monthKey = monthKeyOf(DateTime.now());
      _save();
    }
  }

  void resetAll() {
    final l = lang, m = mode;
    income = []; cats = []; txns = []; targets = []; archive = []; history = [];
    pool = 0; currency = 'DZD'; lang = l; mode = m; monthKey = monthKeyOf(DateTime.now());
    _save();
  }
}

class StoreScope extends InheritedNotifier<Store> {
  const StoreScope({super.key, required Store store, required super.child}) : super(notifier: store);
  static Store of(BuildContext c) => c.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
