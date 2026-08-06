import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parkmate/app/widgets/brand/beacon_painter.dart';

/// Renders the ParkMate app-icon assets — the "P" beacon logo used on the
/// website (an olive disc with an amber ring and a cream "P"). Run with:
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

/// Paints the "P" logo in a 64-unit design space scaled to [size].
/// When [background] is true a warm olive canvas is filled behind the disc
/// (for the full-bleed master); the adaptive foreground leaves it
/// transparent so it composites over `adaptive_icon_background`.
void _paintPLogo(Canvas canvas, Size size, {required bool background}) {
  final scale = size.width / 64.0;
  canvas.save();
  canvas.scale(scale);
  const full = Rect.fromLTWH(0, 0, 64, 64);

  if (background) {
    canvas.drawRect(
      full,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(0.2, -0.6),
          radius: 1.1,
          colors: [Color(0xFF2E3120), Color(0xFF1A1B12), Color(0xFF101008)],
          stops: [0.0, 0.55, 1.0],
        ).createShader(full),
    );
  }

  const center = Offset(32, 32);
  const r = 20.0;
  final discRect = Rect.fromCircle(center: center, radius: r);

  // Olive disc.
  canvas.drawCircle(
    center,
    r,
    Paint()
      ..shader = const RadialGradient(
        center: Alignment(-0.28, -0.36),
        radius: 1.0,
        colors: [Color(0xFF9DAD6B), Color(0xFF6E7D45), Color(0xFF3A4522)],
        stops: [0.0, 0.58, 1.0],
      ).createShader(discRect),
  );
  // Amber ring.
  canvas.drawCircle(
    center,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4
      ..color = const Color(0xFFE0A94F).withValues(alpha: 0.55),
  );
  // Soft top highlight on the disc edge.
  canvas.drawCircle(
    center,
    r,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
      ).createShader(discRect),
  );

  // The bold, rounded "P" (stem + bowl, minus the counter), centered on
  // the disc.
  final stem = RRect.fromLTRBR(22, 19, 29, 45, const Radius.circular(3.2));
  final bowl = RRect.fromLTRBAndCorners(
    22,
    19,
    42,
    35,
    topLeft: const Radius.circular(3.2),
    topRight: const Radius.circular(8),
    bottomRight: const Radius.circular(8),
  );
  var p = Path.combine(
    PathOperation.union,
    Path()..addRRect(stem),
    Path()..addRRect(bowl),
  );
  final counter = Path()
    ..addRRect(RRect.fromLTRBR(29, 24, 37, 30, const Radius.circular(3)));
  p = Path.combine(PathOperation.difference, p, counter);
  canvas.drawPath(p, Paint()..color = const Color(0xFFF4F1E6));

  canvas.restore();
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
    await _writePng(
      'assets/brand/app_icon_master.png',
      1024,
      (c, s) => _paintPLogo(c, s, background: true),
    );
    await _writePng(
      'assets/brand/app_icon_foreground.png',
      1024,
      (c, s) => _paintPLogo(c, s, background: false),
    );

    // Two-tone beacon mark for the notification largeIcon (Android).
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
