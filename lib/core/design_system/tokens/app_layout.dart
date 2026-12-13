import 'package:flutter/widgets.dart';

/// Single source of truth for the floating bottom navigation bar geometry.
///
/// Every screen that lives inside the main navigation shell must keep its
/// content clear of the floating bar. Use these values instead of magic
/// numbers so the bar can be resized in ONE place.
class AppLayout {
  AppLayout._();

  /// Height of the floating navigation bar.
  static const double floatingNavHeight = 78;

  /// Gap between the bar and the bottom edge of the screen (above the
  /// system inset).
  static const double floatingNavBottomMargin = 12;

  /// Bottom padding for scrollable content so the last item can scroll clear
  /// of the floating bar (bar + margin + breathing room).
  static const double floatingNavClearance = 130;

  /// Distance from the bottom of the screen to the TOP edge of the floating
  /// bar. Use it to dock a panel directly above the bar.
  static double floatingNavTop(BuildContext context) =>
      MediaQuery.viewPaddingOf(context).bottom +
      floatingNavBottomMargin +
      floatingNavHeight;
}
