import 'package:flutter/material.dart';

import '../data/app_state.dart';
import '../data/models.dart';
import '../theme.dart';

/// Diagonal-stripe placeholder used when an item has no photo yet.
class Skeleton extends StatelessWidget {
  const Skeleton({
    super.key,
    this.label,
    this.width,
    this.height,
    this.radius = 14,
    this.emphasized = false,
    this.dashed = false,
    this.fontSize = 11,
    this.stripeA = AppColors.skLight,
    this.stripeB = AppColors.skDark,
    this.labelColor,
  });

  final String? label;
  final double? width;
  final double? height;
  final double radius;
  final bool emphasized;
  final bool dashed;
  final double fontSize;
  final Color stripeA;
  final Color stripeB;
  final Color? labelColor;

  @override
  Widget build(BuildContext context) {
    Widget child = Container(
      width: width,
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: emphasized ? Border.all(color: AppColors.cocoa, width: 2) : null,
      ),
      child: label == null
          ? null
          : Text(label!,
              textAlign: TextAlign.center,
              style: AppText.mono(fontSize, color: labelColor ?? AppColors.cocoaFaded(.55))),
    );

    if (dashed) {
      return CustomPaint(painter: DashedBorderPainter(radius: radius), child: child);
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: CustomPaint(painter: _StripePainter(stripeA, stripeB), child: child),
    );
  }
}

/// A closet item's photo (or a labelled skeleton if it has none).
class ItemThumb extends StatelessWidget {
  const ItemThumb(this.item,
      {super.key, this.width, this.height, this.radius = 14, this.emphasized = false, this.fontSize = 11});

  final ClosetItem item;
  final double? width;
  final double? height;
  final double radius;
  final bool emphasized;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final bytes = item.imageBytes;
    if (bytes == null) {
      return Skeleton(
          label: item.name, width: width, height: height, radius: radius,
          emphasized: emphasized, fontSize: fontSize);
    }
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        border: emphasized ? Border.all(color: AppColors.cocoa, width: 2) : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.memory(bytes, fit: BoxFit.cover, gaplessPlayback: true),
    );
  }
}

class _StripePainter extends CustomPainter {
  const _StripePainter(this.a, this.b);

  final Color a;
  final Color b;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = a);
    final paint = Paint()
      ..color = b
      ..strokeWidth = 2.5;
    final span = size.width + size.height;
    for (double d = -size.height; d < span; d += 11) {
      canvas.drawLine(Offset(d, size.height), Offset(d + size.height, 0), paint);
    }
  }

  @override
  bool shouldRepaint(_StripePainter old) => old.a != a || old.b != b;
}

class DashedBorderPainter extends CustomPainter {
  const DashedBorderPainter({required this.radius, this.color, this.strokeWidth = 1.5});

  final double radius;
  final Color? color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(1));
    final paint = Paint()
      ..color = color ?? AppColors.cocoaFaded(.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final metric in path.computeMetrics()) {
      double d = 0;
      while (d < metric.length) {
        canvas.drawPath(metric.extractPath(d, d + 6), paint);
        d += 11;
      }
    }
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) =>
      old.radius != radius || old.color != color || old.strokeWidth != strokeWidth;
}

enum ChipStyle { outline, filled, accent }

class StyleChip extends StatelessWidget {
  const StyleChip(this.label,
      {super.key, this.style = ChipStyle.outline, this.fontSize = 13, this.dense = false, this.mono = false, this.onTap});

  final String label;
  final ChipStyle style;
  final double fontSize;
  final bool dense;
  final bool mono;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = switch (style) {
      ChipStyle.outline => (AppColors.surface, AppColors.cocoa),
      ChipStyle.filled => (AppColors.cocoa, AppColors.cream),
      ChipStyle.accent => (AppColors.rose, AppColors.cocoa),
    };
    final chip = Container(
      padding: dense
          ? const EdgeInsets.symmetric(horizontal: 9, vertical: 3)
          : const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        border: Border.all(color: AppColors.cocoa, width: 1.5),
        borderRadius: BorderRadius.circular(99),
      ),
      child: Text(label,
          style: mono
              ? AppText.mono(fontSize, color: fg)
              : AppText.body(fontSize, color: fg, weight: FontWeight.w500)),
    );
    if (onTap == null) return chip;
    return GestureDetector(onTap: onTap, child: chip);
  }
}

class BigButton extends StatelessWidget {
  const BigButton(this.label, {super.key, this.primary = false, this.accent = false, this.onTap});

  final String label;
  final bool primary;
  final bool accent;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final bg = primary ? AppColors.cocoa : (accent ? AppColors.rose : AppColors.surface);
    final fg = primary ? AppColors.rose : AppColors.cocoa;
    return Opacity(
      opacity: enabled ? 1 : .45,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: AppColors.cocoa, width: 2),
          borderRadius: BorderRadius.circular(16),
        ),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          child: Container(
            height: 54,
            alignment: Alignment.center,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(label,
                overflow: TextOverflow.ellipsis,
                style: AppText.body(16, color: fg, weight: FontWeight.w600)),
          ),
        ),
      ),
    );
  }
}

class RoundControl extends StatelessWidget {
  const RoundControl(this.icon, {super.key, this.active = true, this.filled = false, this.onTap, this.size = 52});

  final IconData icon;
  final bool active;
  final bool filled;
  final VoidCallback? onTap;
  final double size;

  @override
  Widget build(BuildContext context) {
    final borderColor = active ? AppColors.cocoa : AppColors.cocoaFaded(.25);
    final bg = filled ? AppColors.cocoa : AppColors.surface;
    final fg = filled ? AppColors.rose : (active ? AppColors.cocoa : AppColors.cocoaFaded(.4));
    return Material(
      color: bg,
      shape: CircleBorder(side: BorderSide(color: borderColor, width: 2)),
      child: InkWell(
        onTap: onTap,
        customBorder: const CircleBorder(),
        child: SizedBox(width: size, height: size, child: Icon(icon, size: size * .4, color: fg)),
      ),
    );
  }
}

/// Stacked preview of a saved look (top / bottom / shoes thumbnails).
class LookCard extends StatelessWidget {
  const LookCard({super.key, required this.state, required this.look, this.emphasized = false, this.footer, this.onTap, this.compact = false});

  final AppState state;
  final SavedLook look;
  final bool emphasized;
  final Widget? footer;
  final VoidCallback? onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final h = compact ? 34.0 : 44.0;
    Widget slot(String id, String fallback, double height) {
      final item = state.itemById(id);
      return item == null
          ? Skeleton(label: fallback, height: height, radius: 9, fontSize: 9)
          : ItemThumb(item, height: height, radius: 9, fontSize: 9);
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: emphasized ? AppColors.cocoa : AppColors.cocoaFaded(.25),
            width: emphasized ? 2 : 1.5,
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            slot(look.topId, 'top', h),
            const SizedBox(height: 5),
            slot(look.bottomId, 'bottom', h),
            const SizedBox(height: 5),
            slot(look.shoesId, 'shoes', h * .72),
            if (footer != null) ...[const SizedBox(height: 5), footer!],
          ],
        ),
      ),
    );
  }
}

void showToast(BuildContext context, String message) {
  ScaffoldMessenger.of(context)
    ..clearSnackBars()
    ..showSnackBar(SnackBar(
      backgroundColor: AppColors.cocoa,
      behavior: SnackBarBehavior.floating,
      content: Text(message, style: AppText.body(14, color: AppColors.cream)),
    ));
}
