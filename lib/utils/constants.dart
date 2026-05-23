import 'package:flutter/material.dart';

// ─── Supabase Configuration ──────────────────────────────────────────────────
const String supabaseUrl = 'https://meyfqiuebfayhuxfnmns.supabase.co';

// ─── Gemini API ───────────────────────────────────────────────────────────────
const String geminiApiKey = String.fromEnvironment('GEMINI_API_KEY', defaultValue: 'YOUR_GEMINI_API_KEY');
const String supabaseAnonKey =
    'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6Im1leWZxaXVlYmZheWh1eGZubW5zIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzMyNzkyNDEsImV4cCI6MjA4ODg1NTI0MX0.PK5-XFf6dB96PAhipM19lh24XhNuZ-ZTawCWGMuCpDo';

// ─── App Theme IDs ────────────────────────────────────────────────────────────

// ─── Color Palette ────────────────────────────────────────────────────────────
class AppColors {
  AppColors._();

  // ── Brand — Electric Violet → Sky Cyan (unchanged, used by all themes) ──
  static const Color primaryStart = Color(0xFF7C3AED);
  static const Color primaryMid = Color(0xFF6366F1);
  static const Color primaryEnd = Color(0xFF06B6D4);

  // ── Accent ────────────────────────────────────────────────────────────────
  static const Color accent = Color(0xFFFF3055);
  static const Color accentAlt = Color(0xFFFFCC00);

  // ── V4B Dark surfaces  (from "Synthetic Prestige" DESIGN.md + mockup) ────
  // bg: #15121b  surface-low: #1d1a24  surface: #221e28  surface-high: #2c2833
  static const Color background = Color(0xFF15121B); // was #06091A
  static const Color surface = Color(0xFF1D1A24); // was #0C1126
  static const Color surfaceCard = Color(0xFF221E28); // new — card bg
  static const Color surfaceHigh = Color(0xFF2C2833); // new — elevated card
  static const Color surfaceLight = Color(0xFF100D16); // lowest — deepest bg
  static const Color surfaceBorder = Color(0xFF4A4455); // outline-variant

  // ── V4B Light surfaces (from "ExpenseAI Light Fidelity" DESIGN.md) ───────
  static const Color lightBackground = Color(0xFFFEF7FF);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF9F1FF);
  static const Color lightSurfaceCard = Color(0xFFF3EBFA);
  static const Color lightBorder = Color(0xFFCCC3D8);
  static const Color lightText = Color(0xFF1D1A24);
  static const Color lightTextMuted = Color(0xFF4A4455);
  static const Color lightOutline = Color(0xFF7B7487);

  // ── Text (dark mode) ──────────────────────────────────────────────────────
  static const Color textPrimary = Color(0xFFE8DFEE); // on-surface
  static const Color textSecondary = Color(0xFFCCC3D8); // on-surface-variant
  static const Color textMuted = Color(0xFF958DA1); // outline

  // ── Category colors (unchanged — all screens use these) ──────────────────
  static const Color food = Color(0xFFFF5757);
  static const Color transport = Color(0xFF06B6D4);
  static const Color entertainment = Color(0xFFFFCC00);
  static const Color shopping = Color(0xFF8B5CF6);
  static const Color bills = Color(0xFFFF8C42);
  static const Color health = Color(0xFF10D9A0);
  static const Color education = Color(0xFF3B82F6);
  static const Color income = Color(0xFF10D9A0);
  static const Color other = Color(0xFF6B7280);

  // ── Semantic ──────────────────────────────────────────────────────────────
  static const Color success = Color(0xFF10D9A0);
  static const Color warning = Color(0xFFFFCC00);
  static const Color error = Color(0xFFFF5757);

  // ── AI Chat background (darkest — from mockup #050510) ───────────────────
  static const Color chatBackground = Color(0xFF050510);

  // ── Gradient presets ──────────────────────────────────────────────────────
  static const LinearGradient primaryGradient = LinearGradient(
    colors: [primaryStart, primaryEnd],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient goldGradient = LinearGradient(
    colors: [Color(0xFFFFE259), Color(0xFFFF9A00)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const LinearGradient accentGradient = LinearGradient(
    colors: [accent, Color(0xFFFF6B3A)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  // Hero card mesh gradient colors (used as radial overlay on hero card)
  static const Color meshViolet = Color(0xFF7C3AED);
  static const Color meshCyan = Color(0xFF06B6D4);

  // ── AMOLED theme ──────────────────────────────────────────────────────────
  static const Color amoledBg = Color(0xFF000000);
  static const Color amoledSurface = Color(0xFF0A0A0A);
  static const Color amoledCard = Color(0xFF111111);
  static const Color amoledBorder = Color(0xFF2A2A2A);

  // ── Purple theme ──────────────────────────────────────────────────────────
  static const Color purpleBg = Color(0xFF0F0520);
  static const Color purpleSurface = Color(0xFF1A0A35);
  static const Color purpleCard = Color(0xFF220D45);
  static const Color purpleBorder = Color(0xFF3D1A7A);

  // ── Ocean theme ───────────────────────────────────────────────────────────
  static const Color oceanBg = Color(0xFF051525);
  static const Color oceanSurface = Color(0xFF0A2035);
  static const Color oceanCard = Color(0xFF0D2A45);
  static const Color oceanBorder = Color(0xFF1A4A6A);

  // ── Forest theme ──────────────────────────────────────────────────────────
  static const Color forestBg = Color(0xFF051510);
  static const Color forestSurface = Color(0xFF0A2018);
  static const Color forestCard = Color(0xFF0D2A20);
  static const Color forestBorder = Color(0xFF1A4A30);
}

// ─── Typography Scale (Inter — from DESIGN.md) ───────────────────────────────
class AppTextStyles {
  AppTextStyles._();

  // 48px ExtraBold -0.04em — financial amounts
  static const TextStyle displayNumber = TextStyle(
    fontFamily: 'Inter',
    fontSize: 48,
    fontWeight: FontWeight.w800,
    height: 1.0,
    letterSpacing: -1.92, // -0.04em of 48px
  );

  // 24px Bold -0.02em — screen headlines
  static const TextStyle headlineMain = TextStyle(
    fontFamily: 'Inter',
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 1.2,
    letterSpacing: -0.48,
  );

  // 16px Bold -0.02em — data points / stat values
  static const TextStyle dataPoint = TextStyle(
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w700,
    height: 1.0,
    letterSpacing: -0.32,
  );

  // 14px Regular — body copy
  static const TextStyle bodyStandard = TextStyle(
    fontFamily: 'Inter',
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 1.6,
    letterSpacing: 0,
  );

  // 12px Medium ALL CAPS 1.5px tracking — section labels
  static const TextStyle labelCaps = TextStyle(
    fontFamily: 'Inter',
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 1.5,
    letterSpacing: 1.5,
  );
}

// ─── Spacing ─────────────────────────────────────────────────────────────────
class AppSpacing {
  AppSpacing._();

  static const double xs = 8;
  static const double sm = 16;
  static const double md = 24;
  static const double lg = 40;
  static const double xl = 64;
  static const double gutter = 16;
  static const double margin = 24;
}

// ─── Strings ─────────────────────────────────────────────────────────────────
class AppStrings {
  AppStrings._();

  static const String appName = 'ExpenseAI';
  static const String tagline = 'Smart spending, smarter saving';
  static const String currency = '₹';
}
