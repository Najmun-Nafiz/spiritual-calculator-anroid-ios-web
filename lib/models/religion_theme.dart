import 'package:material_ui/material_ui.dart';

/// Supported religious themes for the Spiritual Calculator app.
enum ReligionType {
  islamic,
  hinduism,
  christianity,
  buddhist,
}

/// Visual tokens, artwork, and spiritual copy for each [ReligionType].
class ReligionThemeData {
  const ReligionThemeData({
    required this.id,
    required this.name,
    required this.headline,
    required this.subheadline,
    required this.headlineIsScript,
    required this.assetPath,
    required this.backgroundDark,
    required this.backgroundMid,
    required this.surfaceCard,
    required this.digitButtonColor,
    required this.digitButtonBorder,
    required this.functionButtonColor,
    required this.functionButtonBorder,
    required this.operatorButtonColor,
    required this.operatorButtonBorder,
    required this.equalsButtonColor,
    required this.equalsGlowColor,
    required this.equalsTextColor,
    required this.accentColor,
    required this.quoteColor,
    required this.navBarColor,
    required this.badgeIcon,
  });

  final ReligionType id;
  final String name;
  final String headline;
  final String subheadline;
  final bool headlineIsScript;
  final String assetPath;
  final Color backgroundDark;
  final Color backgroundMid;
  final Color surfaceCard;
  final Color digitButtonColor;
  final Color digitButtonBorder;
  final Color functionButtonColor;
  final Color functionButtonBorder;
  final Color operatorButtonColor;
  final Color operatorButtonBorder;
  final Color equalsButtonColor;
  final Color equalsGlowColor;
  final Color equalsTextColor;
  final Color accentColor;
  final Color quoteColor;
  final Color navBarColor;
  final IconData badgeIcon;

  static const List<ReligionThemeData> all = [
    ReligionThemeData(
      id: ReligionType.islamic,
      name: 'Islamic',
      headline: 'Bismillah',
      subheadline: 'In the name of Allah',
      headlineIsScript: true,
      assetPath: 'assets/images/islamic_bg.jpg',
      backgroundDark: Color(0xFF031711),
      backgroundMid: Color(0xFF072B20),
      surfaceCard: Color(0xFF0A2E23),
      digitButtonColor: Color(0xCC0D392C),
      digitButtonBorder: Color(0x66276E56),
      functionButtonColor: Color(0xCC08261D),
      functionButtonBorder: Color(0x661E5744),
      operatorButtonColor: Color(0xE6126347),
      operatorButtonBorder: Color(0x88329E78),
      equalsButtonColor: Color(0xFFF5B731),
      equalsGlowColor: Color(0x80F5B731),
      equalsTextColor: Color(0xFF1A1404),
      accentColor: Color(0xFF3FE0A3),
      quoteColor: Color(0xFFF6D27A),
      navBarColor: Color(0xF0041C14),
      badgeIcon: Icons.nights_stay_rounded,
    ),
    ReligionThemeData(
      id: ReligionType.hinduism,
      name: 'Hinduism',
      headline: '|| Om Namah Shivaya ||',
      subheadline: 'Peace, Strength & Devotion',
      headlineIsScript: false,
      assetPath: 'assets/images/hinduism_bg.jpg',
      backgroundDark: Color(0xFF1A0903),
      backgroundMid: Color(0xFF321406),
      surfaceCard: Color(0xFF361708),
      digitButtonColor: Color(0xCC3C1B0B),
      digitButtonBorder: Color(0x6678391A),
      functionButtonColor: Color(0xCC2A1207),
      functionButtonBorder: Color(0x665E2B14),
      operatorButtonColor: Color(0xE6964410),
      operatorButtonBorder: Color(0x88D97228),
      equalsButtonColor: Color(0xFFFF981A),
      equalsGlowColor: Color(0x80FF981A),
      equalsTextColor: Color(0xFF210B01),
      accentColor: Color(0xFFFFA938),
      quoteColor: Color(0xFFFFD18C),
      navBarColor: Color(0xF01C0B04),
      badgeIcon: Icons.temple_hindu_rounded,
    ),
    ReligionThemeData(
      id: ReligionType.christianity,
      name: 'Christianity',
      headline: 'God is Love',
      subheadline: 'Faith, Hope & Grace',
      headlineIsScript: false,
      assetPath: 'assets/images/christianity_bg.jpg',
      backgroundDark: Color(0xFF051029),
      backgroundMid: Color(0xFF0B214D),
      surfaceCard: Color(0xFF0E2554),
      digitButtonColor: Color(0xCC112B61),
      digitButtonBorder: Color(0x662B59B5),
      functionButtonColor: Color(0xCC0B1F47),
      functionButtonBorder: Color(0x6622478F),
      operatorButtonColor: Color(0xE61C58BD),
      operatorButtonBorder: Color(0x884F8FF5),
      equalsButtonColor: Color(0xFF5FA5FF),
      equalsGlowColor: Color(0x805FA5FF),
      equalsTextColor: Color(0xFF061533),
      accentColor: Color(0xFF72B5FF),
      quoteColor: Color(0xFFD6E8FF),
      navBarColor: Color(0xF006122E),
      badgeIcon: Icons.church_rounded,
    ),
    ReligionThemeData(
      id: ReligionType.buddhist,
      name: 'Buddhist',
      headline: 'Be Mindful',
      subheadline: 'Be Happy',
      headlineIsScript: false,
      assetPath: 'assets/images/buddhist_bg.jpg',
      backgroundDark: Color(0xFF150D03),
      backgroundMid: Color(0xFF2B1C07),
      surfaceCard: Color(0xFF2E1E09),
      digitButtonColor: Color(0xCC3B270D),
      digitButtonBorder: Color(0x66704C1D),
      functionButtonColor: Color(0xCC291B09),
      functionButtonBorder: Color(0x66593C17),
      operatorButtonColor: Color(0xE6855913),
      operatorButtonBorder: Color(0x88C28725),
      equalsButtonColor: Color(0xFFF6BE38),
      equalsGlowColor: Color(0x80F6BE38),
      equalsTextColor: Color(0xFF1D1303),
      accentColor: Color(0xFFF6BE38),
      quoteColor: Color(0xFFFCE29C),
      navBarColor: Color(0xF0170F04),
      badgeIcon: Icons.self_improvement_rounded,
    ),
  ];

  static ReligionThemeData fromType(ReligionType type) {
    return all.firstWhere(
      (t) => t.id == type,
      orElse: () => all.first,
    );
  }
}
