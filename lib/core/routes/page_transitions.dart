import 'package:flutter/material.dart';

/// PageTransitionType
///
/// Intent:
/// - Define available page transition animation types.
/// - Provides consistent transition options across the app.
///
/// Usage:
/// - Use with CustomPageRoute to specify transition type.
enum PageTransitionType {
  slideFromRight,
  slideFromLeft,
  slideFromBottom,
  slideFromTop,
  fadeIn,
  scaleIn,
  slideRightWithFade,
  slideLeftWithFade,
}

/// CustomPageRoute
///
/// Intent:
/// - Provides custom page transitions with enhanced animations.
/// - Supports multiple transition types with smooth curves.
/// - Maintains consistent timing and easing across the app.
///
/// Inputs:
/// - child: Widget to transition to.
/// - transitionType: Type of transition animation.
/// - duration: Animation duration (defaults to 300ms).
/// - reverseDuration: Reverse animation duration (defaults to 250ms).
/// - curve: Animation curve (defaults to Curves.easeOutCubic).
/// - reverseCurve: Reverse animation curve (defaults to Curves.easeInCubic).
///
/// Outputs:
/// - PageRoute with custom transition animation.
///
/// Side effects:
/// - Creates animated page transition when navigating.
class CustomPageRoute<T> extends PageRouteBuilder<T> {
  final Widget child;
  final PageTransitionType transitionType;
  final Curve curve;
  final Curve reverseCurve;

  CustomPageRoute({
    required this.child,
    this.transitionType = PageTransitionType.slideFromRight,
    super.transitionDuration = const Duration(milliseconds: 300),
    super.reverseTransitionDuration = const Duration(milliseconds: 250),
    this.curve = Curves.easeOutCubic,
    this.reverseCurve = Curves.easeInCubic,
    super.settings,
  }) : super(
          pageBuilder: (context, animation, secondaryAnimation) => child,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            return _buildTransition(
              context,
              animation,
              secondaryAnimation,
              child,
              transitionType,
              curve,
              reverseCurve,
            );
          },
        );

  /// _buildTransition
  ///
  /// Intent:
  /// - Build the appropriate transition animation based on type.
  /// - Handles both forward and reverse animations.
  ///
  /// Inputs:
  /// - context: Build context.
  /// - animation: Primary animation controller.
  /// - secondaryAnimation: Secondary animation for the previous page.
  /// - child: Widget being transitioned to.
  /// - type: Type of transition to build.
  /// - curve: Forward animation curve.
  /// - reverseCurve: Reverse animation curve.
  ///
  /// Outputs:
  /// - Widget with applied transition animation.
  ///
  /// Side effects:
  /// - Creates animated transition between pages.
  static Widget _buildTransition(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
    PageTransitionType type,
    Curve curve,
    Curve reverseCurve,
  ) {
    final curvedAnimation = CurvedAnimation(
      parent: animation,
      curve: curve,
      reverseCurve: reverseCurve,
    );

    switch (type) {
      case PageTransitionType.slideFromRight:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        );

      case PageTransitionType.slideFromLeft:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1.0, 0.0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        );

      case PageTransitionType.slideFromBottom:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, 1.0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        );

      case PageTransitionType.slideFromTop:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0.0, -1.0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: child,
        );

      case PageTransitionType.fadeIn:
        return FadeTransition(
          opacity: curvedAnimation,
          child: child,
        );

      case PageTransitionType.scaleIn:
        return ScaleTransition(
          scale: Tween<double>(
            begin: 0.8,
            end: 1.0,
          ).animate(curvedAnimation),
          child: FadeTransition(
            opacity: curvedAnimation,
            child: child,
          ),
        );

      case PageTransitionType.slideRightWithFade:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1.0, 0.0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: FadeTransition(
            opacity: curvedAnimation,
            child: child,
          ),
        );

      case PageTransitionType.slideLeftWithFade:
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(-1.0, 0.0),
            end: Offset.zero,
          ).animate(curvedAnimation),
          child: FadeTransition(
            opacity: curvedAnimation,
            child: child,
          ),
        );
    }
  }
}

/// PageTransitions
///
/// Intent:
/// - Utility class providing pre-configured page transitions.
/// - Simplifies creating common transition types.
/// - Maintains consistency across the app.
///
/// Usage:
/// - Use static methods to create specific transition types.
class PageTransitions {
  /// slideFromRight
  ///
  /// Intent:
  /// - Create enhanced slide from right transition (iOS-style).
  /// - Uses smooth easing curves for natural feel.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with slide from right animation.
  ///
  /// Side effects:
  /// - Creates smooth slide transition from right edge.
  static PageRoute<T> slideFromRight<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.slideFromRight,
      settings: settings,
    );
  }

  /// slideFromLeft
  ///
  /// Intent:
  /// - Create slide from left transition for back navigation feel.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with slide from left animation.
  ///
  /// Side effects:
  /// - Creates smooth slide transition from left edge.
  static PageRoute<T> slideFromLeft<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.slideFromLeft,
      settings: settings,
    );
  }

  /// slideFromBottom
  ///
  /// Intent:
  /// - Create modal-style slide from bottom transition.
  /// - Perfect for modal presentations and bottom sheets.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with slide from bottom animation.
  ///
  /// Side effects:
  /// - Creates modal-style slide transition from bottom.
  static PageRoute<T> slideFromBottom<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.slideFromBottom,
      curve: Curves.easeOutQuart,
      reverseCurve: Curves.easeInQuart,
      settings: settings,
    );
  }

  /// slideFromTop
  ///
  /// Intent:
  /// - Create slide from top transition for overlay-style presentations.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with slide from top animation.
  ///
  /// Side effects:
  /// - Creates slide transition from top edge.
  static PageRoute<T> slideFromTop<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.slideFromTop,
      settings: settings,
    );
  }

  /// fadeIn
  ///
  /// Intent:
  /// - Create smooth fade transition for subtle navigation.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with fade animation.
  ///
  /// Side effects:
  /// - Creates smooth opacity transition.
  static PageRoute<T> fadeIn<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.fadeIn,
      transitionDuration: const Duration(milliseconds: 250),
      settings: settings,
    );
  }

  /// scaleIn
  ///
  /// Intent:
  /// - Create scale with fade transition for modern feel.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with scale and fade animation.
  ///
  /// Side effects:
  /// - Creates combined scale and fade transition.
  static PageRoute<T> scaleIn<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.scaleIn,
      curve: Curves.easeOutBack,
      settings: settings,
    );
  }

  /// slideRightWithFade
  ///
  /// Intent:
  /// - Create enhanced slide from right with fade for premium feel.
  ///
  /// Inputs:
  /// - child: Widget to transition to.
  /// - settings: Route settings.
  ///
  /// Outputs:
  /// - CustomPageRoute with slide and fade animation.
  ///
  /// Side effects:
  /// - Creates combined slide and fade transition.
  static PageRoute<T> slideRightWithFade<T>(
    Widget child, {
    RouteSettings? settings,
  }) {
    return CustomPageRoute<T>(
      child: child,
      transitionType: PageTransitionType.slideRightWithFade,
      settings: settings,
    );
  }
}