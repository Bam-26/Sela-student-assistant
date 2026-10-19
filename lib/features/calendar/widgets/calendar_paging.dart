import 'package:flutter/material.dart';

/// How long page jumps/animations take; zero when the platform asks for
/// reduced motion.
Duration calendarMotion(BuildContext context, [int ms = 280]) =>
    MediaQuery.of(context).disableAnimations
    ? Duration.zero
    : Duration(milliseconds: ms);

/// Moves [controller] to [page]: animated for nearby pages, a jump for far
/// ones or under reduced motion.
void goToPage(BuildContext context, PageController controller, int page) {
  if (!controller.hasClients) return;
  final current = controller.page?.round() ?? controller.initialPage;
  if (current == page) return;
  final duration = calendarMotion(context);
  if (duration == Duration.zero || (current - page).abs() > 3) {
    controller.jumpToPage(page);
  } else {
    controller.animateToPage(
      page,
      duration: duration,
      curve: Curves.easeOutCubic,
    );
  }
}
