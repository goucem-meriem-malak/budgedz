import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/models.dart';
import 'sheets.dart';
import 'widgets.dart';

class TargetsScreen extends StatelessWidget {
  const TargetsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final st = context.store;
    final s = context.s;
    final p = context.pal;
    final alloc = st.allocations();
    return SafeArea(
      bottom: false,
      child: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(Tk.s16, Tk.s8, Tk.s16, 128),
        buildDefaultDragHandles: false,
        itemCount: st.targets.length,
        onReorderStart: (_) => HapticFeedback.mediumImpact(),
        onReorder: st.reorder,
        proxyDecorator: (child, index, anim) => Material(color: Colors.transparent, child: child),
        header: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Reveal(
            index: 0,
            child: Glass(
              blur: true, radius: Tk.r28, padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(s.t('pool'), style: context.tx(13, w: FontWeight.w500, c: p.muted)),
                const SizedBox(height: Tk.s8),
                Money(st.pool, size: 40, w: FontWeight.w700),
                const SizedBox(height: 20),
                Row(children: [
                  Expanded(child: GButton(label: s.t('deposit'), compact: true, icon: Icons.add_rounded, onTap: () => showPoolSheet(context))),
                  const SizedBox(width: Tk.s12),
                  Expanded(child: GButton(label: s.t('withdraw'), compact: true, primary: false, icon: Icons.remove_rounded, onTap: () => showPoolSheet(context, withdraw: true))),
                ]),
              ]),
            ),
          ),
          SectionTitle(s.t('targets'), trailing: IconBtn(icon: Icons.add_rounded, label: s.t('newTarget'), onTap: () => showTargetSheet(context))),
          if (st.targets.isEmpty)
            EmptyState(
              icon: Icons.flag_rounded, title: s.t('noTargets'), hint: s.t('noTargetsHint'),
              action: GButton(label: s.t('newTarget'), compact: true, icon: Icons.add_rounded, onTap: () => showTargetSheet(context)),
            )
          else
            Padding(padding: const EdgeInsets.only(bottom: Tk.s12, left: 4, right: 4), child: Text(s.t('dragHint'), style: context.tx(12, c: p.muted))),
        ]),
        footer: st.archive.isEmpty
            ? const SizedBox.shrink()
            : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SectionTitle(s.t('completed')),
                for (final t in st.archive)
                  Padding(
                    padding: const EdgeInsets.only(bottom: Tk.s8),
                    child: Glass(
                      child: Row(children: [
                        Icon(Icons.check_circle_rounded, color: p.success),
                        const SizedBox(width: Tk.s12),
                        Expanded(
                          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                            Text(t.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(15, w: FontWeight.w600)),
                            if (t.doneAt != null) Text(fmtDate(t.doneAt!), textDirection: TextDirection.ltr, style: context.tx(12, c: p.muted)),
                          ]),
                        ),
                        const SizedBox(width: Tk.s8),
                        Flexible(child: Money(t.amount, size: 15, compact: true)),
                      ]),
                    ),
                  ),
              ]),
        itemBuilder: (c, i) {
          final t = st.targets[i];
          return Padding(
            key: ValueKey(t.id),
            padding: const EdgeInsets.only(bottom: Tk.s12),
            child: _TargetCard(target: t, index: i, allocated: alloc[t.id] ?? 0),
          );
        },
      ),
    );
  }
}

class _TargetCard extends StatelessWidget {
  const _TargetCard({required this.target, required this.index, required this.allocated});
  final Target target;
  final int index, allocated;
  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.pal;
    final st = context.store;
    final full = allocated >= target.amount;
    final pct = target.amount == 0 ? 0 : (allocated * 100 ~/ target.amount);
    final color = full ? p.success : Pal.btnA;
    return Glass(
      padding: const EdgeInsetsDirectional.fromSTEB(Tk.s16, Tk.s12, Tk.s4, Tk.s12),
      onTap: () => showTargetSheet(context, target),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          Container(
            width: 36, height: 36, alignment: Alignment.center,
            decoration: const BoxDecoration(shape: BoxShape.circle, gradient: Pal.btn),
            child: Text('${index + 1}', style: context.tx(15, w: FontWeight.w700, c: Colors.white)),
          ),
          const SizedBox(width: Tk.s12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(target.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(16, w: FontWeight.w600)),
              Text('${fmtMoney(allocated, st.currency, compact: true)} / ${fmtMoney(target.amount, st.currency, compact: true)}',
                  textDirection: TextDirection.ltr, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(13, c: p.muted)),
            ]),
          ),
          Text('$pct%', textDirection: TextDirection.ltr, style: context.tx(16, w: FontWeight.w700, c: full ? p.success : null)),
          ReorderableDragStartListener(
            index: index,
            child: Container(width: 48, height: 48, alignment: Alignment.center, child: Icon(Icons.drag_indicator_rounded, color: p.muted)),
          ),
        ]),
        const SizedBox(height: Tk.s12),
        Padding(padding: const EdgeInsetsDirectional.only(end: Tk.s12), child: Bar(value: target.amount == 0 ? 0 : allocated / target.amount, color: color, height: 10)),
        if (full) ...[
          const SizedBox(height: Tk.s12),
          Padding(
            padding: const EdgeInsetsDirectional.only(end: Tk.s12),
            child: GButton(
              label: s.t('markPurchased'), compact: true, icon: Icons.check_rounded,
              onTap: () {
                final messenger = ScaffoldMessenger.of(context);
                if (st.markPurchased(target.id)) {
                  messenger.clearSnackBars();
                  messenger.showSnackBar(SnackBar(margin: const EdgeInsets.fromLTRB(Tk.s16, 0, Tk.s16, 104), content: Text(s.t('purchased'))));
                }
              },
            ),
          ),
        ],
      ]),
    );
  }
}
