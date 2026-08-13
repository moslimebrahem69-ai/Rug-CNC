class SampleProject {
  final String id;
  final String titleAr;
  final String titleEn;
  final String assetPath;
  final String blurbAr;

  const SampleProject({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.assetPath,
    required this.blurbAr,
  });

  static const catalog = <SampleProject>[
    SampleProject(
      id: 'cartouche_dtu',
      titleAr: 'خرطوشة DTU',
      titleEn: 'DTU Cartouche',
      assetPath: 'assets/designs/pharaoh_cartouche_dtu.png',
      blurbAr: 'مشروع تجريبي واحد — استخراج مسار نظيف',
    ),
  ];
}
