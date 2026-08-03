import 'smell_level.dart';

class DayExpectation {
  const DayExpectation({this.minRiseMultiplier, this.minSmellLevel, this.maxHoursToRise});

  final double? minRiseMultiplier;
  final SmellLevel? minSmellLevel;
  final int? maxHoursToRise;
}

class DayPlan {
  const DayPlan({
    required this.dayNumber,
    required this.title,
    required this.steps,
    required this.whatToExpect,
    this.expectation,
  });

  final int dayNumber;
  final String title;
  final List<String> steps;
  final String whatToExpect;
  final DayExpectation? expectation;

  bool get isReadinessTestDay => expectation?.maxHoursToRise != null;
}

const List<DayPlan> kBaseDayPlans = [
  DayPlan(
    dayNumber: 1,
    title: 'Membuat Adonan Awal',
    steps: [
      'Pastikan toples, sendok, dan tangan bersih',
      'Campurkan 50 g air dengan 50 g tepung di dalam toples',
      'Aduk sampai tidak ada tepung kering tersisa, bersihkan sisi toples',
      'Tandai tinggi adonan dengan karet gelang, lalu tutup secara longgar',
    ],
    whatToExpect: 'Adonan kental seperti pasta tebal. Belum ada tanda aktivitas — ini normal.',
  ),
  DayPlan(
    dayNumber: 2,
    title: 'Amati, Jangan Beri Makan',
    steps: [
      'Aduk starter dengan sendok bersih tanpa menambah tepung/air',
      'Bersihkan sisi toples yang kotor',
      'Tandai ulang tinggi starter, tutup longgar lagi',
    ],
    whatToExpect: 'Mungkin mulai muncul gelembung kecil atau sedikit naik. Kalau belum ada tanda, masih wajar.',
  ),
  DayPlan(
    dayNumber: 3,
    title: 'Feeding Pertama',
    steps: [
      'Buang (discard) setengah dari starter yang ada',
      'Tambahkan 50 g tepung + 50 g air ke sisa starter',
      'Aduk rata, bersihkan sisi toples',
      'Tandai tinggi awal setelah feeding, tutup longgar',
    ],
    whatToExpect: 'Mulai tercium aroma asam ringan, gelembung makin banyak.',
    expectation: DayExpectation(minSmellLevel: SmellLevel.asamRingan),
  ),
  DayPlan(
    dayNumber: 4,
    title: 'Ulangi Feeding',
    steps: [
      'Buang setengah starter',
      'Tambahkan lagi 50 g tepung + 50 g air',
      'Aduk rata, bersihkan sisi toples, tandai tinggi, tutup longgar',
    ],
    whatToExpect: 'Aroma makin tangy, mulai ada sedikit kenaikan volume.',
    expectation: DayExpectation(minRiseMultiplier: 1.2, minSmellLevel: SmellLevel.tangy),
  ),
  DayPlan(
    dayNumber: 5,
    title: 'Feeding Lebih Sering',
    steps: [
      'Cek apakah starter sudah aktif (naik & berbau tangy dari feeding terakhir)',
      'Kalau aktif: buang setengah, feeding 50 g/50 g, ulangi lagi ±12 jam kemudian',
      'Kalau belum aktif: feeding seperti biasa 1x, tunggu sampai besok',
      'Tandai tinggi tiap kali selesai feeding',
    ],
    whatToExpect: 'Kenaikan mulai lebih konsisten, aroma makin kuat.',
    expectation: DayExpectation(minRiseMultiplier: 1.5, minSmellLevel: SmellLevel.tangy),
  ),
  DayPlan(
    dayNumber: 6,
    title: 'Feeding Rutin',
    steps: [
      'Buang setengah starter, feeding 50 g/50 g seperti biasa',
      'Tandai tinggi setelah feeding, catat jam feeding untuk mengukur waktu naik',
    ],
    whatToExpect: 'Starter mungkin naik dua kali lipat dalam 6-8 jam.',
    expectation: DayExpectation(minRiseMultiplier: 2.0, maxHoursToRise: 8),
  ),
  DayPlan(
    dayNumber: 7,
    title: 'Feeding + Tes Kesiapan',
    steps: [
      'Buang setengah starter, feeding 50 g/50 g',
      'Tandai tinggi setelah feeding dan catat jamnya',
      'Setelah beberapa jam, cek: naik dua kali lipat dalam 4-6 jam dan berbau yeasty?',
      'Kalau belum, lanjutkan feeding rutin 1x sehari sampai kriteria ini terpenuhi',
    ],
    whatToExpect: 'Harusnya naik dua kali lipat dalam 4-6 jam dan berbau yeasty — tandanya starter siap dipakai.',
    expectation: DayExpectation(minRiseMultiplier: 2.0, minSmellLevel: SmellLevel.yeastyKuat, maxHoursToRise: 6),
  ),
];

DayPlan dayPlanFor(int dayNumber) {
  if (dayNumber <= kBaseDayPlans.length) return kBaseDayPlans[dayNumber - 1];
  final day7 = kBaseDayPlans.last;
  return DayPlan(
    dayNumber: dayNumber,
    title: '${day7.title} (lanjutan)',
    steps: day7.steps,
    whatToExpect: day7.whatToExpect,
    expectation: day7.expectation,
  );
}
