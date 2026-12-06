import 'package:flutter/material.dart';

import 'brand.dart';
import 'theme.dart';

/// The app mark as a small rounded tile. The source PNG has an opaque
/// off-white background, so it's framed like an app icon rather than placed
/// bare on the tinted header.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 30});

  /// Tile height in logical pixels; width follows the image's aspect ratio.
  final double size;

  @override
  Widget build(BuildContext context) {
    final brand = BrandColors.of(context);
    final radius = BorderRadius.circular(size * 0.26);
    // Decode at the physical size actually drawn: sharp on every screen
    // density without keeping the full-resolution bitmap in memory.
    final px = (size * MediaQuery.devicePixelRatioOf(context)).ceil();

    return Container(
      foregroundDecoration: BoxDecoration(
        borderRadius: radius,
        border: Border.all(color: brand.border),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Image.asset(
          logoAsset,
          height: size,
          cacheHeight: px,
          filterQuality: FilterQuality.medium,
          // Decorative: the wordmark or page title beside it is read out.
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
