enum SmellLevel {
  belumBerbau,
  asamRingan,
  tangy,
  yeastyKuat;

  String get label => switch (this) {
        SmellLevel.belumBerbau => 'Belum berbau',
        SmellLevel.asamRingan => 'Asam ringan',
        SmellLevel.tangy => 'Tangy',
        SmellLevel.yeastyKuat => 'Yeasty kuat',
      };

  static SmellLevel? fromName(String? name) {
    if (name == null) return null;
    return SmellLevel.values.firstWhere((s) => s.name == name);
  }
}
