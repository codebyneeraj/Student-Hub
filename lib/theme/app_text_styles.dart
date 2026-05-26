import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

/// App typography scale.
///
/// Uses pre-loaded static final base TextStyle objects to completely
/// eliminate GoogleFonts lookup/parsing overhead on every build call.
class AppTextStyles {
  static final _displayBase = GoogleFonts.inter(
    fontSize: 34,
    fontWeight: FontWeight.w700,
    height: 40 / 34,
    letterSpacing: -0.02 * 34,
  );

  static final _headlineLgBase = GoogleFonts.inter(
    fontSize: 24,
    fontWeight: FontWeight.w700,
    height: 32 / 24,
    letterSpacing: -0.01 * 24,
  );

  static final _headlineMdBase = GoogleFonts.inter(
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 28 / 20,
  );

  static final _bodyLgBase = GoogleFonts.inter(
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 24 / 16,
  );

  static final _bodyMdBase = GoogleFonts.inter(
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 20 / 14,
  );

  static final _labelLgBase = GoogleFonts.inter(
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    letterSpacing: 0.05 * 12,
  );

  static final _headlineLgMobileBase = GoogleFonts.inter(
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 28 / 22,
  );

  static TextStyle display({Color? color}) => _displayBase.copyWith(color: color);

  static TextStyle headlineLg({Color? color}) => _headlineLgBase.copyWith(color: color);

  static TextStyle headlineMd({Color? color}) => _headlineMdBase.copyWith(color: color);

  static TextStyle bodyLg({Color? color}) => _bodyLgBase.copyWith(color: color);

  static TextStyle bodyMd({Color? color}) => _bodyMdBase.copyWith(color: color);

  static TextStyle labelLg({Color? color}) => _labelLgBase.copyWith(color: color);

  static TextStyle headlineLgMobile({Color? color}) => _headlineLgMobileBase.copyWith(color: color);
}
