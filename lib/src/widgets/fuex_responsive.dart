import 'package:flutter/widgets.dart';

/// Central logic for screen size and responsive scaling metrics (.w, .h, .sp, .sw, .sh).
class FuexResponsive {
  static Size screenSize = const Size(390, 844); // Default mobile size
  static Size designSize = const Size(390, 844);

  static void init(BuildContext context, {Size defaultDesignSize = const Size(390, 844)}) {
    final mediaQuery = MediaQuery.maybeSizeOf(context);
    if (mediaQuery != null) {
      screenSize = mediaQuery;
    }
    designSize = defaultDesignSize;
  }
}

/// Extension for integer/double numbers to easily convert into proportional responsive sizes.
extension FuexResponsiveExt on num {
  /// Screen width percentage (e.g. 50.sw = 50% of screen width)
  double get sw => FuexResponsive.screenSize.width * (this / 100);
  
  /// Screen height percentage
  double get sh => FuexResponsive.screenSize.height * (this / 100);
  
  /// Adaptive width scaled from design base (default 390px)
  double get w => (this / FuexResponsive.designSize.width) * FuexResponsive.screenSize.width;
  
  /// Adaptive height scaled from design base (default 844px)
  double get h => (this / FuexResponsive.designSize.height) * FuexResponsive.screenSize.height;
  
  /// Scaled SP (Scale-independent pixels) for Text sizes based on screen width aspect ratio
  double get sp => this * (FuexResponsive.screenSize.width / FuexResponsive.designSize.width);
}

/// A wrapper widget that conditionally renders layouts based on the current screen width.
class AdaptiveLayout extends StatelessWidget {
  final Widget mobile;
  final Widget? tablet;
  final Widget? desktop;
  final Widget? tv;

  const AdaptiveLayout({
    required this.mobile,
    this.tablet,
    this.desktop,
    this.tv,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    if (FuexResponsive.screenSize == const Size(390, 844)) {
      FuexResponsive.init(context); // Fail-safe initialization
    }
    
    final width = MediaQuery.sizeOf(context).width;

    if (width >= 1440 && tv != null) {
      return tv!;
    } else if (width >= 1024 && desktop != null) {
      return desktop!;
    } else if (width >= 600 && tablet != null) {
      return tablet!;
    }
    
    return mobile;
  }
}
