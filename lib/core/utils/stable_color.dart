import 'package:flutter/material.dart';

/// Deterministic accent color for a user based on their uid.
/// Same uid → same color across the app.
Color stableColorFromUid(String uid, {double lightness = 0.55}) {
  // Simple FNV-1a-like hash to keep it deterministic
  int hash = 2166136261;
  for (final c in uid.codeUnits) {
    hash ^= c;
    hash = (hash * 16777619) & 0xFFFFFFFF;
  }
  // Map to hue [0..360)
  final h = (hash % 360).toDouble();
  // Keep saturation/lightness fixed for readability
  final hsl = HSLColor.fromAHSL(1, h, 0.65, lightness.clamp(0.4, 0.7));
  return hsl.toColor();
}
