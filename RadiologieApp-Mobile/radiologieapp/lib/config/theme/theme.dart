import 'package:radiologieapp/config/theme/app_colors.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

ThemeData theme = ThemeData(
  primarySwatch: Colors.grey,
  textSelectionTheme: TextSelectionThemeData(
    cursorColor: AppColors.primaryBlack,
    selectionColor: AppColors.primaryBlack.withOpacity(0.3),
    selectionHandleColor: AppColors.primaryBlack,
  ),
  scaffoldBackgroundColor: AppColors.primaryWhite,
  colorScheme: ColorScheme.fromSeed(seedColor: AppColors.primaryGreen),
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.primaryWhite,
    foregroundColor: AppColors.primaryBlack,
    elevation: 0,
    iconTheme: IconThemeData(color: AppColors.primaryBlack),
    centerTitle: false,
    surfaceTintColor: Colors.transparent,
  ),
  textTheme: GoogleFonts.dmSansTextTheme(),
);
