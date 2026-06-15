import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/widgets/brand/beacon_painter.dart';

/// Renders the ParkMate app-icon assets straight from [BeaconPainter] —
/// no external SVG→PNG tool needed. Run with:
///
///   flutter test tool/gen_app_icon.dart
///
/// then `dart run flutter_launcher_icons` to install them. Writes:
///   assets/brand/app_icon_master.png      full-bleed (iOS + legacy)
///   assets/brand/app_icon_foreground.png  transparent (Android adaptive)
Future<void> _writePng(
    String path, int size, void Function(Canvas, Size) paint) async {
  final s = size.toDouble();
  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder, Rect.fromLTWH(0, 0, s, s));
  paint(canvas, Size(s, s));
  final image = await recorder.endRecording().toImage(size, size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  await File(path).writeAsBytes(bytes!.buffer.asUint8List());
}

void _paintBackground(Canvas canvas, Size size) {
  final rect = Offset.zero & size;
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(0.36, -0.88),
        radius: 1.05,
        colors: [Color(0xFF2A4FB8), Color(0xFF1C2E78), Color(0xFF0A0F1D)],
        stops: [0, 0.4, 1],
      ).createShader(rect),
  );
  canvas.drawRect(
    rect,
    Paint()
      ..shader = const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment(0.3, 0.44),
        colors: [Color(0x29FFFFFF), Color(0x05FFFFFF), Color(0x00FFFFFF)],
        stops: [0, 0.45, 0.62],
      ).createShader(rect),
  );
}

void _paintBeacon(Canvas canvas, Size size, double markBox) {
  final off = (size.width - markBox) / 2;
  canvas.save();
  canvas.translate(off, off);
  BeaconPainter().paint(canvas, Size(markBox, markBox));
  canvas.restore();
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('generate app icon assets', () async {
    await _writePng('assets/brand/app_icon_master.png', 1024, (c, s) {
      _paintBackground(c, s);
      _paintBeacon(c, s, 920);
    });
    await _writePng('assets/brand/app_icon_foreground.png', 1024, (c, s) {
      _paintBeacon(c, s, 660); // padded for the adaptive-icon safe zone
    });

    // Colourful two-tone mark for the notification largeIcon (Android).
    await _writePng(
      'android/app/src/main/res/drawable/notification_beacon.png',
      256,
      (c, s) => _paintBeacon(c, s, 232),
    );

    expect(File('assets/brand/app_icon_master.png').existsSync(), isTrue);
    expect(File('assets/brand/app_icon_foreground.png').existsSync(), isTrue);
    expect(
      File('android/app/src/main/res/drawable/notification_beacon.png')
          .existsSync(),
      isTrue,
    );
  });
}
