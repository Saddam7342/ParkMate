import 'package:flutter/material.dart';
import 'package:get/get.dart';

/// Wraps [child] in a GetMaterialApp with animations disabled, so the
/// app's ambient (infinitely-repeating) animations don't prevent
/// `pumpAndSettle` from completing in widget tests.
///
/// The ParkMate widgets honour `MediaQuery.disableAnimations`, so this
/// is both a faithful render and a settle-able one.
Widget testApp(Widget child) {
  return GetMaterialApp(
    debugShowCheckedModeBanner: false,
    home: MediaQuery(
      data: const MediaQueryData(disableAnimations: true),
      child: child,
    ),
  );
}
