import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;

class ImageAnalysis {
  const ImageAnalysis({required this.resizedB64, required this.colorHex, required this.colorName});

  /// JPEG resized to a storage-friendly size, base64 encoded.
  final String resizedB64;
  final String colorHex;
  final String colorName;
}

/// Resizes the photo and extracts its dominant color — the on-device part of
/// the "AI tagging" flow. Runs off the UI thread.
Future<ImageAnalysis> analyzePhoto(Uint8List bytes) => compute(_analyze, bytes);

ImageAnalysis _analyze(Uint8List bytes) {
  var decoded = img.decodeImage(bytes);
  decoded ??= img.Image(width: 8, height: 8);
  final resized = img.copyResize(decoded, width: decoded.width > 700 ? 700 : decoded.width);

  // Dominant color: average the center crop (garment usually fills the middle),
  // ignoring near-white and near-black pixels that are mostly background.
  final cx = resized.width ~/ 4, cy = resized.height ~/ 4;
  int r = 0, g = 0, b = 0, n = 0;
  for (var y = cy; y < resized.height - cy; y += 4) {
    for (var x = cx; x < resized.width - cx; x += 4) {
      final p = resized.getPixel(x, y);
      final lum = (p.r + p.g + p.b) / 3;
      if (lum > 245 || lum < 12) continue;
      r += p.r.toInt(); g += p.g.toInt(); b += p.b.toInt(); n++;
    }
  }
  if (n == 0) { r = 128; g = 128; b = 128; n = 1; }
  r ~/= n; g ~/= n; b ~/= n;

  final hex = '#${r.toRadixString(16).padLeft(2, '0')}'
      '${g.toRadixString(16).padLeft(2, '0')}'
      '${b.toRadixString(16).padLeft(2, '0')}';

  return ImageAnalysis(
    resizedB64: base64Encode(img.encodeJpg(resized, quality: 72)),
    colorHex: hex,
    colorName: colorNameFor(r, g, b),
  );
}

/// Maps RGB to the nearest fashion-y color name.
String colorNameFor(int r, int g, int b) {
  const palette = <String, (int, int, int)>{
    'black': (20, 20, 20),
    'white': (245, 245, 245),
    'grey': (128, 128, 128),
    'navy': (28, 40, 80),
    'blue': (60, 100, 190),
    'denim': (90, 110, 150),
    'red': (190, 40, 40),
    'burgundy': (110, 30, 50),
    'pink': (235, 170, 190),
    'rose': (215, 130, 150),
    'orange': (230, 130, 50),
    'rust': (170, 90, 50),
    'yellow': (235, 210, 80),
    'mustard': (200, 160, 50),
    'green': (60, 140, 70),
    'olive': (110, 115, 60),
    'sage': (160, 175, 140),
    'brown': (120, 80, 50),
    'tan': (190, 160, 120),
    'beige': (220, 205, 175),
    'cream': (245, 235, 215),
    'purple': (130, 70, 160),
    'lavender': (190, 165, 220),
  };
  var best = 'grey';
  var bestDist = double.infinity;
  for (final entry in palette.entries) {
    final (pr, pg, pb) = entry.value;
    final d = math.pow(r - pr, 2) + math.pow(g - pg, 2) + math.pow(b - pb, 2).toDouble();
    if (d < bestDist) { bestDist = d.toDouble(); best = entry.key; }
  }
  return best;
}
