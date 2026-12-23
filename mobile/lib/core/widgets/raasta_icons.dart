import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

/// Shared Lucide icon mappings and lightweight micro-animated icon widgets.
class RaastaIcons {
  RaastaIcons._();

  static IconData categoryIcon(String category, String title) {
    final text = '$category $title'.toLowerCase();
    if (text.contains('manhole') || text.contains('drain')) {
      return LucideIcons.circleDot;
    }
    if (text.contains('water') ||
        text.contains('rain') ||
        text.contains('flood')) {
      return LucideIcons.droplets;
    }
    if (text.contains('crack') || text.contains('edge')) {
      return LucideIcons.zap;
    }
    if (text.contains('gravel') ||
        text.contains('wear') ||
        text.contains('surface')) {
      return LucideIcons.layers;
    }
    if (text.contains('pothole')) {
      return LucideIcons.triangleAlert;
    }
    return LucideIcons.circleAlert;
  }
}

/// Spring-animated bottom navigation icon with scale bounce and smooth fade.
class AnimatedNavIcon extends StatelessWidget {
  const AnimatedNavIcon({
    super.key,
    required this.icon,
    required this.activeIcon,
    required this.selected,
    required this.color,
    this.size = 22,
  });

  final IconData icon;
  final IconData activeIcon;
  final bool selected;
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedScale(
      scale: selected ? 1.15 : 1.0,
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutBack,
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 180),
        transitionBuilder: (child, anim) => FadeTransition(
          opacity: anim,
          child: child,
        ),
        child: Icon(
          selected ? activeIcon : icon,
          key: ValueKey<bool>(selected),
          color: color,
          size: size,
        ),
      ),
    );
  }
}

/// Bundled offline Lottie animation badge with graceful fallback.
class RaastaLottieBadge extends StatelessWidget {
  const RaastaLottieBadge({
    super.key,
    required this.assetPath,
    this.size = 76,
    this.repeat = true,
  });

  final String assetPath;
  final double size;
  final bool repeat;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: Lottie.asset(
        assetPath,
        repeat: repeat,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => const SizedBox.shrink(),
      ),
    );
  }
}
