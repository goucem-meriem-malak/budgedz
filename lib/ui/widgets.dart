import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/format.dart';
import '../core/l10n.dart';
import '../core/theme.dart';
import '../data/store.dart';

extension Ctx on BuildContext {
  Pal get pal => Pal.of(this);
  Store get store => StoreScope.of(this);
  S get s => S.of(this);
  bool get reduce => MediaQuery.disableAnimationsOf(this);
  TextStyle tx(double size, {FontWeight w = FontWeight.w400, Color? c, double ls = 0}) => TextStyle(
        fontSize: size, fontWeight: w, color: c ?? pal.text, height: 1.25,
        letterSpacing: store.lang == 'ar' ? 0 : ls * size,
        fontFeatures: const [FontFeature.tabularFigures()],
      );
}

class Backdrop extends StatelessWidget {
  const Backdrop({super.key, required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = Pal.of(context);
    return Stack(children: [
      Positioned.fill(
        child: DecoratedBox(
          decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [p.bgTop, p.bgBottom])),
        ),
      ),
      Positioned(top: -120, left: -100, child: _Orb(color: p.orbA, size: 380)),
      Positioned(top: 260, right: -150, child: _Orb(color: p.orbC, size: 330)),
      Positioned(bottom: -140, left: -60, child: _Orb(color: p.orbB, size: 420)),
      Positioned.fill(child: child),
    ]);
  }
}

class _Orb extends StatelessWidget {
  const _Orb({required this.color, required this.size});
  final Color color;
  final double size;
  @override
  Widget build(BuildContext context) => IgnorePointer(
        child: Container(
          width: size, height: size,
          decoration: BoxDecoration(shape: BoxShape.circle, gradient: RadialGradient(colors: [color.withValues(alpha: 0.6), color.withValues(alpha: 0)])),
        ),
      );
}

class Pressable extends StatefulWidget {
  const Pressable({super.key, required this.child, this.onTap, this.label});
  final Widget child;
  final VoidCallback? onTap;
  final String? label;
  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _down = false;
  void _set(bool v) {
    if (widget.onTap != null && _down != v) setState(() => _down = v);
  }

  @override
  Widget build(BuildContext context) {
    final w = AnimatedScale(
      scale: _down ? 0.98 : 1,
      duration: context.reduce ? Duration.zero : const Duration(milliseconds: 120),
      curve: Curves.easeOutCubic,
      child: widget.child,
    );
    if (widget.onTap == null) return w;
    return Semantics(
      button: true, label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _set(true),
        onTapCancel: () => _set(false),
        onTapUp: (_) => _set(false),
        onTap: () {
          HapticFeedback.selectionClick();
          widget.onTap!();
        },
        child: w,
      ),
    );
  }
}

class _Edge extends CustomPainter {
  _Edge(this.r, this.hi, this.lo);
  final double r;
  final Color hi, lo;
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rr = RRect.fromRectAndRadius(rect.deflate(0.6), Radius.circular(r - 0.6));
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..shader = LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [hi, lo, Color.lerp(hi, lo, 0.5)!]).createShader(rect);
    canvas.drawRRect(rr, paint);
  }

  @override
  bool shouldRepaint(_Edge o) => o.r != r || o.hi != hi || o.lo != lo;
}

class Glass extends StatelessWidget {
  const Glass({super.key, required this.child, this.padding = const EdgeInsets.all(Tk.s16), this.radius = Tk.r24, this.blur = true, this.onTap});
  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final bool blur;
  final VoidCallback? onTap;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final r = BorderRadius.circular(radius);
    Widget box = CustomPaint(
      foregroundPainter: _Edge(radius, p.edgeHi, p.edgeLo),
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          borderRadius: r,
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [p.glassHi, p.glassLo]),
        ),
        child: child,
      ),
    );
    if (blur) {
      box = ClipRRect(borderRadius: r, child: BackdropFilter(filter: ImageFilter.blur(sigmaX: 16, sigmaY: 16), child: box));
    }
    return onTap == null ? box : Pressable(onTap: onTap, child: box);
  }
}

class GSegment<T> extends StatelessWidget {
  const GSegment({super.key, required this.options, required this.value, required this.onChanged});
  final List<(T, String)> options;
  final T value;
  final ValueChanged<T> onChanged;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Container(
      height: 52,
      padding: const EdgeInsets.all(Tk.s4),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(Tk.r20), color: p.field, border: Border.all(color: p.border)),
      child: Row(children: [
        for (final o in options)
          Expanded(
            child: Semantics(
              selected: o.$1 == value,
              child: Pressable(
                onTap: () => onChanged(o.$1),
                label: o.$2,
                child: AnimatedContainer(
                  duration: context.reduce ? Duration.zero : const Duration(milliseconds: 250),
                  curve: Tk.ease,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(Tk.r16), gradient: o.$1 == value ? Pal.btn : null),
                  child: Text(o.$2, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(14, w: FontWeight.w600, c: o.$1 == value ? Colors.white : p.text)),
                ),
              ),
            ),
          ),
      ]),
    );
  }
}

/// Shows a snackbar that always disappears on its own.
void toast(ScaffoldMessengerState m, Widget content, {SnackBarAction? action, Duration after = const Duration(seconds: 4)}) {
  m.clearSnackBars();
  final c = m.showSnackBar(SnackBar(
    margin: const EdgeInsets.fromLTRB(Tk.s16, 0, Tk.s16, 104),
    duration: after,
    content: content,
    action: action,
  ));
  var gone = false;
  c.closed.then((_) => gone = true);
  Future<void>.delayed(after + const Duration(milliseconds: 200), () {
    if (!gone) c.close();
  });
}

class Reveal extends StatelessWidget {
  const Reveal({super.key, required this.index, required this.child});
  final int index;
  final Widget child;
  @override
  Widget build(BuildContext context) {
    if (context.reduce) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: Duration(milliseconds: 320 + index.clamp(0, 8) * 40),
      curve: Tk.ease,
      builder: (c, v, ch) => Opacity(opacity: v.clamp(0.0, 1.0), child: Transform.translate(offset: Offset(0, (1 - v) * 12), child: ch)),
      child: child,
    );
  }
}

class Bar extends StatelessWidget {
  const Bar({super.key, required this.value, required this.color, this.height = 8});
  final double value;
  final Color color;
  final double height;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final v = value.isNaN ? 0.0 : value.clamp(0.0, 1.0);
    return Semantics(
      value: '${(v * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: Stack(children: [
          Container(height: height, color: p.dark ? const Color(0x1FFFFFFF) : const Color(0x1F1B1633)),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: v),
            duration: context.reduce ? Duration.zero : const Duration(milliseconds: 500),
            curve: Tk.ease,
            builder: (c, w, _) => FractionallySizedBox(
              alignment: AlignmentDirectional.centerStart,
              widthFactor: w,
              child: Container(height: height, decoration: BoxDecoration(gradient: LinearGradient(colors: [color, Color.lerp(color, Colors.white, 0.25)!]))),
            ),
          ),
        ]),
      ),
    );
  }
}

class Money extends StatelessWidget {
  const Money(this.cents, {super.key, this.size = 16, this.w = FontWeight.w600, this.color, this.compact = false});
  final int cents;
  final double size;
  final FontWeight w;
  final Color? color;
  final bool compact;
  @override
  Widget build(BuildContext context) => FittedBox(
        fit: BoxFit.scaleDown,
        alignment: AlignmentDirectional.centerStart,
        child: Text(fmtMoney(cents, context.store.symbol, compact: compact),
            textDirection: TextDirection.ltr, maxLines: 1, style: context.tx(size, w: w, c: color, ls: size >= 20 ? -0.025 : 0)),
      );
}

class GButton extends StatelessWidget {
  const GButton({super.key, required this.label, required this.onTap, this.icon, this.primary = true, this.danger = false, this.compact = false});
  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool primary, danger, compact;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    final h = compact ? 48.0 : 56.0;
    final fg = primary ? Colors.white : (danger ? p.danger : p.text);
    return Pressable(
      onTap: onTap, label: label,
      child: Opacity(
        opacity: onTap == null ? 0.5 : 1,
        child: Container(
          height: h,
          padding: const EdgeInsets.symmetric(horizontal: Tk.s24),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(Tk.r20),
            gradient: primary ? Pal.btn : null,
            color: primary ? null : p.glassLo,
            border: primary ? null : Border.all(color: p.border),
          ),
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (icon != null) ...[Icon(icon, size: 20, color: fg), const SizedBox(width: Tk.s8)],
            Flexible(child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.tx(15, w: FontWeight.w600, c: fg))),
          ]),
        ),
      ),
    );
  }
}

class IconBtn extends StatelessWidget {
  const IconBtn({super.key, required this.icon, required this.label, required this.onTap, this.color});
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Color? color;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Pressable(
      onTap: onTap, label: label,
      child: Container(
        width: 48, height: 48,
        decoration: BoxDecoration(shape: BoxShape.circle, color: p.glassLo, border: Border.all(color: p.border)),
        child: Icon(icon, size: 22, color: color ?? p.text),
      ),
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.title, {super.key, this.trailing});
  final String title;
  final Widget? trailing;
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, Tk.s24, 4, Tk.s12),
        child: Row(children: [
          Expanded(child: Text(title, style: context.tx(20, w: FontWeight.w700, ls: -0.025))),
          if (trailing != null) trailing!,
        ]),
      );
}

class EmptyState extends StatelessWidget {
  const EmptyState({super.key, required this.icon, required this.title, required this.hint, this.action});
  final IconData icon;
  final String title, hint;
  final Widget? action;
  @override
  Widget build(BuildContext context) {
    final p = context.pal;
    return Glass(
      padding: const EdgeInsets.all(Tk.s24),
      child: Column(children: [
        Icon(icon, size: 40, color: p.muted),
        const SizedBox(height: Tk.s12),
        Text(title, textAlign: TextAlign.center, style: context.tx(17, w: FontWeight.w700)),
        const SizedBox(height: Tk.s8),
        Text(hint, textAlign: TextAlign.center, style: context.tx(14, c: p.muted)),
        if (action != null) ...[const SizedBox(height: Tk.s16), action!],
      ]),
    );
  }
}

Future<bool> confirmDialog(BuildContext c, {required String title, required String body, required String action, bool danger = true}) async {
  final p = c.pal;
  final r = await showDialog<bool>(
    context: c,
    builder: (ctx) => AlertDialog(
      backgroundColor: p.sheet,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Tk.r28)),
      title: Text(title, style: ctx.tx(18, w: FontWeight.w700)),
      content: Text(body, style: ctx.tx(14, c: p.muted)),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(ctx.s.t('cancel'), style: TextStyle(color: p.muted))),
        TextButton(onPressed: () => Navigator.pop(ctx, true), child: Text(action, style: TextStyle(color: danger ? p.danger : p.text, fontWeight: FontWeight.w700))),
      ],
    ),
  );
  return r == true;
}

Future<T?> showGlassSheet<T>(BuildContext context, WidgetBuilder builder) => showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black45,
      builder: (ctx) {
        final p = ctx.pal;
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(Tk.r28)),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                decoration: BoxDecoration(color: p.sheet.withValues(alpha: 0.92), border: Border(top: BorderSide(color: p.border))),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(Tk.s24, Tk.s12, Tk.s24, Tk.s24),
                  child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                    Center(child: Container(width: 40, height: 4, margin: const EdgeInsets.only(bottom: Tk.s16), decoration: BoxDecoration(color: p.muted.withValues(alpha: 0.5), borderRadius: BorderRadius.circular(2)))),
                    builder(ctx),
                  ]),
                ),
              ),
            ),
          ),
        );
      },
    );

InputDecoration fieldDeco(BuildContext c, String label, {String? error, String? suffix}) {
  final p = c.pal;
  OutlineInputBorder b(Color col, [double w = 1]) =>
      OutlineInputBorder(borderRadius: BorderRadius.circular(Tk.r16), borderSide: BorderSide(color: col, width: w));
  return InputDecoration(
    labelText: label, errorText: error, suffixText: suffix, counterText: '', filled: true, fillColor: p.field,
    labelStyle: TextStyle(color: p.muted),
    enabledBorder: b(p.border), focusedBorder: b(Theme.of(c).colorScheme.primary, 2),
    errorBorder: b(p.danger), focusedErrorBorder: b(p.danger, 2),
  );
}

class AmountField extends StatelessWidget {
  const AmountField({super.key, required this.controller, required this.label, this.error, this.autofocus = true, this.onSubmit});
  final TextEditingController controller;
  final String label;
  final String? error;
  final bool autofocus;
  final VoidCallback? onSubmit;
  @override
  Widget build(BuildContext context) => TextField(
        controller: controller,
        autofocus: autofocus,
        textDirection: TextDirection.ltr,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [FilteringTextInputFormatter.allow(RegExp('[0-9\u0660-\u0669.,\u066B]'))],
        style: context.tx(28, w: FontWeight.w700),
        textInputAction: TextInputAction.done,
        onSubmitted: onSubmit == null ? null : (_) => onSubmit!(),
        decoration: fieldDeco(context, label, error: error, suffix: context.store.symbol),
      );
}
