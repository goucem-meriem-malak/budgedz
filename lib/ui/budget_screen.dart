import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'sheets.dart';
import 'widgets.dart';

class BudgetScreen extends StatelessWidget {
  const BudgetScreen({super.key});

  Future<void> _close(BuildContext context) async {
    final s = context.s;
    final st = context.store;
    final messenger = ScaffoldMessenger.of(context);
    final ok = await confirmDialog(context, title: s.t('closeTitle'), body: s.t('closeBody'), action: s.t('closeMonth'), danger: false);
    if (!ok) return;
    final saved = st.closeMonth();
    messenger.clearSnackBars();
    messenger.showSnackBar(SnackBar(
      margin: const EdgeInsets.fromLTRB(Tk.s16, 0, Tk.s16, 104),
      content: Text('${s.t('addedToPool')}: ${fmtMoney(saved, st.currency)}', textDirection: TextDirection.ltr),
    ));
  }

  @override
  Widget build(BuildContext context) {
    final st = context.store;
    final s = context.s;
    final p = context.pal;
    final started = st.startedWith;
    final spent = st.totalSpent;
    final ratio = started > 0 ? spent / started : (spent > 0 ? 1.0 : 0.0);
    final left = st.actualLeft;
    final projected = st.projectedLeft;
    final barColor = ratio >= 1 ? p.danger : (ratio >= 0.8 ? p.warning : Pal.btnA);
    var i = 0;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tk.s16, Tk.s8, Tk.s16, 128),
        children: [
          Reveal(
            index: i++,
            child: Row(children: [
              Image.asset('assets/images/logo.png', width: 44, height: 44, semanticLabel: 'Budgedz'),
              const SizedBox(width: Tk.s12),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text('Budgedz', style: context.tx(24, w: FontWeight.w700, ls: -0.03)),
                  Text(s.month(st.monthKey), style: context.tx(13, c: p.muted)),
                ]),
              ),
            ]),
          ),
          const SizedBox(height: Tk.s16),
          if (st.isNewMonth)
            Reveal(
              index: i++,
              child: Padding(
                padding: const EdgeInsets.only(bottom: Tk.s16),
                child: Glass(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Row(children: [
                      Icon(Icons.event_repeat_rounded, color: p.warning),
                      const SizedBox(width: Tk.s12),
                      Expanded(child: Text(s.t('newMonthBanner'), style: context.tx(14))),
                    ]),
                    const SizedBox(height: Tk.s12),
                    GButton(label: s.t('closeMonth'), compact: true, onTap: () => _close(context)),
                  ]),
                ),
              ),
            ),
          Reveal(
            index: i++,
            child: Glass(
              blur: true,
              radius: Tk.r28,
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('actualLeft'), style: context.tx(13, w: FontWeight.w500, c: p.muted)),
                const SizedBox(height: Tk.s8),
                Money(left, size: 40, w: FontWeight.w700, color: left < 0 ? p.danger : null),
                const SizedBox(height: Tk.s16),
                Bar(value: ratio, color: barColor, height: 10),
                const SizedBox(height: 20),
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: _Stat(label: s.t('startedWith'), cents: started, onTap: () => showIncomeSheet(context))),
                  Expanded(child: _Stat(label: s.t('totalBudgeted'), cents: st.totalBudgeted)),
                  Expanded(child: _Stat(label: s.t('projectedLeft'), cents: projected, color: projected < 0 ? p.danger : p.success)),
                ]),
                if (projected < 0) ...[
                  const SizedBox(height: Tk.s12),
                  Row(children: [
                    Icon(Icons.warning_amber_rounded, size: 18, color: p.danger),
                    const SizedBox(width: Tk.s8),
                    Expanded(child: Text(s.t('overBudget'), style: context.tx(13, c: p.danger))),
                  ]),
                ],
                const SizedBox(height: Tk.s16),
                GButton(label: s.t('addIncome'), icon: Icons.add_rounded, primary: false, compact: true, onTap: () => showIncomeSheet(context)),
              ]),
            ),
          ),
          SectionTitle(s.t('categories'), trailing: IconBtn(icon: Icons.add_rounded, label: s.t('newCategory'), onTap: () => showCategorySheet(context))),
          if (st.cats.isEmpty)
            Reveal(
              index: i++,
              child: EmptyState(
                icon: Icons.category_rounded, title: s.t('noCats'), hint: s.t('noCatsHint'),
                action: GButton(label: s.t('newCategory'), compact: true, icon: Icons.add_rounded, onTap: () => showCategorySheet(context)),
              ),
            ),
          for (final c in st.cats)
            Reveal(index: i++, child: Padding(padding: const EdgeInsets.only(bottom: Tk.s12), child: _CatRow(cat: c))),
          const SizedBox(height: Tk.s16),
          if (st.cats.isNotEmpty || st.txns.isNotEmpty || started > 0)
            GButton(label: s.t('closeMonth'), primary: false, icon: Icons.event_available_rounded, onTap: () => _close(context)),
        ],
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.cents, this.color, this.onTap});
  final String label;
  final int cents;
  final Color? color;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) => Pressable(
        onTap: onTap, label: label,
        child: Padding(
          padding: const EdgeInsetsDirectional.only(end: Tk.s8),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(label, maxLines: 2, overflow: TextOverflow.ellipsis, style: context.tx(12, c: context.pal.muted)),
            const SizedBox(height: Tk.s4),
            Money(cents, size: 16, color: color, compact: true),
          ]),
        ),
      );
}

class _CatRow extends StatelessWidget {
  const _CatRow({required this.cat});
  final Category cat;
  @override
  Widget build(BuildContext context) {
    final st = context.store;
    final s = context.s;
    final p = context.pal;
    final spent = st.spentIn(cat.id);
    final left = cat.budget - spent;
    final ratio = cat.budget == 0 ? (spent > 0 ? 1.0 : 0.0) : spent / cat.budget;
    final over = left < 0;
    final low = !over && cat.budget > 0 && left <= cat.budget * 0.2;
    final color = over ? p.danger : (low ? p.warning : Pal.btnA);
    final icon = kCatIcons[cat.icon.clamp(0, kCatIcons.length - 1)];
    return Glass(
      padding: const EdgeInsetsDirectional.fromSTEB(Tk.s16, Tk.s12, Tk.s4, Tk.s12),
      onTap: () => showExpenseSheet(context, cat),
      child: Row(children: [
        Container(
          width: 44, height: 44,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: Pal.btn),
          child: Icon(icon, color: Colors.white, size: 22),
        ),
        const SizedBox(width: Tk.s12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Row(children: [
              Expanded(child: Text(cat.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(16, w: FontWeight.w600))),
              const SizedBox(width: Tk.s8),
              Flexible(
                child: Money(over ? -left : left, size: 16, w: FontWeight.w700, color: over ? p.danger : (low ? p.warning : null)),
              ),
            ]),
            const SizedBox(height: Tk.s8),
            Bar(value: ratio, color: color),
            const SizedBox(height: Tk.s8),
            Row(children: [
              if (over || low) ...[
                Icon(Icons.warning_amber_rounded, size: 14, color: color),
                const SizedBox(width: Tk.s4),
                Text(over ? s.t('overBy') : s.t('low'), style: context.tx(12, w: FontWeight.w600, c: color)),
                const SizedBox(width: Tk.s8),
              ],
              Expanded(
                child: Text('${fmtMoney(spent, st.currency, compact: true)} / ${fmtMoney(cat.budget, st.currency, compact: true)}',
                    textDirection: TextDirection.ltr, textAlign: TextAlign.end, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(12, c: p.muted)),
              ),
            ]),
          ]),
        ),
        IconButton(
          tooltip: s.t('txns'),
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          icon: Icon(Icons.more_vert_rounded, color: p.muted),
          onPressed: () => showCategoryDetail(context, cat),
        ),
      ]),
    );
  }
}
