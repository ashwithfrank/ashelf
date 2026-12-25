/// Shared neo-brutalist building blocks.
library;

import 'package:flutter/material.dart';

import '../core/nav.dart';
import '../core/settings.dart';
import '../core/theme.dart';

/// Bordered box with a hard shadow. Presses "down" when tappable.
class NeoBox extends StatefulWidget {
  const NeoBox({
    super.key,
    required this.child,
    this.color,
    this.onTap,
    this.onLongPress,
    this.radius = 12,
    this.offset = 3,
    this.padding = EdgeInsets.zero,
  });

  final Widget child;
  final Color? color;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double radius;
  final double offset;
  final EdgeInsets padding;

  @override
  State<NeoBox> createState() => _NeoBoxState();
}

class _NeoBoxState extends State<NeoBox> {
  bool _down = false;

  void _press(bool v) => setState(() => _down = v);

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    final shift = _down ? widget.offset : 0.0;
    final box = AnimatedContainer(
      duration: const Duration(milliseconds: 70),
      transform: Matrix4.translationValues(shift, shift, 0),
      padding: widget.padding,
      decoration: BoxDecoration(
        color: widget.color ?? n.card,
        borderRadius: BorderRadius.circular(widget.radius),
        border: Border.all(color: n.line, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: n.shadow,
            offset: Offset(widget.offset - shift, widget.offset - shift),
          ),
        ],
      ),
      child: widget.child,
    );
    if (widget.onTap == null && widget.onLongPress == null) return box;
    return Semantics(
      button: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (_) => _press(true),
        onTapUp: (_) => _press(false),
        onTapCancel: () => _press(false),
        onTap: widget.onTap,
        onLongPress: widget.onLongPress,
        child: box,
      ),
    );
  }
}

class NeoIconButton extends StatelessWidget {
  const NeoIconButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onTap,
    this.active = false,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Tooltip(
      message: tooltip,
      child: NeoBox(
        radius: 10,
        offset: 2,
        color: active ? n.accent : null,
        onTap: onTap,
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icon, size: 22, color: active ? ink : n.line),
        ),
      ),
    );
  }
}

class NeoButton extends StatelessWidget {
  const NeoButton({super.key, required this.label, required this.onTap, this.icon});

  final String label;
  final VoidCallback onTap;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return NeoBox(
      color: context.neo.accent,
      radius: 10,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 20, color: ink),
            const SizedBox(width: 8),
          ],
          Text(label, style: body(16, ink, FontWeight.w700)),
        ],
      ),
    );
  }
}

class NeoChip extends StatelessWidget {
  const NeoChip({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Semantics(
      button: true,
      selected: selected,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? n.accent : n.card,
            border: Border.all(color: n.line, width: 2.5),
            borderRadius: BorderRadius.circular(99),
          ),
          child: Text(label, style: body(15, selected ? ink : n.line, FontWeight.w700)),
        ),
      ),
    );
  }
}

/// Horizontally scrolling type filter. Hidden when there is only one type.
class CategoryChips extends StatelessWidget {
  const CategoryChips({
    super.key,
    required this.categories,
    required this.selected,
    required this.onSelected,
  });

  final Set<String> categories;
  final String? selected;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final present = categoryPlurals.keys.where(categories.contains).toList();
    if (present.length < 2) return const SizedBox.shrink();
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        children: [
          NeoChip(label: 'All', selected: selected == null, onTap: () => onSelected(null)),
          for (final c in present) ...[
            const SizedBox(width: 8),
            NeoChip(label: categoryPlurals[c]!, selected: selected == c, onTap: () => onSelected(c)),
          ],
        ],
      ),
    );
  }
}

class Tag extends StatelessWidget {
  const Tag({super.key, required this.label, this.color});

  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      decoration: BoxDecoration(
        color: color ?? n.card,
        border: Border.all(color: n.line, width: 2),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label, style: body(12, color == null ? n.line : ink, FontWeight.w700)),
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile({super.key, required this.icon, required this.color});

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: color,
        border: Border.all(color: context.neo.line, width: 2.5),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, color: ink, size: 24),
    );
  }
}

/// Five books on a shelf, as on the website.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 38});
  final double size;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size(size, size), painter: _MarkPainter(context.neo.line));
}

class _MarkPainter extends CustomPainter {
  _MarkPainter(this.line);
  final Color line;

  // x, y, height, colour on a 40 x 40 grid
  static const _bars = <(double, double, double, Color)>[
    (4.0, 18.0, 16.0, kMustard),
    (11.0, 10.0, 24.0, kSky),
    (18.0, 14.0, 20.0, kMint),
    (25.0, 6.0, 28.0, kPink),
    (32.0, 16.0, 18.0, kLilac),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 40;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 * s
      ..color = line;
    void box(Rect r, Color c) {
      final rr = RRect.fromRectAndRadius(r, Radius.circular(1.5 * s));
      canvas.drawRRect(rr, Paint()..color = c);
      canvas.drawRRect(rr, stroke);
    }

    for (final b in _bars) {
      box(Rect.fromLTWH(b.$1 * s, b.$2 * s, 5 * s, b.$3 * s), b.$4);
    }
    box(Rect.fromLTWH(2 * s, 34 * s, 36 * s, 4 * s), chalk);
  }

  @override
  bool shouldRepaint(_MarkPainter old) => old.line != line;
}

/// Library header: brand, theme toggle and a search box that opens Search.
class AppTop extends StatelessWidget {
  const AppTop({super.key});

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: n.line, width: 2.5)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
          child: Column(
            children: [
              Row(
                children: [
                  const BrandMark(),
                  const SizedBox(width: 10),
                  Text('Ashelf', style: head(32, n.line)),
                  const Spacer(),
                  NeoIconButton(
                    icon: dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                    tooltip: 'Switch theme',
                    onTap: () => Settings.instance
                        .setThemeMode(dark ? ThemeMode.light : ThemeMode.dark),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              NeoBox(
                offset: 4,
                onTap: () => navTab.value = 1,
                child: SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Icon(Icons.search, color: n.line),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Search a subject, unit or year',
                            overflow: TextOverflow.ellipsis, style: body(16, n.mute)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Back button, title and path line for inner screens.
class NeoHeader extends StatelessWidget {
  const NeoHeader({super.key, required this.title, this.crumb});

  final String title;
  final String? crumb;

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        NeoIconButton(
          icon: Icons.arrow_back_rounded,
          tooltip: 'Back',
          onTap: () => Navigator.maybePop(context),
        ),
        const SizedBox(width: 14),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: head(30, n.line)),
              if (crumb != null) Text(crumb!, style: body(14, n.mute)),
            ],
          ),
        ),
      ],
    );
  }
}
