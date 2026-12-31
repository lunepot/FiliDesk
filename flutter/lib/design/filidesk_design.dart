/// FiliDesk design system: colour and type tokens, glass surfaces for the
/// functional layer (tab bars, toolbars, sheets), and shared components.
/// Content sits on flat grouped surfaces; see DESIGN.md.
library;

import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

// ---------------------------------------------------------------------------
// Motion & geometry constants
// ---------------------------------------------------------------------------

/// Standard motion curve for interface transitions.
class FDMotion {
  FDMotion._();

  static const Curve curve = Cubic(0.32, 0.72, 0, 1);
  static const Duration duration = Duration(milliseconds: 380);
  static const Duration pressDown = Duration(milliseconds: 120);
  static const Duration pressUp = Duration(milliseconds: 340);
  static const double pressScale = 0.96;
}

/// Corner radii, stepped down for nested surfaces.
class FDRadius {
  FDRadius._();

  static const double sheet = 38;
  static const double card = 26;
  static const double rowMedia = 18;
  static const double field = 16;
  static const double smallControl = 14;
  static const double capsule = 999;
}

const List<String> _fontFallback = <String>[
  'SF Pro Text',
  'SF Pro Display',
  '.SF Pro Text',
  'Segoe UI',
  'Roboto',
  'Helvetica Neue',
  'Arial',
];

bool get _isDesktopPlatform =>
    defaultTargetPlatform == TargetPlatform.macOS ||
    defaultTargetPlatform == TargetPlatform.windows ||
    defaultTargetPlatform == TargetPlatform.linux;

// ---------------------------------------------------------------------------
// Colour
// ---------------------------------------------------------------------------

class FDColors {
  const FDColors._({
    required this.isDark,
    required this.accent,
    required this.background,
    required this.card,
    required this.cardElevated,
    required this.label,
    required this.secondaryLabel,
    required this.tertiaryLabel,
    required this.separator,
    required this.fill,
    required this.green,
    required this.red,
    required this.orange,
  });

  static FDColors of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? dark : light;

  static const FDColors light = FDColors._(
    isDark: false,
    accent: Color(0xFF0071E3),
    background: Color(0xFFF5F5F7),
    card: Color(0xFFFFFFFF),
    cardElevated: Color(0xFFFFFFFF),
    label: Color(0xFF1D1D1F),
    secondaryLabel: Color(0xFF6E6E73),
    tertiaryLabel: Color(0xFF7A7A80),
    separator: Color(0x243C3C43), // rgba(60,60,67,.14)
    fill: Color(0x1F787880), // rgba(120,120,128,.12)
    green: Color(0xFF30D158),
    red: Color(0xFFFF3B30),
    orange: Color(0xFFFF9F0A),
  );

  static const FDColors dark = FDColors._(
    isDark: true,
    accent: Color(0xFF2997FF),
    background: Color(0xFF000000),
    card: Color(0xFF1C1C1E),
    cardElevated: Color(0xFF2C2C2E),
    label: Color(0xFFF5F5F7),
    secondaryLabel: Color(0xFF98989F),
    tertiaryLabel: Color(0xFF8E8E93),
    separator: Color(0x5C545458), // rgba(84,84,88,.36)
    fill: Color(0x3D787880), // rgba(120,120,128,.24)
    green: Color(0xFF30D158),
    red: Color(0xFFFF453A),
    orange: Color(0xFFFF9F0A),
  );

  final bool isDark;
  final Color accent;
  final Color background;
  final Color card;
  final Color cardElevated;
  final Color label;
  final Color secondaryLabel;
  final Color tertiaryLabel;
  final Color separator;
  final Color fill;
  final Color green;
  final Color red;
  final Color orange;
}

// ---------------------------------------------------------------------------
// Type — SF scale. Display sizes carry slight positive tracking (optical
// size compensation); text sizes tighten. Desktop steps body/headline to 15.
// ---------------------------------------------------------------------------

class FDType {
  FDType._();

  static TextStyle _style(
    BuildContext context, {
    required double size,
    required double lineHeight,
    required FontWeight weight,
    required double letterSpacing,
  }) {
    return TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: FDColors.of(context).label,
      fontFamilyFallback: _fontFallback,
    );
  }

  static bool _desktop(BuildContext context) {
    final platform = Theme.of(context).platform;
    return platform == TargetPlatform.macOS ||
        platform == TargetPlatform.windows ||
        platform == TargetPlatform.linux;
  }

  static TextStyle largeTitle(BuildContext context) => _style(
    context,
    size: 34,
    lineHeight: 41,
    weight: FontWeight.w700,
    letterSpacing: 0.37,
  );

  static TextStyle title1(BuildContext context) => _style(
    context,
    size: 28,
    lineHeight: 34,
    weight: FontWeight.w700,
    letterSpacing: 0.36,
  );

  static TextStyle title2(BuildContext context) => _style(
    context,
    size: 22,
    lineHeight: 28,
    weight: FontWeight.w700,
    letterSpacing: 0.35,
  );

  static TextStyle title3(BuildContext context) => _style(
    context,
    size: 20,
    lineHeight: 25,
    weight: FontWeight.w600,
    letterSpacing: 0.38,
  );

  static TextStyle headline(BuildContext context) => _desktop(context)
      ? _style(
          context,
          size: 15,
          lineHeight: 20,
          weight: FontWeight.w600,
          letterSpacing: -0.24,
        )
      : _style(
          context,
          size: 17,
          lineHeight: 22,
          weight: FontWeight.w600,
          letterSpacing: -0.43,
        );

  static TextStyle body(BuildContext context) => _desktop(context)
      ? _style(
          context,
          size: 15,
          lineHeight: 20,
          weight: FontWeight.w400,
          letterSpacing: -0.24,
        )
      : _style(
          context,
          size: 17,
          lineHeight: 22,
          weight: FontWeight.w400,
          letterSpacing: -0.43,
        );

  static TextStyle callout(BuildContext context) => _style(
    context,
    size: 16,
    lineHeight: 21,
    weight: FontWeight.w400,
    letterSpacing: -0.32,
  );

  static TextStyle subhead(BuildContext context) => _style(
    context,
    size: 15,
    lineHeight: 20,
    weight: FontWeight.w400,
    letterSpacing: -0.24,
  );

  static TextStyle footnote(BuildContext context) => _style(
    context,
    size: 13,
    lineHeight: 18,
    weight: FontWeight.w400,
    letterSpacing: -0.08,
  );

  static TextStyle caption(BuildContext context) => _style(
    context,
    size: 12,
    lineHeight: 16,
    weight: FontWeight.w400,
    letterSpacing: 0,
  );

  static TextStyle caption2(BuildContext context) => _style(
    context,
    size: 11,
    lineHeight: 13,
    weight: FontWeight.w400,
    letterSpacing: 0.07,
  );
}

// ---------------------------------------------------------------------------
// Glass
// ---------------------------------------------------------------------------

/// Saturation boost for content passing under glass surfaces.
const double _saturation = 1.8;
const List<double> _saturationMatrix = <double>[
  0.2126 + 0.7874 * _saturation, 0.7152 - 0.7152 * _saturation,
  0.0722 - 0.0722 * _saturation, 0, 0, //
  0.2126 - 0.2126 * _saturation, 0.7152 + 0.2848 * _saturation,
  0.0722 - 0.0722 * _saturation, 0, 0, //
  0.2126 - 0.2126 * _saturation, 0.7152 - 0.7152 * _saturation,
  0.0722 + 0.9278 * _saturation, 0, 0, //
  0, 0, 0, 1, 0,
];

/// Hairline edge highlight for glass surfaces, brightest at the top.
class _SpecularEdgePainter extends CustomPainter {
  const _SpecularEdgePainter({required this.radius, required this.isDark});

  final double radius;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final rrect = RRect.fromRectAndRadius(
      rect.deflate(0.5),
      Radius.circular(radius),
    );
    final top = isDark ? 0.45 : 0.85;
    final side = isDark ? 0.14 : 0.35;
    final bottom = isDark ? 0.20 : 0.45;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1
      ..shader = ui.Gradient.linear(
        rect.topCenter,
        rect.bottomCenter,
        <Color>[
          Colors.white.withOpacity(top),
          Colors.white.withOpacity(side),
          Colors.white.withOpacity(bottom),
        ],
        const <double>[0, 0.55, 1],
      );
    canvas.drawRRect(rrect, paint);
  }

  @override
  bool shouldRepaint(_SpecularEdgePainter old) =>
      old.radius != radius || old.isDark != isDark;
}

/// Glass surface: backdrop blur, translucent fill, edge highlight, shadow.
/// Use on the functional layer only, not on content cards.
class GlassSurface extends StatelessWidget {
  const GlassSurface({
    super.key,
    required this.child,
    this.radius = 28,
    this.padding,
    this.tint,
    this.shadow = true,
  });

  final Widget child;
  final double radius;
  final EdgeInsetsGeometry? padding;

  /// Optional colour washed into the glass (rendered translucent). Leave
  /// null for neutral glass; pass the accent for a prominent glass control.
  final Color? tint;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    // Increased-contrast / reduced-transparency settings get an opaque
    // surface: legibility wins over the material effect.
    final opaque = MediaQuery.highContrastOf(context);
    final fill = opaque
        ? (tint ?? colors.cardElevated)
        : tint != null
        ? tint!.withOpacity(0.65)
        : colors.isDark
        ? const Color(0xFF1C1C1E).withOpacity(0.55)
        : Colors.white.withOpacity(0.55);
    final borderRadius = BorderRadius.circular(radius);

    Widget surface = ClipRRect(
      borderRadius: borderRadius,
      clipBehavior: Clip.antiAlias,
      child: BackdropFilter(
        filter: opaque
            ? ui.ImageFilter.blur(sigmaX: 0, sigmaY: 0)
            : ui.ImageFilter.compose(
                outer: const ColorFilter.matrix(_saturationMatrix),
                inner: ui.ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              ),
        child: Stack(
          children: <Widget>[
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: fill,
                  borderRadius: borderRadius,
                ),
              ),
            ),
            // Light pooling along the top of the glass, falling off fast.
            Positioned.fill(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: borderRadius,
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: const Alignment(0, 0.4),
                    colors: <Color>[
                      Colors.white.withOpacity(colors.isDark ? 0.10 : 0.22),
                      Colors.white.withOpacity(0),
                    ],
                  ),
                ),
              ),
            ),
            Padding(padding: padding ?? EdgeInsets.zero, child: child),
            Positioned.fill(
              child: IgnorePointer(
                child: CustomPaint(
                  painter: _SpecularEdgePainter(
                    radius: radius,
                    isDark: colors.isDark,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (!shadow) return surface;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(colors.isDark ? 0.40 : 0.08),
            blurRadius: 32,
            spreadRadius: -4,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: surface,
    );
  }
}

// ---------------------------------------------------------------------------
// Press physics
// ---------------------------------------------------------------------------

/// Press-scale wrapper. Honours the system reduce-motion setting.
class FDPressable extends StatefulWidget {
  const FDPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.scale = FDMotion.pressScale,
  });

  final Widget child;
  final VoidCallback? onTap;
  final double scale;

  @override
  State<FDPressable> createState() => _FDPressableState();
}

class _FDPressableState extends State<FDPressable>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: FDMotion.pressDown,
    reverseDuration: FDMotion.pressUp,
  );
  late final Animation<double> _scale = Tween<double>(
    begin: 1,
    end: widget.scale,
  ).animate(CurvedAnimation(parent: _controller, curve: FDMotion.curve));

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _down(TapDownDetails _) {
    if (widget.onTap == null || MediaQuery.disableAnimationsOf(context)) {
      return;
    }
    _controller.forward();
  }

  void _release() {
    if (_controller.status != AnimationStatus.dismissed) {
      _controller.reverse();
    }
  }

  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Semantics(
      button: true,
      enabled: widget.onTap != null,
      onTap: widget.onTap,
      child: FocusableActionDetector(
        enabled: widget.onTap != null,
        onShowFocusHighlight: (focused) =>
            setState(() => _focused = focused),
        actions: <Type, Action<Intent>>{
          ActivateIntent: CallbackAction<ActivateIntent>(
            onInvoke: (_) => widget.onTap?.call(),
          ),
        },
        child: MouseRegion(
          cursor: widget.onTap == null
              ? MouseCursor.defer
              : SystemMouseCursors.click,
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: _down,
            onTapUp: (_) => _release(),
            onTapCancel: _release,
            onTap: widget.onTap,
            child: AnimatedBuilder(
              animation: _scale,
              builder: (context, child) =>
                  Transform.scale(scale: _scale.value, child: child),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(999),
                  border: _focused
                      ? Border.all(color: colors.accent, width: 2)
                      : null,
                ),
                child: widget.child,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Buttons
// ---------------------------------------------------------------------------

double get _buttonHeight => _isDesktopPlatform ? 44 : 52;

class GlassIconButton extends StatelessWidget {
  const GlassIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.prominent = false,
    this.size = 44,
    this.semanticLabel,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final bool prominent;
  final double size;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final enabled = onPressed != null;
    final glyph = Icon(
      icon,
      size: 20,
      color: prominent ? Colors.white : colors.label,
    );

    final Widget disc = prominent
        ? DecoratedBox(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: colors.accent,
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withOpacity(colors.isDark ? 0.40 : 0.09),
                  blurRadius: 24,
                  spreadRadius: -6,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Stack(
              children: <Widget>[
                SizedBox(
                  width: size,
                  height: size,
                  child: Center(child: glyph),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: CustomPaint(
                      painter: _SpecularEdgePainter(
                        radius: size / 2,
                        isDark: colors.isDark,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          )
        : GlassSurface(
            radius: size / 2,
            child: SizedBox(
              width: size,
              height: size,
              child: Center(child: glyph),
            ),
          );

    Widget button = FDPressable(onTap: onPressed, child: disc);
    if (!enabled) button = Opacity(opacity: 0.4, child: button);
    button = Semantics(
      button: true,
      enabled: enabled,
      label: semanticLabel ?? tooltip,
      onTap: onPressed,
      child: button,
    );
    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}

class FDPrimaryButton extends StatelessWidget {
  const FDPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  /// Full-width when true; otherwise the capsule hugs its label.
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final enabled = onPressed != null;
    final foreground = enabled ? Colors.white : colors.tertiaryLabel;

    final content = Container(
      height: _buttonHeight,
      padding: const EdgeInsets.symmetric(horizontal: 22),
      decoration: BoxDecoration(
        color: enabled ? colors.accent : colors.fill,
        borderRadius: BorderRadius.circular(FDRadius.capsule),
      ),
      child: Row(
        mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          if (icon != null) ...<Widget>[
            Icon(icon, size: 18, color: foreground),
            const SizedBox(width: 8),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: FDType.headline(context).copyWith(color: foreground),
            ),
          ),
        ],
      ),
    );

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      child: FDPressable(
        onTap: onPressed,
        child: expanded
            ? SizedBox(width: double.infinity, child: content)
            : content,
      ),
    );
  }
}

class FDSecondaryButton extends StatelessWidget {
  const FDSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final enabled = onPressed != null;
    final foreground = enabled ? colors.accent : colors.tertiaryLabel;

    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      onTap: onPressed,
      child: FDPressable(
        onTap: onPressed,
        child: Container(
          height: _buttonHeight,
          padding: const EdgeInsets.symmetric(horizontal: 22),
          decoration: BoxDecoration(
            color: colors.fill,
            borderRadius: BorderRadius.circular(FDRadius.capsule),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              if (icon != null) ...<Widget>[
                Icon(icon, size: 18, color: foreground),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: FDType.headline(context).copyWith(color: foreground),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Grouped content
// ---------------------------------------------------------------------------

/// Inset grouped list: quiet footnote header, one card, hairlines inset to
/// the text column, optional footnote footer.
class FDGroupedCard extends StatelessWidget {
  const FDGroupedCard({
    super.key,
    required this.children,
    this.header,
    this.footer,
  });

  final List<Widget> children;
  final String? header;
  final String? footer;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i++) {
      if (i > 0) {
        rows.add(
          Divider(
            height: 0.5,
            thickness: 0.5,
            indent: 16,
            color: colors.separator,
          ),
        );
      }
      rows.add(children[i]);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (header != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            child: Text(
              header!,
              style: FDType.footnote(context)
                  .copyWith(color: colors.secondaryLabel),
            ),
          ),
        DecoratedBox(
          decoration: BoxDecoration(
            color: colors.card,
            borderRadius: BorderRadius.circular(FDRadius.card),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(FDRadius.card),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
        if (footer != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              footer!,
              style: FDType.footnote(context)
                  .copyWith(color: colors.secondaryLabel),
            ),
          ),
      ],
    );
  }
}

class FDListRow extends StatelessWidget {
  const FDListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.onTap,
    this.titleColor,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? titleColor;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    final row = ConstrainedBox(
      constraints: BoxConstraints(minHeight: _isDesktopPlatform ? 44 : 52),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: <Widget>[
            if (leading != null) ...<Widget>[
              leading!,
              const SizedBox(width: 12),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  Text(
                    title,
                    style: FDType.body(context)
                        .copyWith(color: titleColor ?? colors.label),
                  ),
                  if (subtitle != null) ...<Widget>[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: FDType.footnote(context)
                          .copyWith(color: colors.secondaryLabel),
                    ),
                  ],
                ],
              ),
            ),
            if (trailing != null) ...<Widget>[
              const SizedBox(width: 12),
              trailing!,
            ],
          ],
        ),
      ),
    );

    if (onTap == null) return row;
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: Colors.transparent,
        highlightColor: colors.fill,
        hoverColor: colors.fill.withOpacity(colors.isDark ? 0.16 : 0.07),
        child: row,
      ),
    );
  }
}

class FDLargeTitleHeader extends StatelessWidget {
  const FDLargeTitleHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Text(title, style: FDType.largeTitle(context)),
              if (subtitle != null) ...<Widget>[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: FDType.subhead(context)
                      .copyWith(color: colors.secondaryLabel),
                ),
              ],
            ],
          ),
        ),
        if (trailing != null) ...<Widget>[const SizedBox(width: 16), trailing!],
      ],
    );
  }
}

// ---------------------------------------------------------------------------
// Search
// ---------------------------------------------------------------------------

class FDSearchField extends StatefulWidget {
  const FDSearchField({
    super.key,
    this.controller,
    this.hintText,
    this.onChanged,
    this.onSubmitted,
    this.focusNode,
  });

  final TextEditingController? controller;
  final String? hintText;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;

  @override
  State<FDSearchField> createState() => _FDSearchFieldState();
}

class _FDSearchFieldState extends State<FDSearchField> {
  TextEditingController? _ownController;
  TextEditingController get _controller =>
      widget.controller ?? (_ownController ??= TextEditingController());

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
  }

  @override
  void didUpdateWidget(FDSearchField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _ownController)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
  }

  @override
  void dispose() {
    (widget.controller ?? _ownController)?.removeListener(_onText);
    _ownController?.dispose();
    super.dispose();
  }

  void _onText() {
    if (mounted) setState(() {});
  }

  void _clear() {
    _controller.clear();
    widget.onChanged?.call('');
  }

  @override
  Widget build(BuildContext context) {
    final colors = FDColors.of(context);
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: colors.fill,
        borderRadius: BorderRadius.circular(FDRadius.capsule),
      ),
      child: Row(
        children: <Widget>[
          Icon(Icons.search, size: 20, color: colors.secondaryLabel),
          const SizedBox(width: 8),
          Expanded(
            child: TextField(
              controller: _controller,
              focusNode: widget.focusNode,
              onChanged: widget.onChanged,
              onSubmitted: widget.onSubmitted,
              textInputAction: TextInputAction.search,
              cursorColor: colors.accent,
              style: FDType.body(context),
              decoration: InputDecoration(
                isDense: true,
                filled: false,
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.zero,
                hintText: widget.hintText,
                hintStyle: FDType.body(context)
                    .copyWith(color: colors.secondaryLabel),
              ),
            ),
          ),
          if (_controller.text.isNotEmpty)
            Semantics(
              button: true,
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: _clear,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8),
                  child: Icon(
                    Icons.cancel,
                    size: 18,
                    color: colors.tertiaryLabel,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// Theme
// ---------------------------------------------------------------------------

class FDTheme {
  FDTheme._();

  static ThemeData light({
    List<ThemeExtension<dynamic>> extensions =
        const <ThemeExtension<dynamic>>[],
  }) => _build(FDColors.light, extensions);

  static ThemeData dark({
    List<ThemeExtension<dynamic>> extensions =
        const <ThemeExtension<dynamic>>[],
  }) => _build(FDColors.dark, extensions);

  static ThemeData _build(
    FDColors c,
    List<ThemeExtension<dynamic>> extensions,
  ) {
    final desktop = _isDesktopPlatform;
    final brightness = c.isDark ? Brightness.dark : Brightness.light;

    TextStyle ts(
      double size,
      double lineHeight,
      FontWeight weight,
      double letterSpacing, [
      Color? color,
    ]) => TextStyle(
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      letterSpacing: letterSpacing,
      color: color ?? c.label,
      fontFamilyFallback: _fontFallback,
    );

    final largeTitle = ts(34, 41, FontWeight.w700, 0.37);
    final title1 = ts(28, 34, FontWeight.w700, 0.36);
    final title2 = ts(22, 28, FontWeight.w700, 0.35);
    final title3 = ts(20, 25, FontWeight.w600, 0.38);
    final headline = desktop
        ? ts(15, 20, FontWeight.w600, -0.24)
        : ts(17, 22, FontWeight.w600, -0.43);
    final body = desktop
        ? ts(15, 20, FontWeight.w400, -0.24)
        : ts(17, 22, FontWeight.w400, -0.43);
    final callout = ts(16, 21, FontWeight.w400, -0.32);
    final subhead = ts(15, 20, FontWeight.w400, -0.24);
    final footnote = ts(13, 18, FontWeight.w400, -0.08, c.secondaryLabel);
    final caption = ts(12, 16, FontWeight.w400, 0, c.secondaryLabel);

    final capsule = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(FDRadius.capsule),
    );
    final buttonPadding = const EdgeInsets.symmetric(
      horizontal: 20,
      vertical: 12,
    );
    final buttonMinSize = Size(0, desktop ? 44 : 48);

    OutlineInputBorder fieldBorder([Color? side, double width = 0]) =>
        OutlineInputBorder(
          borderRadius: BorderRadius.circular(FDRadius.field),
          borderSide: side == null
              ? BorderSide.none
              : BorderSide(color: side, width: width),
        );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      fontFamilyFallback: _fontFallback,
      visualDensity: VisualDensity.comfortable,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      cardColor: c.card,
      dividerColor: c.separator,
      hintColor: c.tertiaryLabel,
      primaryColor: c.accent,
      hoverColor: c.fill,
      splashColor: c.accent.withOpacity(0.08),
      highlightColor: c.fill,
      colorScheme: ColorScheme(
        brightness: brightness,
        primary: c.accent,
        onPrimary: Colors.white,
        secondary: c.accent,
        onSecondary: Colors.white,
        tertiary: c.green,
        onTertiary: Colors.white,
        error: c.red,
        onError: Colors.white,
        surface: c.card,
        onSurface: c.label,
        surfaceContainerLowest: c.isDark ? c.background : c.card,
        surfaceContainerLow: c.card,
        surfaceContainer: c.card,
        surfaceContainerHigh: c.cardElevated,
        surfaceContainerHighest: c.cardElevated,
        onSurfaceVariant: c.secondaryLabel,
        outline: c.tertiaryLabel,
        outlineVariant: c.separator,
        inverseSurface: c.label,
        onInverseSurface: c.background,
        inversePrimary: FDColors.dark.accent,
        shadow: Colors.black,
        scrim: Colors.black,
      ),
      textTheme: TextTheme(
        displayLarge: largeTitle,
        displayMedium: title1,
        displaySmall: title2,
        headlineLarge: title1,
        headlineMedium: title2,
        headlineSmall: title3,
        titleLarge: title2,
        titleMedium: headline,
        titleSmall: subhead.copyWith(fontWeight: FontWeight.w600),
        bodyLarge: body,
        bodyMedium: body,
        bodySmall: footnote.copyWith(color: c.label),
        labelLarge: headline,
        labelMedium: footnote.copyWith(
          color: c.label,
          fontWeight: FontWeight.w600,
        ),
        labelSmall: caption,
      ),
      primaryTextTheme: TextTheme(
        titleLarge: headline.copyWith(color: Colors.white),
        bodyMedium: body.copyWith(color: Colors.white),
      ),
      iconTheme: IconThemeData(color: c.label, size: 22),
      primaryIconTheme: const IconThemeData(color: Colors.white, size: 22),
      appBarTheme: AppBarTheme(
        backgroundColor: Colors.transparent,
        foregroundColor: c.label,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        shadowColor: Colors.transparent,
        centerTitle: false,
        titleTextStyle: headline,
        iconTheme: IconThemeData(color: c.label, size: 22),
        actionsIconTheme: IconThemeData(color: c.label, size: 22),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: c.fill,
          disabledForegroundColor: c.tertiaryLabel,
          elevation: 0,
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          textStyle: headline,
          shape: capsule,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: c.accent,
          foregroundColor: Colors.white,
          disabledBackgroundColor: c.fill,
          disabledForegroundColor: c.tertiaryLabel,
          elevation: 0,
          shadowColor: Colors.transparent,
          surfaceTintColor: Colors.transparent,
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          textStyle: headline,
          shape: capsule,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          backgroundColor: c.fill,
          foregroundColor: c.accent,
          disabledForegroundColor: c.tertiaryLabel,
          side: BorderSide.none,
          minimumSize: buttonMinSize,
          padding: buttonPadding,
          textStyle: headline,
          shape: capsule,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: c.accent,
          disabledForegroundColor: c.tertiaryLabel,
          minimumSize: buttonMinSize,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          textStyle: headline,
          shape: capsule,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          foregroundColor: c.label,
          disabledForegroundColor: c.tertiaryLabel,
          minimumSize: const Size(44, 44),
          iconSize: 22,
          shape: const CircleBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: c.fill,
        isDense: true,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        hintStyle: body.copyWith(color: c.tertiaryLabel),
        labelStyle: subhead.copyWith(color: c.secondaryLabel),
        floatingLabelStyle: footnote.copyWith(color: c.accent),
        helperStyle: footnote,
        errorStyle: footnote.copyWith(color: c.red),
        prefixIconColor: c.secondaryLabel,
        suffixIconColor: c.secondaryLabel,
        border: fieldBorder(),
        enabledBorder: fieldBorder(),
        disabledBorder: fieldBorder(),
        focusedBorder: fieldBorder(c.accent, 2),
        errorBorder: fieldBorder(c.red, 1),
        focusedErrorBorder: fieldBorder(c.red, 2),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.all<Color?>(Colors.white),
        trackColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected)
              ? c.green
              : const Color(0xFF787880).withOpacity(c.isDark ? 0.36 : 0.32),
        ),
        trackOutlineColor: WidgetStateProperty.all<Color?>(Colors.transparent),
        trackOutlineWidth: WidgetStateProperty.all<double?>(0),
        splashRadius: desktop ? 0 : kRadialReactionRadius,
      ),
      checkboxTheme: CheckboxThemeData(
        splashRadius: 0,
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected) ? c.accent : null,
        ),
        checkColor: WidgetStateProperty.all<Color?>(Colors.white),
        side: BorderSide(color: c.tertiaryLabel, width: 1.5),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
      radioTheme: RadioThemeData(
        fillColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => states.contains(WidgetState.selected) ? c.accent : null,
        ),
        splashRadius: desktop ? 0 : kRadialReactionRadius,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: c.accent,
        inactiveTrackColor: c.fill,
        thumbColor: Colors.white,
        overlayColor: c.accent.withOpacity(0.12),
        trackHeight: 4,
        thumbShape: const RoundSliderThumbShape(
          enabledThumbRadius: 14,
          elevation: 2,
          pressedElevation: 4,
        ),
        overlayShape: const RoundSliderOverlayShape(overlayRadius: 24),
        valueIndicatorColor: c.cardElevated,
        valueIndicatorTextStyle: footnote.copyWith(color: c.label),
      ),
      dialogTheme: DialogTheme(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 24,
        shadowColor: Colors.black.withOpacity(c.isDark ? 0.6 : 0.18),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FDRadius.sheet),
        ),
        titleTextStyle: title3,
        contentTextStyle: body,
        actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        modalElevation: 0,
        showDragHandle: true,
        dragHandleColor: c.tertiaryLabel,
        dragHandleSize: const Size(36, 5),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(FDRadius.sheet),
          ),
        ),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: c.cardElevated,
        surfaceTintColor: Colors.transparent,
        elevation: 12,
        shadowColor: Colors.black.withOpacity(c.isDark ? 0.5 : 0.14),
        textStyle: body,
        labelTextStyle: WidgetStateProperty.all<TextStyle?>(body),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      ),
      menuTheme: MenuThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(c.cardElevated),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(
            Colors.transparent,
          ),
          elevation: const WidgetStatePropertyAll<double>(12),
          shadowColor: WidgetStatePropertyAll<Color>(
            Colors.black.withOpacity(c.isDark ? 0.5 : 0.14),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
          padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
            EdgeInsets.symmetric(vertical: 6),
          ),
        ),
      ),
      menuBarTheme: MenuBarThemeData(
        style: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(c.background),
          surfaceTintColor: const WidgetStatePropertyAll<Color>(
            Colors.transparent,
          ),
          elevation: const WidgetStatePropertyAll<double>(0),
        ),
      ),
      dividerTheme: DividerThemeData(color: c.separator, thickness: 0.5),
      listTileTheme: ListTileThemeData(
        iconColor: c.secondaryLabel,
        textColor: c.label,
        tileColor: Colors.transparent,
        selectedTileColor: c.fill,
        selectedColor: c.accent,
        minTileHeight: desktop ? 44 : 52,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        titleTextStyle: body,
        subtitleTextStyle: footnote,
        leadingAndTrailingTextStyle: subhead.copyWith(color: c.secondaryLabel),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(FDRadius.smallControl),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: c.fill,
        selectedColor: c.accent.withOpacity(0.16),
        disabledColor: c.fill,
        checkmarkColor: c.accent,
        labelStyle: subhead,
        secondaryLabelStyle: subhead.copyWith(color: c.accent),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        side: BorderSide.none,
        shape: capsule,
        showCheckmark: false,
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: c.isDark
            ? c.cardElevated.withOpacity(0.94)
            : c.label.withOpacity(0.92),
        contentTextStyle: body.copyWith(color: Colors.white),
        actionTextColor: FDColors.dark.accent,
        disabledActionTextColor: c.tertiaryLabel,
        elevation: 8,
        behavior: SnackBarBehavior.floating,
        insetPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      scrollbarTheme: ScrollbarThemeData(
        thickness: WidgetStateProperty.resolveWith<double?>(
          (states) =>
              states.contains(WidgetState.hovered) ||
                  states.contains(WidgetState.dragged)
              ? 8
              : 5,
        ),
        radius: const Radius.circular(99),
        thumbColor: WidgetStateProperty.resolveWith<Color?>(
          (states) => c.tertiaryLabel.withOpacity(
            states.contains(WidgetState.dragged)
                ? 0.9
                : states.contains(WidgetState.hovered)
                ? 0.7
                : 0.45,
          ),
        ),
        trackColor: WidgetStateProperty.all<Color?>(Colors.transparent),
        trackBorderColor: WidgetStateProperty.all<Color?>(Colors.transparent),
        crossAxisMargin: 2,
        mainAxisMargin: 2,
      ),
      tabBarTheme: TabBarTheme(
        labelColor: c.label,
        unselectedLabelColor: c.secondaryLabel,
        labelStyle: subhead.copyWith(fontWeight: FontWeight.w600),
        unselectedLabelStyle: subhead,
        indicatorColor: c.accent,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: c.separator,
        splashFactory: NoSplash.splashFactory,
      ),
      bottomNavigationBarTheme: BottomNavigationBarThemeData(
        backgroundColor: c.card,
        selectedItemColor: c.accent,
        unselectedItemColor: c.secondaryLabel,
        elevation: 0,
        type: BottomNavigationBarType.fixed,
        selectedLabelStyle: caption.copyWith(color: c.accent),
        unselectedLabelStyle: caption,
        showUnselectedLabels: true,
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: c.card,
        surfaceTintColor: Colors.transparent,
        indicatorColor: c.fill,
        elevation: 0,
        height: 64,
        labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>(
          (states) => caption.copyWith(
            color: states.contains(WidgetState.selected)
                ? c.accent
                : c.secondaryLabel,
          ),
        ),
        iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>(
          (states) => IconThemeData(
            size: 22,
            color: states.contains(WidgetState.selected)
                ? c.accent
                : c.secondaryLabel,
          ),
        ),
      ),
      tooltipTheme: TooltipThemeData(
        waitDuration: const Duration(milliseconds: 600),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        textStyle: footnote.copyWith(color: Colors.white),
        decoration: BoxDecoration(
          color: (c.isDark ? c.cardElevated : c.label).withOpacity(0.94),
          borderRadius: BorderRadius.circular(10),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: c.accent,
        linearTrackColor: c.fill,
        circularTrackColor: c.fill,
        refreshBackgroundColor: c.card,
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith<Color?>(
            (states) => states.contains(WidgetState.selected) ? c.card : c.fill,
          ),
          foregroundColor: WidgetStatePropertyAll<Color>(c.label),
          side: const WidgetStatePropertyAll<BorderSide>(BorderSide.none),
          textStyle: WidgetStatePropertyAll<TextStyle>(
            subhead.copyWith(fontWeight: FontWeight.w600),
          ),
          shape: WidgetStatePropertyAll<OutlinedBorder>(capsule),
        ),
      ),
      dropdownMenuTheme: DropdownMenuThemeData(
        textStyle: body,
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: c.fill,
          isDense: true,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          border: fieldBorder(),
          enabledBorder: fieldBorder(),
          focusedBorder: fieldBorder(c.accent, 2),
        ),
        menuStyle: MenuStyle(
          backgroundColor: WidgetStatePropertyAll<Color>(c.cardElevated),
          shape: WidgetStatePropertyAll<OutlinedBorder>(
            RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
      ),
      badgeTheme: BadgeThemeData(
        backgroundColor: c.red,
        textColor: Colors.white,
        textStyle: caption.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: <TargetPlatform, PageTransitionsBuilder>{
          TargetPlatform.iOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.macOS: CupertinoPageTransitionsBuilder(),
          TargetPlatform.android: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.windows: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.linux: FadeUpwardsPageTransitionsBuilder(),
          TargetPlatform.fuchsia: FadeUpwardsPageTransitionsBuilder(),
        },
      ),
      extensions: extensions,
    );
  }
}
