import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/format.dart';
import '../core/theme.dart';
import '../data/store.dart';
import 'widgets.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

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
              radius: Tk.r28,
              padding: const EdgeInsets.all(20),
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text(s.t('language'), style: context.tx(14, w: FontWeight.w600, c: p.muted)),
                const SizedBox(height: Tk.s8),
                GSegment<String>(
                  options: const [('en', 'English'), ('ar', 'العربية'), ('fr', 'Français')],
                  value: st.lang,
                  onChanged: st.setLang,
                ),
                const SizedBox(height: Tk.s16),
                Text(s.t('theme'), style: context.tx(14, w: FontWeight.w600, c: p.muted)),
                const SizedBox(height: Tk.s8),
                GSegment<ThemeMode>(
                  options: [(ThemeMode.system, s.t('themeSystem')), (ThemeMode.light, s.t('themeLight')), (ThemeMode.dark, s.t('themeDark'))],
                  value: st.mode,
                  onChanged: st.setMode,
                ),
              ]),
            ),
          ),
          const SizedBox(height: Tk.s12),
          Reveal(index: i++, child: const _CurrencyRow()),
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
                toast(messenger, Text(s.t('exported')));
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

class _IconChip extends StatelessWidget {
  const _IconChip(this.icon, {this.danger = false});
  final IconData icon;
  final bool danger;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      width: 40, height: 40,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: danger ? null : Pal.btn,
        color: danger ? p.danger.withValues(alpha: 0.18) : null,
        border: Border.all(color: danger ? p.danger.withValues(alpha: 0.5) : p.border),
      ),
      child: Icon(icon, size: 20, color: danger ? p.danger : Colors.white),
    );
  }
}

class _CurrencyRow extends StatelessWidget {
  const _CurrencyRow();
  @override
  Widget build(BuildContext context) {
    final st = context.store;
    final s = context.s;
    final p = context.pal;
    return Glass(
      padding: const EdgeInsets.symmetric(horizontal: Tk.s16),
      child: PopupMenuButton<String>(
        tooltip: s.t('currency'),
        color: p.sheet,
        position: PopupMenuPosition.under,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tk.r20), side: BorderSide(color: p.border)),
        onSelected: st.setCurrency,
        itemBuilder: (_) => [
          for (final e in Store.currencies.entries)
            PopupMenuItem<String>(
              value: e.key,
              height: 48,
              child: Row(children: [
                SizedBox(width: 36, child: Text(e.value, textDirection: TextDirection.ltr, style: context.tx(16, w: FontWeight.w700))),
                Expanded(child: Text('${e.key} \u00B7 ${s.t('cur${e.key}')}', style: context.tx(15))),
                if (e.key == st.currency) Icon(Icons.check_rounded, color: p.success),
              ]),
            ),
        ],
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Row(children: [
            const _IconChip(Icons.payments_rounded),
            const SizedBox(width: Tk.s12),
            Expanded(child: Text(s.t('currency'), style: context.tx(16, w: FontWeight.w600))),
            Text('${st.currency} \u00B7 ${st.symbol}', textDirection: TextDirection.ltr, style: context.tx(15, c: p.muted)),
            const SizedBox(width: Tk.s4),
            Icon(Icons.expand_more_rounded, color: p.muted),
          ]),
        ),
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.icon, required this.label, required this.onTap, this.danger = false});
  final IconData icon;
  final String label;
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
          _IconChip(icon, danger: danger),
          const SizedBox(width: Tk.s12),
          Expanded(child: Text(label, style: context.tx(16, w: FontWeight.w600, c: danger ? p.danger : null))),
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
