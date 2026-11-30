import 'package:flutter/material.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/store.dart';
import 'budget_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'targets_screen.dart';
import 'widgets.dart';

class Shell extends StatefulWidget {
  const Shell({super.key});
  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> with WidgetsBindingObserver {
  int _tab = 0;
  static const _screens = [BudgetScreen(), TargetsScreen(), HistoryScreen(), SettingsScreen()];
  static const _icons = [Icons.account_balance_wallet_rounded, Icons.flag_rounded, Icons.history_rounded, Icons.settings_rounded];
  static const _keys = ['tabBudget', 'tabTargets', 'tabHistory', 'tabSettings'];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _notice());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed && mounted) {
      StoreScope.of(context).autoRollover();
      _notice();
    }
  }

  void _notice() {
    if (!mounted) return;
    final st = StoreScope.of(context);
    final v = st.rolloverSaved;
    if (v == null) return;
    st.rolloverSaved = null;
    toast(ScaffoldMessenger.of(context), Text('${S.of(context).t('addedToPool')}: ${fmtMoney(v, st.symbol)}', textDirection: TextDirection.ltr));
  }

  @override
  Widget build(BuildContext context) {
    final s = context.s;
    final p = context.pal;
    return PopScope(
      canPop: _tab == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _tab = 0);
      },
      child: Scaffold(
        extendBody: true,
        body: Stack(children: [
          AnimatedSwitcher(
            duration: context.reduce ? Duration.zero : const Duration(milliseconds: 300),
            switchInCurve: Tk.ease,
            transitionBuilder: (w, a) => FadeTransition(
              opacity: a,
              child: SlideTransition(position: Tween(begin: const Offset(0, 0.02), end: Offset.zero).animate(a), child: w),
            ),
            child: KeyedSubtree(key: ValueKey(_tab), child: _screens[_tab]),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(Tk.s16, 0, Tk.s16, Tk.s12),
                child: Glass(
                  blur: true, radius: Tk.r28, padding: const EdgeInsets.all(6),
                  child: Row(children: [
                    for (var i = 0; i < 4; i++)
                      Expanded(
                        child: Semantics(
                          selected: _tab == i,
                          child: Pressable(
                            onTap: () => setState(() => _tab = i),
                            label: s.t(_keys[i]),
                            child: AnimatedContainer(
                              duration: context.reduce ? Duration.zero : const Duration(milliseconds: 250),
                              curve: Tk.ease,
                              height: 56,
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(Tk.r20 + 2), gradient: _tab == i ? Pal.btn : null),
                              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                                Icon(_icons[i], size: 22, color: _tab == i ? Colors.white : p.muted),
                                const SizedBox(height: 2),
                                Text(s.t(_keys[i]), maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(11, w: FontWeight.w600, c: _tab == i ? Colors.white : p.muted)),
                              ]),
                            ),
                          ),
                        ),
                      ),
                  ]),
                ),
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class SplashGate extends StatefulWidget {
  const SplashGate({super.key, required this.child});
  final Widget child;
  @override
  State<SplashGate> createState() => _SplashGateState();
}

class _SplashGateState extends State<SplashGate> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
  bool _done = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      if (MediaQuery.disableAnimationsOf(context)) {
        setState(() => _done = true);
      } else {
        _c.forward().then((_) {
          if (mounted) setState(() => _done = true);
        });
      }
    });
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(children: [
      widget.child,
      if (!_done)
        Positioned.fill(
          child: IgnorePointer(
            child: AnimatedBuilder(
              animation: _c,
              builder: (ctx, _) {
                final p = Pal.of(ctx);
                final t = _c.value;
                final sweep = const Interval(0.2, 0.75, curve: Curves.easeInOut).transform(t);
                final word = const Interval(0.35, 0.65, curve: Tk.ease).transform(t);
                final out = 1 - const Interval(0.8, 1).transform(t);
                return Opacity(
                  opacity: out,
                  child: ColoredBox(
                    color: p.bgTop,
                    child: Stack(fit: StackFit.expand, children: [
                      Center(
                        child: ShaderMask(
                          blendMode: BlendMode.srcATop,
                          shaderCallback: (r) => LinearGradient(
                            begin: Alignment(-2 + 3 * sweep, -0.5),
                            end: Alignment(-1 + 3 * sweep, 0.5),
                            colors: [Colors.transparent, Colors.white.withValues(alpha: 0.6), Colors.transparent],
                          ).createShader(r),
                          child: Image.asset('assets/images/logo.png', width: 112, height: 112),
                        ),
                      ),
                      Center(
                        child: Transform.translate(
                          offset: Offset(0, 88 + (1 - word) * 8),
                          child: Opacity(
                            opacity: word,
                            child: Text('Budgedz', style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.7, color: p.text, decoration: TextDecoration.none)),
                          ),
                        ),
                      ),
                    ]),
                  ),
                );
              },
            ),
          ),
        ),
    ]);
  }
}
