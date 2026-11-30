import 'package:budgedz/core/format.dart';
import 'package:budgedz/core/l10n.dart';
import 'package:budgedz/data/store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<Store> _store() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  return Store(await SharedPreferences.getInstance())..load();
}

int u(int units) => units * 100;

void main() {
  test('waterfall spills the pool down the priority list', () async {
    final s = await _store();
    s.addTarget('Phone', u(8000000));
    s.addTarget('Car', u(300000000));
    s.adjustPool(u(10000000));
    final a = s.allocations();
    expect(a[s.targets[0].id], u(8000000));
    expect(a[s.targets[1].id], u(2000000));
  });

  test('reordering changes allocation but not the pool', () async {
    final s = await _store();
    s.addTarget('Phone', u(8000000));
    s.addTarget('Car', u(300000000));
    s.adjustPool(u(10000000));
    s.reorder(0, 2);
    expect(s.targets.first.name, 'Car');
    expect(s.pool, u(10000000));
    expect(s.allocations()[s.targets.first.id], u(10000000));
  });

  test('mark purchased needs full funding, deducts cost and archives', () async {
    final s = await _store();
    s.addTarget('Phone', u(8000000));
    s.adjustPool(u(5000000));
    expect(s.markPurchased(s.targets.first.id), isFalse);
    s.adjustPool(u(5000000));
    final id = s.targets.first.id;
    expect(s.markPurchased(id), isTrue);
    expect(s.pool, u(2000000));
    expect(s.targets, isEmpty);
    expect(s.archive.length, 1);
  });

  test('dashboard maths and month close', () async {
    final s = await _store();
    s.setStarting(u(50000), '');
    s.addCategory('Food', u(20000), 1);
    s.addCategory('Transport', u(10000), 0);
    s.addExpense(s.cats[0].id, u(7000), 'Groceries');
    expect(s.startedWith, u(50000));
    expect(s.totalBudgeted, u(30000));
    expect(s.projectedLeft, u(20000));
    expect(s.actualLeft, u(43000));
    final saved = s.closeMonth();
    expect(saved, u(43000));
    expect(s.pool, u(43000));
    expect(s.txns, isEmpty);
    expect(s.startedWith, 0);
    expect(s.cats.length, 2);
    expect(s.history.first.breakdown['Food'], u(7000));
  });

  test('a new month closes itself and sends leftovers to the savings pool', () async {
    final s = await _store();
    s.setStarting(u(50000), '');
    s.addCategory('Food', u(20000), 1);
    s.addExpense(s.cats.first.id, u(7000), '');
    s.monthKey = '2020-01';
    s.autoRollover();
    expect(s.pool, u(43000));
    expect(s.history.length, 1);
    expect(s.history.first.key, '2020-01');
    expect(s.rolloverSaved, u(43000));
    expect(s.isNewMonth, isFalse);
  });

  test('currency is limited to the four choices, default dinar', () async {
    final s = await _store();
    expect(s.currency, 'DZD');
    expect(s.symbol, 'DA');
    s.setCurrency('XYZ');
    expect(s.currency, 'DZD');
    s.setCurrency('EUR');
    expect(s.symbol, '€');
  });

  test('undo restores an expense', () async {
    final s = await _store();
    s.addCategory('Food', u(100), 0);
    final t = s.addExpense(s.cats.first.id, u(10), '');
    s.removeTxn(t.id);
    expect(s.txns, isEmpty);
    s.restoreTxn(t);
    expect(s.txns.length, 1);
  });

  test('money formatting and parsing', () {
    expect(fmtMoney(u(8000000), 'DA', compact: true), '8M DA');
    expect(fmtMoney(u(300000000), 'DA', compact: true), '300M DA');
    expect(fmtMoney(u(1000), 'DA'), '1,000 DA');
    expect(fmtMoney(-u(250), '\$'), '\u2212\$250');
    expect(parseAmount('1,5'), 150);
    expect(parseAmount('0'), isNull);
    expect(parseAmount('abc'), isNull);
    expect(parseAmount('\u0661\u0662'), 1200);
  });

  test('every English string exists in Arabic and French', () {
    final en = S.all['en']!.keys.toSet();
    expect(S.all['ar']!.keys.toSet(), en);
    expect(S.all['fr']!.keys.toSet(), en);
  });
}
