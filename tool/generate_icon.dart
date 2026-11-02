// ignore_for_file: depend_on_referenced_packages, avoid_print
import 'dart:io';
import 'dart:math' as math;
import 'package:image/image.dart' as img;

void main() {
  const size = 1024;
  final image = img.Image(width: size, height: size);

  // Background gradient: Deep royal emerald / teal (#061A14 to #0E3E34 to #047857)
  for (int y = 0; y < size; y++) {
    final t = y / size;
    final r = (10 + t * 6).toInt().clamp(0, 255);
    final g = (25 + t * 80).toInt().clamp(0, 255);
    final b = (22 + t * 55).toInt().clamp(0, 255);
    for (int x = 0; x < size; x++) {
      // Add subtle radial vignette / glow in top right
      final dx = (x - 300) / 400.0;
      final dy = (y - 300) / 400.0;
      final dist = math.sqrt(dx * dx + dy * dy);
      final glow = math.max(0.0, 1.0 - dist * 0.7);

      final finalR = (r + glow * 25).toInt().clamp(0, 255);
      final finalG = (g + glow * 55).toInt().clamp(0, 255);
      final finalB = (b + glow * 40).toInt().clamp(0, 255);

      image.setPixelRgba(x, y, finalR, finalG, finalB, 255);
    }
  }

  // Draw an elegant outer circular ring with gold shimmer
  final centerX = size ~/ 2;
  final centerY = size ~/ 2;

  // Background glowing circle
  img.fillCircle(image, x: centerX, y: centerY, radius: 420, color: img.ColorRgba8(16, 185, 129, 30));
  img.fillCircle(image, x: centerX, y: centerY, radius: 390, color: img.ColorRgba8(15, 23, 42, 180));

  // Wallet / Card aesthetic in center
  // Draw card / wallet container
  const cardW = 540;
  const cardH = 360;
  const cardX = (size - cardW) ~/ 2;
  const cardY = (size - cardH) ~/ 2 + 30;

  // Soft shadow below wallet
  for (int i = 0; i < 25; i++) {
    img.fillCircle(
      image,
      x: centerX,
      y: cardY + cardH + 10 + i * 2,
      radius: (cardW ~/ 2) - i * 5,
      color: img.ColorRgba8(0, 0, 0, (15 - i * 0.5).toInt().clamp(0, 255)),
    );
  }

  // Main Wallet Body (Rich Emerald with Emerald-Cyan highlights)
  for (int y = cardY; y < cardY + cardH; y++) {
    final ty = (y - cardY) / cardH;
    final wr = (16 + ty * 5).toInt();
    final wg = (140 + ty * 45).toInt();
    final wb = (100 + ty * 30).toInt();

    for (int x = cardX; x < cardX + cardW; x++) {
      // Rounded corners check
      const cornerRadius = 48;
      bool inside = true;
      if (x < cardX + cornerRadius && y < cardY + cornerRadius) {
        final d = math.sqrt(math.pow(x - (cardX + cornerRadius), 2) + math.pow(y - (cardY + cornerRadius), 2));
        if (d > cornerRadius) inside = false;
      } else if (x > cardX + cardW - cornerRadius && y < cardY + cornerRadius) {
        final d = math.sqrt(math.pow(x - (cardX + cardW - cornerRadius), 2) + math.pow(y - (cardY + cornerRadius), 2));
        if (d > cornerRadius) inside = false;
      } else if (x < cardX + cornerRadius && y > cardY + cardH - cornerRadius) {
        final d = math.sqrt(math.pow(x - (cardX + cornerRadius), 2) + math.pow(y - (cardY + cardH - cornerRadius), 2));
        if (d > cornerRadius) inside = false;
      } else if (x > cardX + cardW - cornerRadius && y > cardY + cardH - cornerRadius) {
        final d = math.sqrt(math.pow(x - (cardX + cardW - cornerRadius), 2) + math.pow(y - (cardY + cardH - cornerRadius), 2));
        if (d > cornerRadius) inside = false;
      }

      if (inside) {
        image.setPixelRgba(x, y, wr, wg, wb, 255);
      }
    }
  }

  // Wallet top flap / accent stripe
  for (int y = cardY; y < cardY + 80; y++) {
    for (int x = cardX + 20; x < cardX + cardW - 20; x++) {
      final currentPixel = image.getPixel(x, y);
      if (currentPixel.a > 100) {
        image.setPixelRgba(x, y, (currentPixel.r * 0.8).toInt(), (currentPixel.g * 0.85).toInt(), (currentPixel.b * 0.85).toInt(), 255);
      }
    }
  }

  // Gold Coin sitting slightly popping out of the wallet
  const coinX = 640;
  const coinY = 430;
  const coinRadius = 140;

  // Outer gold rim
  img.fillCircle(image, x: coinX, y: coinY, radius: coinRadius + 8, color: img.ColorRgba8(217, 119, 6, 255));
  img.fillCircle(image, x: coinX, y: coinY, radius: coinRadius, color: img.ColorRgba8(245, 158, 11, 255));
  img.fillCircle(image, x: coinX, y: coinY, radius: coinRadius - 18, color: img.ColorRgba8(251, 191, 36, 255));
  img.fillCircle(image, x: coinX, y: coinY, radius: coinRadius - 32, color: img.ColorRgba8(245, 158, 11, 255));

  // Arabic Currency / Growth symbol on Coin (Upward arrow & dot)
  // Arrow shaft
  for (int y = coinY - 50; y <= coinY + 45; y++) {
    for (int x = coinX - 12; x <= coinX + 12; x++) {
      image.setPixelRgba(x, y, 255, 255, 255, 240);
    }
  }
  // Arrow head
  for (int i = 0; i <= 40; i++) {
    for (int x = coinX - (40 - i); x <= coinX + (40 - i); x++) {
      final y = coinY - 50 - i;
      image.setPixelRgba(x, y, 255, 255, 255, 240);
    }
  }

  // Little Sparkle / Star in top left
  const starX = 340;
  const starY = 350;
  for (int i = -30; i <= 30; i++) {
    final w = (30 - i.abs()) ~/ 3;
    for (int dx = -w; dx <= w; dx++) {
      image.setPixelRgba(starX + dx, starY + i, 255, 255, 255, 220);
      image.setPixelRgba(starX + i, starY + dx, 255, 255, 255, 220);
    }
  }

  // Ensure output directory exists
  final outDir = Directory('assets/icon');
  if (!outDir.existsSync()) {
    outDir.createSync(recursive: true);
  }

  final pngBytes = img.encodePng(image);
  File('assets/icon/app_icon.png').writeAsBytesSync(pngBytes);
  print('App icon generated successfully at assets/icon/app_icon.png (${pngBytes.length} bytes)');
}
