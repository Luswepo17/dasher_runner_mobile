import 'package:flutter/material.dart';

class APPColors {
  APPColors._();

  // --- Core Brand Identity ---
  // Vibrant Emerald Green: Signals action, "Go" status, and earnings.
  static const Color primary = Color(0xFF00BC7D);
  // Deep Midnight Slate: Used for heavy contrast accents, app bars, and high-importance UI elements.
  static const Color secondary = Color(0xFF1E293B);
  // Electric Mint/Aqua: Perfect for highlighting active routes or special badges.
  static const Color accent = Color(0xFF06B6D4);

  // --- Premium UI Gradients ---
  // Used behind login text or cards to give a modern, fluid tech aesthetic.
  static const Gradient linerGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF00BC7D), Color(0xFF0EA5E9), Color(0xFF1E293B)],
  );

  // --- Text Hierarchies ---
  static const Color textPrimary = Color(
    0xFF0F172A,
  ); // Ultra-dark slate for crisp readability
  static const Color textSecondary = Color(
    0xFF64748B,
  ); // Muted slate for descriptions/timestamps
  static const Color textWhite = Color(0xFFFFFFFF);

  // --- Background Canvas ---
  static const Color light = Color(
    0xFFF8FAFC,
  ); // Soft off-white to eliminate screen glare
  static const Color dark = Color(
    0xFF0F172A,
  ); // Pure midnight for dark mode support
  static const Color primaryBackground = Color(
    0xFFF1F5F9,
  ); // Clean backdrop for layout cards

  // --- Containers & Cards ---
  static const Color lightContainer = Color(0xFFFFFFFF);
  static Color darkContainer = APPColors.white.withAlpha((0.08 * 255).toInt());

  // --- Action Buttons ---
  static const Color buttonPrimary = Color(
    0xFF00BC7D,
  ); // The main CTA is now your vibrant brand green
  static const Color buttonSecondary = Color(
    0xFF1E293B,
  ); // Secondary actions use midnight slate
  static const Color buttonDisabled = Color(
    0xFFCBD5E1,
  ); // Clean, modern grey for locked states

  // --- Borders & Dividers ---
  static const Color borderPrimary = Color(0xFFE2E8F0);
  static const Color borderSecondary = Color(0xFFF1F5F9);

  // --- Functional Status Palette (Clean & Intentional) ---
  static const Color error = Color(
    0xFFEF4444,
  ); // Crimson red for failed tasks/errors
  static const Color success = Color(
    0xFF22C55E,
  ); // Bright green for completed jobs
  static const Color warning = Color(
    0xFFF59E0B,
  ); // Amber for pending or timed-out alerts
  static const Color info = Color(
    0xFF3B82F6,
  ); // Corporate blue for general system updates

  // --- Neutrals ---
  static const Color black = Color(0xFF020617);
  static const Color darkerGrey = Color(0xFF334155);
  static const Color darkGrey = Color(0xFF475569);
  static const Color grey = Color(0xFF94A3B8);
  static const Color softgrey = Color(0xFFE2E8F0);
  static const Color lightgrey = Color(0xFFF1F5F9);
  static const Color white = Color(0xFFFFFFFF);
}
