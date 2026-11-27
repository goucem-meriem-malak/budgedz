import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/format.dart';
import '../core/theme.dart';
import 'widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Future<void> _currency(BuildContext context) async {
    final s = context.s;
    final st = context.store;
    final p = context.pal;
    final ctrl = TextEditingController(text: st.currency);
    final v = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.sheet,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tk.r28)),
        title: Text(s.t('currency'), style: ctx.tx(18, w: FontWeight.w700)),
        content: TextField(controller: ctrl, autofocus: true, maxLength: 5, decoration: fieldDeco(ctx, s.t('currencyHint'))),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(s.t('cancel'), style: TextStyle(color: p.muted))),
          TextButton(onPressed: () => Navigator.pop(ctx, ctrl.text), child: Text(s.t('save'), style: const TextStyle(fontWeight: FontWeight.w700))),
        ],
      ),
    );
    ctrl.dispose();
    if (v != null) st.setCurrency(v);
  }

  @override
  Widget build(BuildContext context) {
    final st = context.store;
    final s = context.s;
    final p = context.pal;
    var i = 0;
    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(Tk.s16, Tk.s8, Tk.s16, 128),
        children: [
          Reveal(index: i++, child: Padding(padding: const EdgeInsets.only(left: 4, bottom: Tk.s16), child: Text(s.t('settings'), style: context.tx(28, w: FontWeight.w700, ls: -0.03)))),
          Reveal(
            index: i++,
            child: Glass(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(s.t('language'), style: context.tx(14, w: FontWeight.w600, c: p.muted)),
                const SizedBox(height: Tk.s8),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'en', label: Text('English')),
                    ButtonSegment(value: 'ar', label: Text('العربية')),
                    ButtonSegment(value: 'fr', label: Text('Français')),
                  ],
                  selected: {st.lang},
                  onSelectionChanged: (v) => st.setLang(v.first),
                ),
                const SizedBox(height: Tk.s16),
                Text(s.t('theme'), style: context.tx(14, w: FontWeight.w600, c: p.muted)),
                const SizedBox(height: Tk.s8),
                SegmentedButton<ThemeMode>(
                  showSelectedIcon: false,
                  segments: [
                    ButtonSegment(value: ThemeMode.system, label: Text(s.t('themeSystem'))),
                    ButtonSegment(value: ThemeMode.light, label: Text(s.t('themeLight'))),
                    ButtonSegment(value: ThemeMode.dark, label: Text(s.t('themeDark'))),
                  ],
                  selected: {st.mode},
                  onSelectionChanged: (v) => st.setMode(v.first),
                ),
              ]),
            ),
          ),
          const SizedBox(height: Tk.s12),
          Reveal(index: i++, child: _Row(icon: Icons.attach_money_rounded, label: s.t('currency'), value: st.currency, onTap: () => _currency(context))),
          const SizedBox(height: Tk.s12),
          Reveal(index: i++, child: _Row(icon: Icons.policy_rounded, label: s.t('legal'), onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LegalScreen())))),
          const SizedBox(height: Tk.s12),
          Reveal(
            index: i++,
            child: _Row(
              icon: Icons.ios_share_rounded, label: s.t('export'),
              onTap: () async {
                final messenger = ScaffoldMessenger.of(context);
                await Clipboard.setData(ClipboardData(text: st.exportJson()));
                messenger.clearSnackBars();
                messenger.showSnackBar(SnackBar(margin: const EdgeInsets.fromLTRB(Tk.s16, 0, Tk.s16, 104), content: Text(s.t('exported'))));
              },
            ),
          ),
          const SizedBox(height: Tk.s12),
          Reveal(
            index: i++,
            child: _Row(
              icon: Icons.delete_forever_rounded, label: s.t('resetAll'), danger: true,
              onTap: () async {
                final ok = await confirmDialog(context, title: s.t('resetTitle'), body: s.t('resetBody'), action: s.t('delete'));
                if (ok) st.resetAll();
              },
            ),
          ),
          const SizedBox(height: Tk.s24),
          Reveal(
            index: i++,
            child: Column(children: [
              Image.asset('assets/images/logo.png', width: 56, height: 56, semanticLabel: 'Budgedz'),
              const SizedBox(height: Tk.s8),
              Text('Budgedz', style: context.tx(18, w: FontWeight.w700, ls: -0.025)),
              Text('${s.t('version')} $kAppVersion', style: context.tx(13, c: p.muted)),
              const SizedBox(height: Tk.s8),
              Text(s.t('aboutBody'), textAlign: TextAlign.center, style: context.tx(13, c: p.muted)),
            ]),
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.onTap, this.value, this.danger = false});
  final IconData icon;
  final String label;
  final String? value;
  final bool danger;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Glass(
      padding: const EdgeInsets.symmetric(horizontal: Tk.s16, vertical: Tk.s12),
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Row(children: [
          Icon(icon, color: danger ? p.danger : p.muted),
          const SizedBox(width: Tk.s12),
          Expanded(child: Text(label, style: context.tx(16, w: FontWeight.w600, c: danger ? p.danger : null))),
          if (value != null) Text(value!, textDirection: TextDirection.ltr, style: context.tx(15, c: p.muted)),
          if (!danger) Icon(Directionality.of(context) == TextDirection.rtl ? Icons.chevron_left_rounded : Icons.chevron_right_rounded, color: p.muted),
        ]),
      ),
    );
  }
}

class LegalScreen extends StatelessWidget {
  const LegalScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final s = context.s;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent, elevation: 0, scrolledUnderElevation: 0,
        title: Text(s.t('legalTitle'), style: context.tx(18, w: FontWeight.w700)),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Tk.s16),
          child: Glass(child: Text(s.t('legalBody'), style: context.tx(15).copyWith(height: 1.5))),
        ),
      ),
    );
  }
}
