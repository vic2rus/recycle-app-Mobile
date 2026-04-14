import 'package:flutter/material.dart';

/// Global navigator key for context-free navigation (notifications, 401 callbacks).
/// Kept in core/ to avoid any dependency on main.dart from feature layers.
final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
