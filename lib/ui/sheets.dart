import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets.dart';

Widget _title(BuildContext c, String text, {IconData? icon}) => Padding(
      padding: const EdgeInsets.only(bottom: Tk.s16),
      child: Row(children: [
        if (icon != null) ...[Icon(icon, color: c.pal.muted), const SizedBox(width: Tk.s12)],
        Expanded(child: Text(text, style: c.tx(22, w: FontWeight.w700, ls: -0.025))),
      ]),
    );

// ---------- expense ----------
void showExpenseSheet(BuildContext context, Category cat) => showGlassSheet<void>(context, (_) => _ExpenseSheet(cat: cat));

class _ExpenseSheet extends StatefulWidget {
  const _ExpenseSheet({required this.cat});
  final Category cat;
  @override
  State<_ExpenseSheet> createState() => _ExpenseSheetState();
}

class _ExpenseSheetState extends State<_ExpenseSheet> {
  final _amt = TextEditingController();
  final _note = TextEditingController();
  String? _err;
  @override
  void dispose() { _amt.dispose(); _note.dispose(); super.dispose(); }

  void _submit() {
    final v = parseAmount(_amt.text);
    if (v == null) { setState(() => _err = context.s.t('errAmount')); return; }
    final st = context.store;
    final s = context.s;
    final messenger = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final t = st.addExpense(widget.cat.id, v, _note.text.trim());
    nav.pop();
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(
      margin: const EdgeInsets.fromLTRB(Tk.s16, 0, Tk.s16, 104),
      duration: const Duration(seconds: 4),
      content: Text('\u2212${fmtMoney(v, st.currency)} \u00B7 ${widget.cat.name}', textDirection: TextDirection.ltr),
      action: SnackBarAction(label: s.t('undo'), onPressed: () => st.removeTxn(t.id)),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final st = context.store;
    final left = st.remaining(widget.cat);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      _title(context, '${context.s.t('subtractFrom')} ${widget.cat.name}', icon: kCatIcons[widget.cat.icon.clamp(0, kCatIcons.length - 1)]),
      Padding(
        padding: const EdgeInsets.only(bottom: Tk.s16),
        child: Row(children: [
          Text('${context.s.t('remaining')}: ', style: context.tx(14, c: p.muted)),
          Money(left, size: 14, color: left < 0 ? p.danger : p.muted, w: FontWeight.w600),
        ]),
      ),
      AmountField(controller: _amt, label: context.s.t('amount'), error: _err, onSubmit: _submit),
      const SizedBox(height: Tk.s12),
      TextField(controller: _note, maxLength: 60, textInputAction: TextInputAction.done, onSubmitted: (_) => _submit(), decoration: fieldDeco(context, context.s.t('noteOptional'))),
      const SizedBox(height: Tk.s8),
      GButton(label: context.s.t('subtract'), icon: Icons.remove_rounded, onTap: _submit),
    ]);
  }
}

// ---------- income ----------
void showIncomeSheet(BuildContext context) => showGlassSheet<void>(context, (_) => const _IncomeSheet());

class _IncomeSheet extends StatefulWidget {
  const _IncomeSheet();
  @override
  State<_IncomeSheet> createState() => _IncomeSheetState();
}

class _IncomeSheetState extends State<_IncomeSheet> {
  final _amt = TextEditingController();
  final _note = TextEditingController();
  bool _extra = false;
  String? _err;
  @override
  void dispose() { _amt.dispose(); _note.dispose(); super.dispose(); }

  void _submit() {
    final v = parseAmount(_amt.text);
    if (v == null) { setState(() => _err = context.s.t('errAmount')); return; }
    final st = context.store;
    final note = _note.text.trim();
    _extra ? st.addExtra(v, note) : st.setStarting(v, note);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      _title(context, s.t('income'), icon: Icons.payments_rounded),
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [ButtonSegment(value: false, label: Text(s.t('setStarting'))), ButtonSegment(value: true, label: Text(s.t('addExtra')))],
        selected: {_extra},
        onSelectionChanged: (v) => setState(() => _extra = v.first),
      ),
      const SizedBox(height: Tk.s16),
      AmountField(controller: _amt, label: s.t('amount'), error: _err, onSubmit: _submit),
      const SizedBox(height: Tk.s12),
      TextField(controller: _note, maxLength: 60, decoration: fieldDeco(context, s.t('noteOptional'))),
      const SizedBox(height: Tk.s8),
      GButton(label: s.t('save'), onTap: _submit),
    ]);
  }
}

// ---------- category ----------
void showCategorySheet(BuildContext context, [Category? cat]) => showGlassSheet<void>(context, (_) => _CategorySheet(cat: cat));

class _CategorySheet extends StatefulWidget {
  const _CategorySheet({this.cat});
  final Category? cat;
  @override
  State<_CategorySheet> createState() => _CategorySheetState();
}

class _CategorySheetState extends State<_CategorySheet> {
  late final _name = TextEditingController(text: widget.cat?.name ?? '');
  late final _budget = TextEditingController(text: widget.cat == null ? '' : plainAmount(widget.cat!.budget));
  late int _icon = widget.cat?.icon ?? 0;
  String? _nameErr, _amtErr;
  @override
  void dispose() { _name.dispose(); _budget.dispose(); super.dispose(); }

  void _submit() {
    final name = _name.text.trim();
    final b = parseAmount(_budget.text, allowZero: true);
    setState(() {
      _nameErr = (name.isEmpty || name.length > 24) ? context.s.t('errName') : null;
      _amtErr = b == null ? context.s.t('errAmount') : null;
    });
    if (_nameErr != null || b == null) return;
    final st = context.store;
    widget.cat == null ? st.addCategory(name, b, _icon) : st.updateCategory(widget.cat!, name, b, _icon);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final s = context.s;
    final ok = await confirmDialog(context, title: s.t('confirmDeleteTitle'), body: s.t('confirmDeleteBody'), action: s.t('delete'));
    if (ok && mounted) {
      context.store.deleteCategory(widget.cat!.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      _title(context, widget.cat == null ? s.t('newCategory') : s.t('editCategory')),
      TextField(controller: _name, autofocus: widget.cat == null, maxLength: 24, textInputAction: TextInputAction.next, decoration: fieldDeco(context, s.t('catName'), error: _nameErr)),
      const SizedBox(height: Tk.s12),
      AmountField(controller: _budget, autofocus: false, label: s.t('monthlyBudget'), error: _amtErr, onSubmit: _submit),
      const SizedBox(height: Tk.s16),
      Wrap(spacing: Tk.s8, runSpacing: Tk.s8, children: [
        for (var i = 0; i < kCatIcons.length; i++)
          Pressable(
            onTap: () => setState(() => _icon = i),
            label: 'icon ${i + 1}',
            child: Container(
              width: 48, height: 48,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: _icon == i ? Pal.btn : null,
                color: _icon == i ? null : p.glassLo,
                border: Border.all(color: p.border),
              ),
              child: Icon(kCatIcons[i], color: _icon == i ? Colors.white : p.text, size: 22),
            ),
          ),
      ]),
      const SizedBox(height: Tk.s24),
      GButton(label: s.t('save'), onTap: _submit),
      if (widget.cat != null) ...[const SizedBox(height: Tk.s8), GButton(label: s.t('delete'), primary: false, danger: true, compact: true, icon: Icons.delete_outline_rounded, onTap: _delete)],
    ]);
  }
}

// ---------- category details ----------
void showCategoryDetail(BuildContext context, Category cat) => showGlassSheet<void>(context, (_) => _CategoryDetail(cat: cat));

class _CategoryDetail extends StatefulWidget {
  const _CategoryDetail({required this.cat});
  final Category cat;
  @override
  State<_CategoryDetail> createState() => _CategoryDetailState();
}

class _CategoryDetailState extends State<_CategoryDetail> {
  int _shown = 30;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final s = context.s;
    final st = context.store;
    final list = st.txnsOf(widget.cat.id);
    final spent = st.spentIn(widget.cat.id);
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      _title(context, widget.cat.name, icon: kCatIcons[widget.cat.icon.clamp(0, kCatIcons.length - 1)]),
      Row(children: [
        Text('${s.t('spent')}: ', style: context.tx(14, c: p.muted)),
        Money(spent, size: 14),
        Text(' / ', style: context.tx(14, c: p.muted)),
        Money(widget.cat.budget, size: 14, color: p.muted),
      ]),
      const SizedBox(height: Tk.s16),
      Text(s.t('txns'), style: context.tx(16, w: FontWeight.w700)),
      const SizedBox(height: Tk.s8),
      if (list.isEmpty) Padding(padding: const EdgeInsets.symmetric(vertical: Tk.s16), child: Text(s.t('noTxns'), style: context.tx(14, c: p.muted))),
      for (final t in list.take(_shown))
        Padding(
          padding: const EdgeInsets.symmetric(vertical: Tk.s4),
          child: Row(children: [
            Expanded(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(t.note.isEmpty ? '\u2014' : t.note, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(15, w: FontWeight.w600)),
                Text(fmtDateTime(t.ts), textDirection: TextDirection.ltr, style: context.tx(12, c: p.muted)),
              ]),
            ),
            Money(t.amount, size: 15),
            IconButton(
              tooltip: s.t('delete'),
              constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
              icon: Icon(Icons.delete_outline_rounded, color: p.muted),
              onPressed: () async {
                final ok = await confirmDialog(context, title: s.t('confirmDeleteTitle'), body: s.t('confirmDeleteBody'), action: s.t('delete'));
                if (ok && context.mounted) context.store.removeTxn(t.id);
              },
            ),
          ]),
        ),
      if (list.length > _shown) TextButton(onPressed: () => setState(() => _shown += 30), child: Text(s.t('showMore'))),
      const SizedBox(height: Tk.s16),
      GButton(
        label: s.t('edit'), primary: false, compact: true, icon: Icons.edit_rounded,
        onTap: () {
          Navigator.of(context).pop();
          showCategorySheet(context, widget.cat);
        },
      ),
    ]);
  }
}

// ---------- target ----------
void showTargetSheet(BuildContext context, [Target? t]) => showGlassSheet<void>(context, (_) => _TargetSheet(t: t));

class _TargetSheet extends StatefulWidget {
  const _TargetSheet({this.t});
  final Target? t;
  @override
  State<_TargetSheet> createState() => _TargetSheetState();
}

class _TargetSheetState extends State<_TargetSheet> {
  late final _name = TextEditingController(text: widget.t?.name ?? '');
  late final _amt = TextEditingController(text: widget.t == null ? '' : plainAmount(widget.t!.amount));
  String? _nameErr, _amtErr;
  @override
  void dispose() { _name.dispose(); _amt.dispose(); super.dispose(); }

  void _submit() {
    final name = _name.text.trim();
    final v = parseAmount(_amt.text);
    setState(() {
      _nameErr = (name.isEmpty || name.length > 24) ? context.s.t('errName') : null;
      _amtErr = v == null ? context.s.t('errAmount') : null;
    });
    if (_nameErr != null || v == null) return;
    final st = context.store;
    widget.t == null ? st.addTarget(name, v) : st.updateTarget(widget.t!, name, v);
    Navigator.of(context).pop();
  }

  Future<void> _delete() async {
    final s = context.s;
    final ok = await confirmDialog(context, title: s.t('confirmDeleteTitle'), body: s.t('confirmDeleteBody'), action: s.t('delete'));
    if (ok && mounted) {
      context.store.deleteTarget(widget.t!.id);
      Navigator.of(context).pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      _title(context, widget.t == null ? s.t('newTarget') : s.t('editTarget'), icon: Icons.flag_rounded),
      TextField(controller: _name, autofocus: widget.t == null, maxLength: 24, textInputAction: TextInputAction.next, decoration: fieldDeco(context, s.t('targetName'), error: _nameErr)),
      const SizedBox(height: Tk.s12),
      AmountField(controller: _amt, autofocus: false, label: s.t('targetAmount'), error: _amtErr, onSubmit: _submit),
      const SizedBox(height: Tk.s16),
      GButton(label: s.t('save'), onTap: _submit),
      if (widget.t != null) ...[const SizedBox(height: Tk.s8), GButton(label: s.t('delete'), primary: false, danger: true, compact: true, icon: Icons.delete_outline_rounded, onTap: _delete)],
    ]);
  }
}

// ---------- savings pool ----------
void showPoolSheet(BuildContext context, {bool withdraw = false}) => showGlassSheet<void>(context, (_) => _PoolSheet(withdraw: withdraw));

class _PoolSheet extends StatefulWidget {
  const _PoolSheet({required this.withdraw});
  final bool withdraw;
  @override
  State<_PoolSheet> createState() => _PoolSheetState();
}

class _PoolSheetState extends State<_PoolSheet> {
  final _amt = TextEditingController();
  late bool _out = widget.withdraw;
  String? _err;
  @override
  void dispose() { _amt.dispose(); super.dispose(); }

  void _submit() {
    final v = parseAmount(_amt.text);
    final st = context.store;
    if (v == null) { setState(() => _err = context.s.t('errAmount')); return; }
    if (_out && v > st.pool) { setState(() => _err = context.s.t('errNotEnough')); return; }
    st.adjustPool(_out ? -v : v);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      _title(context, s.t('adjustPool'), icon: Icons.savings_rounded),
      SegmentedButton<bool>(
        showSelectedIcon: false,
        segments: [ButtonSegment(value: false, label: Text(s.t('deposit'))), ButtonSegment(value: true, label: Text(s.t('withdraw')))],
        selected: {_out},
        onSelectionChanged: (v) => setState(() => _out = v.first),
      ),
      const SizedBox(height: Tk.s16),
      AmountField(controller: _amt, label: s.t('amount'), error: _err, onSubmit: _submit),
      const SizedBox(height: Tk.s16),
      GButton(label: s.t('save'), onTap: _submit),
    ]);
  }
}
