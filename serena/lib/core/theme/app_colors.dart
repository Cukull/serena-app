import 'package:flutter/material.dart';

/// Palet warna Serena.
///
/// Sumber tunggal: `design.md` (Info Pribadi, Keamanan & Privasi, Profil).
/// Pakai konstanta ini di semua widget, jangan hardcode hex.
class AppColors {
  AppColors._();

  // ---------------------------------------------------------------- brand
  /// Violet utama — aksi, tautan, item aktif.
  static const primary = Color(0xFF7C6BF0);
  static const primaryDark = Color(0xFF5A49C9);
  static const primaryTint = Color(0xFFEDE9FE);

  /// Biru sekunder — angka skor, aksen dingin.
  static const secondary = Color(0xFF4F9BE8);
  static const secondaryDark = Color(0xFF2F6DB5);
  static const secondaryTint = Color(0xFFE3F0FD);

  /// Hijau (teal) — status aman / berhasil.
  static const accent = Color(0xFF2BAE8E);
  static const accentDark = Color(0xFF1F7A58);
  static const accentTint = Color(0xFFDFF3EA);
  static const success = accent;

  /// Merah — zona bahaya.
  static const danger = Color(0xFFE5646B);
  static const dangerDark = Color(0xFFC2444C);
  static const dangerTint = Color(0xFFFFF1F2);
  static const dangerBorder = Color(0xFFF2A2AA);
  static const dangerListBorder = Color(0xFFF6CFD2);

  // ---------------------------------------------------------------- text
  static const textPrimary = Color(0xFF1B2340);
  static const textStrong = Color(0xFF2B3A67);
  static const textMuted = Color(0xFF6B7391);
  static const textFaint = Color(0xFF8C93AE);
  static const textOnGradient = Colors.white;

  // -------------------------------------------------------------- surface
  static const bgCream = Color(0xFFF5F3FF);
  static const white = Color(0xFFFFFFFF);
  static const divider = Color(0xFFE6E9F5);

  static const glassCard = white;
  static const glassBorder = divider;
  static const glassBorderCard = divider;
  static const glassInput = Color(0xFFFAFBFF);
  static const glassBadge = Color(0xFFF1F3FA);
  static const glassOption = Color(0xFFF7F9FF);
  static const glassStat = white;
  static const glassStatBorder = divider;

  static const progressTrack = Color(0xFFE8EDF7);
  static const optionBorderPrimary = primary;
  static const chipBorderPrimary = Color(0xFFBBD8F7);
  static const chipBorderSecondary = Color(0xFFD2C8FA);
  static const inputSuccessBorder = Color(0xFFB5E3CE);
  static const inputSuccessGlow = Color(0x33B5E3CE);
  static const logoRing = Color(0xFFCFE3F8);

  // --------------------------------------------------------- stat tiles
  static const statTitle = textPrimary;
  static const statLabel = textMuted;
  static const statPurple = primary;
  static const statGreen = accentDark;
  static const statSky = secondary;
  static const statIconSkyTint = secondaryTint;
  static const statIconGreenTint = accentTint;

  // ------------------------------------------------------ status pills
  static const okPill = Color(0xFFD6F2E4);
  static const okPillBorder = Color(0xFFB5E3CE);
  static const okPillText = accentDark;
  static const warnPill = Color(0xFFFFE9D6);
  static const warnPillBorder = Color(0xFFF8CDB0);
  static const warnText = Color(0xFFB5581F);

  // ------------------------------------------------------------- chips
  static const chipBlueBg = secondaryTint;
  static const chipBlueBorder = Color(0xFFBBD8F7);
  static const chipBlueText = secondaryDark;
  static const chipVioletBg = primaryTint;
  static const chipVioletText = primaryDark;
  static const chipGreenBg = accentTint;
  static const chipGreenText = accentDark;
  static const chipPeachBg = Color(0xFFFFEBDD);
  static const chipPeachBorder = Color(0xFFF8CDB0);
  static const chipPeachText = Color(0xFFB5581F);

  // ------------------------------------------------------- icon tiles
  static const tileBlue = Color(0xFFE7EEFD);
  static const tileViolet = Color(0xFFEDE9FE);
  static const tilePeach = Color(0xFFFFEBDD);
  static const tileGreen = Color(0xFFDFF3EA);
  static const tileRed = Color(0xFFFFE3E5);

  // --------------------------------------------------------- gradients
  /// Tombol utama & pill aktif.
  static const primaryGradient = LinearGradient(
    colors: [Color(0xFF6FB4F2), primary],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );
  static const gradientPrimary = primaryGradient;

  /// Latar halaman: lavender → biru → mint.
  static const gradientBackground = LinearGradient(
    colors: [Color(0xFFF5F3FF), Color(0xFFEAF4FD), Color(0xFFEFFAF4)],
    stops: [0, 0.38, 1],
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
  );

  /// Kartu hero profil.
  static const profileGradient = LinearGradient(
    colors: [Color(0xFF8B5CF6), Color(0xFF5B8DEF), Color(0xFF2DD4BF)],
    stops: [0, 0.52, 1],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  static const avatarGradient = LinearGradient(
    colors: [Color(0xFFFFB88C), Color(0xFFE58AB8)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Ring avatar halaman Info Pribadi.
  static const avatarRingGradient = LinearGradient(
    colors: [Color(0xFFFFB88C), Color(0xFF8FB8F5)],
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
  );

  /// Progress bar keamanan & tombol sukses.
  static const successGradient = LinearGradient(
    colors: [secondary, Color(0xFF34C3A8)],
  );
  static const progressGradient = LinearGradient(
    colors: [secondary, Color(0xFF34C3A8)],
  );

  // -------------------------------------------------- dekorasi latar
  static const blobViolet = Color(0xFFC9BDFB);
  static const blobCyan = Color(0xFFB7E6F4);
  static const pageEdge = Color(0xFFEAF0FB);
  static const cardShadow = Color(0x143C4682);

  // ------------------------------------------------------ ilustrasi
  static const illusSoftOval = Color(0xFFEFF4FE);
  static const illusGroundShadow = Color(0xFFDDE3F3);
  static const illusTreeLeaf = Color(0xFF9ED9C0);
  static const illusTreeLeafDeep = Color(0xFF6CC5A4);
  static const illusTreeTrunk = Color(0xFFC6A98A);
  static const illusRope = Color(0xFFC9D2E8);
  static const illusBody = Color(0xFF7C6BF0);
  static const illusBodyLight = Color(0xFFA99DF7);
  static const illusSkinFade = Color(0xFFFBD7BD);
  static const illusSkin = Color(0xFFF3A27E);
  static const illusHair = Color(0xFF4A3E63);
  static const illusFace = Color(0xFF1B2340);
  static const illusBook = Color(0xFF6FB4F2);
  static const illusBookLight = Color(0xFFA8D2FA);
  static const illusBookLine = Colors.white;
  static const illusSparkle = Color(0xFFFFC96B);
  static const illusMint = Color(0xFF2BAE8E);
  static const illusDotLavender = Color(0xFFB9ACF7);
  static const illusDotBlue = Color(0xFF8FC4F5);
  static const illusMoon = Color(0xFFFFD98E);
  static const illusRing = divider;
  static const illusBlush = Color(0xFFFFE3E5);
  static const illusDesk = tileBlue;
  static const illusDeskLeg = Color(0xFFC9D2E8);
  static const illusTorso = Color(0xFF5B8DEF);
  static const illusSleeve = secondary;
  static const illusHeadphone = textStrong;
  static const illusHeadphoneCup = primary;
  static const illusScreen = Colors.white;
  static const illusScreenBorder = logoRing;
  static const illusLineViolet = Color(0xFFB9ACF7);
  static const illusLineBlue = Color(0xFF8FC4F5);
  static const illusLineGreen = Color(0xFF9ED9C0);
  static const illusLineFaint = divider;
  static const illusChartPanel = glassBadge;
  static const illusBarBlue = secondary;
  static const illusBarGreen = accent;
  static const illusLaptopBase = Color(0xFFC9D2E8);
  static const illusIconTile = primaryTint;
  static const illusMug = Color(0xFFFFB88C);
  static const illusRed = danger;

  // ------------------------------------ alias lama (jaga kompatibilitas)
  static const softBlue = secondary;
  static const softPurple = primary;
  static const warmWhite = glassInput;
  static const lightBlue = Color(0xFFEAF4FD);
  static const background = bgCream;
  static const ink = textPrimary;
  static const bodyGray = textMuted;
  static const mutedGray = textFaint;
  static const skyBlue = secondary;
  static const deepBlue = Color(0xFF3B82F6);
  static const mint = okPill;
  static const mintText = accentDark;
  static const peach = chipPeachBg;
  static const lavender = primaryTint;
  static const babyBlue = lightBlue;

  static const Color successTint = Color(0xFFEDFFF4);
  static const Color successDark = Color(0xFF3A8C1A);
  static const Color chipBorderSuccess = Color(0x407ED957);
  static const Color chipBorderAccent = Color(0x40FF9F68);

  static const Color bgSky = Color(0xFFEDF8FD);
  static const Color bgLavender = Color(0xFFF0EDFF);
  static const Color bgLavenderSoft = Color(0xFFF5F3FF);

  static const Color progressDot = Color(0x1A000000);
  static const Color iconOverlayOnButton = Color(0x40FFFFFF);

  static const Color strengthStrong = success;
  static const Color strengthGood = primary;

  static const Color optionBorderSecondary = Color(0x808B7CF8);
  static const Color optionFillPrimary = Color(0x1F63C7F7);

  static const LinearGradient buttonShine = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0x2EFFFFFF), Color(0x00FFFFFF)],
    stops: [0.0, 0.6],
  );

  static const LinearGradient bgLogin = LinearGradient(
    begin: Alignment(-0.34, -0.94),
    end: Alignment(0.34, 0.94),
    colors: [bgCream, bgSky, bgLavender, bgCream],
    stops: [0.0, 0.35, 0.65, 1.0],
  );

  static const LinearGradient bgSignUp = LinearGradient(
    begin: Alignment(-0.42, -0.91),
    end: Alignment(0.42, 0.91),
    colors: [bgLavenderSoft, bgCream, bgSky, bgLavenderSoft],
    stops: [0.0, 0.3, 0.65, 1.0],
  );

  static const LinearGradient bgOnboarding = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [bgCream, bgLavenderSoft, bgSky],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient chipGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0x2663C7F7), Color(0x268B7CF8)],
  );

  // ------------------------------------------------- token desain serena-web
  // Dipakai layar onboarding & auth agar sama dengan mockup HTML.
  static const webHeading = Color(0xFF142042);
  static const webSlate = Color(0xFF64748B);
  static const webFieldBorder = Color(0xFFE2E8F0);
  static const webLink = Color(0xFF2563EB);

  static const LinearGradient webPageBg = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFFFAF7F2), Color(0xFFEAF7FC), Color(0xFFF0EEFF)],
    stops: [0, 0.4, 1],
  );

  static const LinearGradient webPrimary = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF5BA8F5), Color(0xFF8B6CF0)],
  );

  static const LinearGradient webEmerald = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF34D399), Color(0xFF10B981), Color(0xFF059669)],
  );

  // ------------------------------------------------- token serena-web §3.1
  static const pageBgGradient = LinearGradient(
    begin: Alignment(-0.7, -0.8),
    end: Alignment(0.7, 0.8),
    colors: [Color(0xFFFAF7F2), Color(0xFFEAF7FC), Color(0xFFF0EEFF)],
    stops: [0.0, 0.4, 1.0],
  );

  static const orbBlueTop = Color(0x7363C7F7);
  static const orbGreenTop = Color(0x407ED957);
  static const orbPurpleLeft = Color(0x738B7CF8);
  static const orbGreenMid = Color(0x387ED957);
  static const orbPurpleBottom = Color(0x598B7CF8);

  static const surfaceSoft = Color(0xFFF4F8FC);
  static const surfaceInput = Color(0xFFF8FAFD);

  static const primaryDeep = Color(0xFF14307A);
  static const primaryBlue = Color(0xFF5BA8F5);
  static const primaryPurple = Color(0xFF8B6CF0);
  static const primaryViolet = Color(0xFF8B7CF8);
  static const primaryCyan = Color(0xFF63C7F7);

  static const textSecondary = Color(0xFF6B7391);
  static const textLink = Color(0xFF1F6F78);

  static const warning = Color(0xFFF59E0B);
  static const infoBg = Color(0xFFDCEBFB);
  static const infoText = Color(0xFF2F6DB5);

  static const heroGradient = profileGradient;

  static const plannerHeroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF4F78F5), Color(0xFF6E5BF5), Color(0xFF8B4EF5)],
    stops: [0.0, 0.55, 1.0],
  );

  static const emeraldGradient = webEmerald;

  static const deadlineCardGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFFFF7F7), Color(0xFFFFEDEF)],
  );

  static const deadlineProgressGradient = LinearGradient(
    colors: [Color(0xFFF0708A), Color(0xFFE5646B)],
  );

  // ------------------------------------------------ semantic & UI palette
  static const transparent = Colors.transparent;

  // Slate & Neutral
  static const inkNavy = Color(0xFF1B2540);
  static const inkSlate = Color(0xFF1F2942);
  static const slate800 = Color(0xFF1E293B);
  static const slate700 = Color(0xFF334155);
  static const slate600 = Color(0xFF475569);
  static const slateMuted = Color(0xFF5D6884);
  static const slateSteel = Color(0xFF6B7A93);
  static const slateBlueGray = Color(0xFF7B8BA6);
  static const slateSoft = Color(0xFF8A91AD);
  static const slate400 = Color(0xFF94A3B8);
  static const slatePeriwinkle = Color(0xFF9BA3B8);
  static const slate300 = Color(0xFFC0C7D6);
  static const borderSlate = Color(0xFFCBD5E1);
  static const borderPeriwinkle = Color(0xFFCDD2E4);
  static const gray300 = Color(0xFFD1D5DB);
  static const borderCool = Color(0xFFDDE3F0);
  static const surfaceBorderSoft = Color(0xFFE8EEF8);
  static const slate100 = Color(0xFFF1F5F9);
  static const surfaceSlate = Color(0xFFF1F5FB);
  static const surfaceIndigoTint = Color(0xFFF5F7FF);
  static const slate50 = Color(0xFFF8FAFC);
  static const violet50 = Color(0xFFFAF5FF);
  static const creamPageTop = Color(0xFFFAF7F2);

  // Brand Blue / Sky / Cyan
  static const sky600 = Color(0xFF0284C7);
  static const blue900 = Color(0xFF1E3A8A);
  static const oceanBlue = Color(0xFF2A86D4);
  static const oceanBlueDark = Color(0xFF2F7DB8);
  static const sky400 = Color(0xFF38BDF8);
  static const cornflowerBlue = Color(0xFF4A8FE0);
  static const plannerBlue = Color(0xFF4F78F5);
  static const royalBlue = Color(0xFF5B7AF5);
  static const heroBlue = Color(0xFF5B8DEF);
  static const azureBlue = Color(0xFF6088F5);
  static const periwinkleBlue = Color(0xFF6B8CFF);
  static const skyBlueBright = Color(0xFF6BAAFF);
  static const cobaltSoft = Color(0xFF6C8CF0);
  static const ceruleanSoft = Color(0xFF6FA8F5);
  static const sky200 = Color(0xFFBAE6FD);
  static const skyBorderLight = Color(0xFFDDEBFB);
  static const skySurfaceTint = Color(0xFFDDEFFA);
  static const sky100 = Color(0xFFE0F2FE);
  static const skyIce = Color(0xFFE0F5FE);
  static const blueWash = Color(0xFFEAF1FE);
  static const bluePale = Color(0xFFEEF4FF);
  static const blueSoftSurface = Color(0xFFF0F4FF);

  // Indigo / Violet / Purple
  static const indigo600 = Color(0xFF4F46E5);
  static const indigo500 = Color(0xFF6366F1);
  static const purple700 = Color(0xFF6D28D9);
  static const plannerIndigo = Color(0xFF6E5BF5);
  static const indigoViolet = Color(0xFF6E60F6);
  static const indigoBright = Color(0xFF6E68F5);
  static const indigoSoft = Color(0xFF6E79F8);
  static const violetElectric = Color(0xFF6F5AF6);
  static const violetMuted = Color(0xFF7A64E8);
  static const periwinkleViolet = Color(0xFF7B78F8);
  static const violet600 = Color(0xFF7C3AED);
  static const violetBright = Color(0xFF7C53F6);
  static const violetVivid = Color(0xFF7D5BF5);
  static const purple600 = Color(0xFF7E22CE);
  static const plannerViolet = Color(0xFF8B4EF5);
  static const violet500 = Color(0xFF8B5CF6);
  static const indigo300 = Color(0xFFA5B4FC);
  static const orchidPurple = Color(0xFFA66BF0);
  static const violet400 = Color(0xFFA78BFA);
  static const lavenderSoft = Color(0xFFC4A8FF);
  static const violet300 = Color(0xFFC4B5FD);
  static const indigo100 = Color(0xFFE0E7FF);
  static const lavenderLight = Color(0xFFECE9FF);
  static const indigo50 = Color(0xFFEEF2FF);

  // Emerald / Teal / Green
  static const emeraldDark = Color(0xFF059669);
  static const emerald800 = Color(0xFF065F46);
  static const teal600 = Color(0xFF0D9488);
  static const emerald = Color(0xFF10B981);
  static const tealDeep = Color(0xFF1E5A63);
  static const tealMuted = Color(0xFF2B6F78);
  static const heroTeal = Color(0xFF2DD4BF);
  static const green700 = Color(0xFF2E7D32);
  static const tealBright = Color(0xFF34C3A8);
  static const emeraldLight = Color(0xFF34D399);
  static const mintBright = Color(0xFF7BE3D0);
  static const mintGlow = Color(0xFF7CF2B2);
  static const limeGreen = Color(0xFF7ED957);
  static const emerald200 = Color(0xFFA7F3D0);
  static const emerald100 = Color(0xFFD1FAE5);
  static const tealTint = Color(0xFFE6F7F2);
  static const green50 = Color(0xFFE8F5E9);
  static const mintWash = Color(0xFFEBFDF4);
  static const emerald50 = Color(0xFFECFDF5);

  // Amber / Orange / Pink
  static const amber700 = Color(0xFFB45309);
  static const amber600 = Color(0xFFD97706);
  static const orangeWarm = Color(0xFFE8924F);
  static const amber100 = Color(0xFFFEF3C7);
  static const avatarPink = Color(0xFFE58AB8);
  static const pink500 = Color(0xFFEC4899);
  static const avatarPeach = Color(0xFFFFB88C);

  // Danger / Rose
  static const crimsonMuted = Color(0xFFB5404E);
  static const redDark = Color(0xFFC8312F);
  static const crimsonBright = Color(0xFFD93A4F);
  static const red600 = Color(0xFFDC2626);
  static const roseCrimson = Color(0xFFE04357);
  static const coralSoft = Color(0xFFE5757C);
  static const red500 = Color(0xFFEF4444);
  static const roseBorderSoft = Color(0xFFF1DFE1);
  static const red300 = Color(0xFFFCA5A5);
  static const roseTintSoft = Color(0xFFFDE3E3);
  static const roseWash = Color(0xFFFDE3E6);
  static const red100 = Color(0xFFFEE2E2);
  static const alertRed = Color(0xFFFF383C);
  static const coralLight = Color(0xFFFF8A93);
  static const roseBorder = Color(0xFFFFD9DC);
  static const roseSurfaceTint = Color(0xFFFFEDEF);
  static const roseSnow = Color(0xFFFFF6F6);
  static const roseSurfaceSoft = Color(0xFFFFF7F7);

  // Shadows & Translucent Hex Overlays
  static const sky100Transparent = Color(0x00E0F2FE);
  static const shadowSlate04 = Color(0x0A1E293B);
  static const shadowIndigo04 = Color(0x0A3C4682);
  static const shadowBlack06 = Color(0x0F000000);
  static const shadowIndigo06 = Color(0x0F3C4682);
  static const shadowBlue06 = Color(0x0F5064B4);
  static const shadowIndigo07 = Color(0x123C4682);
  static const shadowBlack08 = Color(0x14000000);
  static const shadowNavy08 = Color(0x14465096);
  static const cyan10 = Color(0x1A63C7F7);
  static const red10 = Color(0x1AEF4444);
  static const link12 = Color(0x1F2563EB);
  static const heroBlue12 = Color(0x1F5B8DEF);
  static const alertRed12 = Color(0x1FFF383C);
  static const violet15 = Color(0x268B7CF8);
  static const cyan18 = Color(0x2E63C7F7);
  static const black20 = Color(0x33000000);
  static const cyan20 = Color(0x3363C7F7);
  static const violet20 = Color(0x338B7CF8);
  static const periwinkle20 = Color(0x33B4C5FF);
  static const heroBlue22 = Color(0x385B8DEF);
  static const cyan22 = Color(0x3863C7F7);
  static const violet22 = Color(0x388B7CF8);
  static const heroBlue24 = Color(0x3D5B8DEF);
  static const secondary25 = Color(0x404F9BE8);
  static const heroBlue25 = Color(0x405B8DEF);
  static const cyan25 = Color(0x4063C7F7);
  static const violet25 = Color(0x408B7CF8);
  static const cyan30 = Color(0x4D63C7F7);
  static const primary30 = Color(0x4D7C6BF0);
  static const danger30 = Color(0x4DE5646B);
  static const limeGreen32 = Color(0x527ED957);
  static const emerald35 = Color(0x5910B981);
  static const heroBlue35 = Color(0x595B8DEF);
  static const cyan35 = Color(0x5963C7F7);
  static const purple35 = Color(0x598B6CF0);
  static const cyan38 = Color(0x6163C7F7);
  static const purple40 = Color(0x668B6CF0);
  static const ink45 = Color(0x731B2340);
  static const sky200Alpha80 = Color(0xCCBAE6FD);
  static const white80 = Color(0xCCFFFFFF);
  static const white85 = Color(0xD9FFFFFF);
  static const divider90 = Color(0xE6E1E6F5);
  static const skyGlass95 = Color(0xF2EAF7FC);
  static const white95 = Color(0xF2FFFFFF);

  // Translucent Glass & RGBA Overlays
  static const rgbaBlack15 = Color.fromRGBO(0, 0, 0, 0.15);
  static const rgbaEmerald20 = Color.fromRGBO(16, 185, 129, 0.2);
  static const rgbaEmerald25 = Color.fromRGBO(16, 185, 129, 0.25);
  static const rgbaEmerald35 = Color.fromRGBO(16, 185, 129, 0.35);
  static const rgbaTeal12 = Color.fromRGBO(20, 184, 166, 0.12);
  static const rgbaInk15 = Color.fromRGBO(27, 37, 64, 0.15);
  static const rgbaNavy35 = Color.fromRGBO(30, 40, 120, 0.35);
  static const rgbaSlate03 = Color.fromRGBO(30, 41, 59, 0.03);
  static const rgbaSlate04 = Color.fromRGBO(30, 41, 59, 0.04);
  static const rgbaSlate05 = Color.fromRGBO(30, 41, 59, 0.05);
  static const rgbaOceanBlue12 = Color.fromRGBO(42, 134, 212, 0.12);
  static const rgbaOceanBlue15 = Color.fromRGBO(42, 134, 212, 0.15);
  static const rgbaBlue12 = Color.fromRGBO(59, 130, 246, 0.12);
  static const rgbaBlue25 = Color.fromRGBO(59, 130, 246, 0.25);
  static const rgbaBlue35 = Color.fromRGBO(59, 130, 246, 0.35);
  static const rgbaIndigo08 = Color.fromRGBO(60, 70, 130, 0.08);
  static const rgbaCobalt06 = Color.fromRGBO(60, 80, 150, 0.06);
  static const rgbaCobalt08 = Color.fromRGBO(60, 80, 150, 0.08);
  static const rgbaCobalt12 = Color.fromRGBO(60, 80, 150, 0.12);
  static const rgbaSlateIndigo06 = Color.fromRGBO(70, 80, 150, 0.06);
  static const rgbaSlateIndigo16 = Color.fromRGBO(70, 80, 150, 0.16);
  static const rgbaSlateBlue12 = Color.fromRGBO(70, 90, 150, 0.12);
  static const rgbaCoolBlue05 = Color.fromRGBO(70, 90, 160, 0.05);
  static const rgbaCoolBlue08 = Color.fromRGBO(70, 90, 160, 0.08);
  static const rgbaPlannerBlue20 = Color.fromRGBO(79, 120, 245, 0.2);
  static const rgbaShadowBlue04 = Color.fromRGBO(80, 100, 160, 0.04);
  static const rgbaShadowBlue08 = Color.fromRGBO(80, 100, 160, 0.08);
  static const rgbaRoyalShadow06 = Color.fromRGBO(80, 100, 180, 0.06);
  static const rgbaRoyalShadow08 = Color.fromRGBO(80, 100, 180, 0.08);
  static const rgbaIndigoShadow28 = Color.fromRGBO(90, 80, 230, 0.28);
  static const rgbaPeriwinkleShadow35 = Color.fromRGBO(90, 110, 230, 0.35);
  static const rgbaRoyalBlue30 = Color.fromRGBO(91, 122, 245, 0.30);
  static const rgbaHeroBlueAlt30 = Color.fromRGBO(91, 140, 245, 0.3);
  static const rgbaHeroBlueAlt35 = Color.fromRGBO(91, 140, 245, 0.35);
  static const rgbaHeroBlue12 = Color.fromRGBO(91, 141, 239, 0.12);
  static const rgbaHeroBlue25 = Color.fromRGBO(91, 141, 239, 0.25);
  static const rgbaHeroBlue35 = Color.fromRGBO(91, 141, 239, 0.35);
  static const rgbaPrimaryBlue16 = Color.fromRGBO(91, 168, 245, 0.16);
  static const rgbaPrimaryBlue20 = Color.fromRGBO(91, 168, 245, 0.20);
  static const rgbaPeriwinkle18 = Color.fromRGBO(94, 120, 200, 0.18);
  static const rgbaIndigo500Alpha10 = Color.fromRGBO(99, 102, 241, 0.10);
  static const rgbaIndigo500Alpha12 = Color.fromRGBO(99, 102, 241, 0.12);
  static const rgbaIndigo500Alpha15 = Color.fromRGBO(99, 102, 241, 0.15);
  static const rgbaCyan12 = Color.fromRGBO(99, 199, 247, 0.12);
  static const rgbaCyan25 = Color.fromRGBO(99, 199, 247, 0.25);
  static const rgbaVioletGlow30 = Color.fromRGBO(100, 90, 240, 0.30);
  static const rgbaIrisGlow28 = Color.fromRGBO(100, 110, 245, 0.28);
  static const rgbaIrisGlow35 = Color.fromRGBO(100, 110, 245, 0.35);
  static const rgbaPeriwinkleGlow38 = Color.fromRGBO(107, 140, 255, 0.38);
  static const rgbaPeriwinkleGlow35 = Color.fromRGBO(107, 150, 255, 0.35);
  static const rgbaSkyBright12 = Color.fromRGBO(107, 170, 255, 0.12);
  static const rgbaSkyBright15 = Color.fromRGBO(107, 170, 255, 0.15);
  static const rgbaPrimary38 = Color.fromRGBO(124, 107, 240, 0.38);
  static const rgbaMintGlow32 = Color.fromRGBO(124, 242, 178, 0.32);
  static const rgbaViolet500Alpha12 = Color.fromRGBO(139, 92, 246, 0.12);
  static const rgbaViolet15 = Color.fromRGBO(139, 124, 248, 0.15);
  static const rgbaPowderBlue30 = Color.fromRGBO(143, 184, 245, 0.30);
  static const rgbaViolet400Alpha12 = Color.fromRGBO(167, 139, 248, 0.12);
  static const rgbaPurple500Alpha20 = Color.fromRGBO(168, 85, 247, 0.2);
  static const rgbaSky200Transparent = Color.fromRGBO(186, 230, 253, 0);
  static const rgbaSky200Alpha40 = Color.fromRGBO(186, 230, 253, 0.4);
  static const rgbaSky200Alpha80 = Color.fromRGBO(186, 230, 253, 0.8);
  static const rgbaIceBorder60 = Color.fromRGBO(200, 215, 245, 0.6);
  static const rgbaIceBorder70 = Color.fromRGBO(200, 215, 245, 0.70);
  static const rgbaCoolBorder90 = Color.fromRGBO(215, 225, 240, 0.9);
  static const rgbaSoftBorder60 = Color.fromRGBO(220, 230, 245, 0.6);
  static const rgbaSoftBorder80 = Color.fromRGBO(220, 230, 245, 0.8);
  static const rgbaSoftBorder90 = Color.fromRGBO(220, 230, 245, 0.9);
  static const rgbaRoseCrimson12 = Color.fromRGBO(224, 67, 87, 0.12);
  static const rgbaRoseCrimson15 = Color.fromRGBO(224, 67, 87, 0.15);
  static const rgbaSky100Alpha90 = Color.fromRGBO(224, 242, 254, 0.9);
  static const rgbaFrostBorder90 = Color.fromRGBO(225, 235, 248, 0.9);
  static const rgbaFrostBorder95 = Color.fromRGBO(225, 235, 248, 0.95);
  static const rgbaSlateBorder90 = Color.fromRGBO(226, 232, 240, 0.9);
  static const rgbaDanger12 = Color.fromRGBO(229, 100, 107, 0.12);
  static const rgbaDanger16 = Color.fromRGBO(229, 100, 107, 0.16);
  static const rgbaAvatarPink25 = Color.fromRGBO(229, 138, 184, 0.25);
  static const rgbaRed500Alpha25 = Color.fromRGBO(239, 68, 68, 0.25);
  static const rgbaWarning25 = Color.fromRGBO(245, 158, 11, 0.25);
  static const rgbaAlertRed14 = Color.fromRGBO(255, 56, 60, 0.14);
  static const rgbaWhite0 = Color.fromRGBO(255, 255, 255, 0);
  static const rgbaWhite16 = Color.fromRGBO(255, 255, 255, 0.16);
  static const rgbaWhite18 = Color.fromRGBO(255, 255, 255, 0.18);
  static const rgbaWhite25 = Color.fromRGBO(255, 255, 255, 0.25);
}
