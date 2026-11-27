import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'widgets.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final st = context.store;
    final s = context.s;
    var i = 0;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tk.s16, Tk.s8, Tk.s16, 128),
        children: [
          Reveal(index: i++, child: Padding(padding: const EdgeInsets.only(left: 4, bottom: Tk.s8), child: Text(s.t('history'), style: context.tx(28, w: FontWeight.w700, ls: -0.03)))),
          if (st.history.isEmpty)
            Reveal(index: i++, child: EmptyState(icon: Icons.history_rounded, title: s.t('noHistory'), hint: s.t('noHistoryHint'))),
          for (final m in st.history)
            Reveal(index: i++, child: Padding(padding: const EdgeInsets.only(bottom: Tk.s12), child: _MonthTile(card: m))),
        ],
      ),
    );
  }
}

class _MonthTile extends StatefulWidget {
  const _MonthTile({required this.card});
  final MonthCard card;
  @override
  State<_MonthTile> createState() => _MonthTileState();
}

class _MonthTileState extends State<_MonthTile> {
  bool _open = false;
  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.pal;
    final c = widget.card;
    final entries = c.breakdown.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
    return Glass(
      onTap: () => setState(() => _open = !_open),
      child: AnimatedSize(
        duration: context.reduce ? Duration.zero : const Duration(milliseconds: 300),
        curve: Tk.ease,
        alignment: Alignment.topCenter,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Row(children: [
            Expanded(child: Text(s.month(c.key), style: context.tx(18, w: FontWeight.w700, ls: -0.025))),
            Icon(_open ? Icons.expand_less_rounded : Icons.expand_more_rounded, color: p.muted),
          ]),
          const SizedBox(height: Tk.s12),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            _cell(context, s.t('income'), c.income, null),
            _cell(context, s.t('spent'), c.spent, null),
            _cell(context, s.t('saved'), c.saved, p.success),
          ]),
          if (_open) ...[
            const SizedBox(height: Tk.s16),
            Text(s.t('breakdown'), style: context.tx(14, w: FontWeight.w700, c: p.muted)),
            const SizedBox(height: Tk.s8),
            for (final e in entries)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Tk.s4),
                child: Row(children: [
                  Expanded(child: Text(e.key, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(15))),
                  const SizedBox(width: Tk.s8),
                  Flexible(child: Money(e.value, size: 15)),
                ]),
              ),
          ],
        ]),
      ),
    );
  }

  Widget _cell(BuildContext context, String label, int cents, Color? color) => Expanded(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: context.tx(12, c: context.pal.muted)),
          const SizedBox(height: Tk.s4),
          Money(cents, size: 16, color: color, compact: true),
        ]),
      );
}
