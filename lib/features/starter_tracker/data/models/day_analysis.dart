import 'daily_entry.dart';
import 'day_plan.dart';
import 'starter_attempt.dart';

enum DayVerdict {
  belumAdaData,

  sesuaiJadwal,

  masihDiBawahEkspektasi,

  sudahSiap,
}

class DayAnalysis {
  const DayAnalysis({required this.verdict, required this.message});

  final DayVerdict verdict;
  final String message;
}

DayAnalysis analyzeDay(DailyEntry entry, DayPlan plan) {
  final expectation = plan.expectation;
  if (expectation == null) {
    return const DayAnalysis(
      verdict: DayVerdict.belumAdaData,
      message: 'Belum ada yang perlu dianalisis hari ini — ikuti langkahnya saja.',
    );
  }

  final hasObservation = entry.riseMultiplier != null || entry.smellLevel != null;
  if (!hasObservation) {
    return const DayAnalysis(
      verdict: DayVerdict.belumAdaData,
      message: 'Isi kenaikan dan aroma starter untuk melihat analisisnya.',
    );
  }

  final riseOk =
      expectation.minRiseMultiplier == null || (entry.riseMultiplier ?? 0) >= expectation.minRiseMultiplier!;
  final smellOk = expectation.minSmellLevel == null ||
      (entry.smellLevel?.index ?? -1) >= expectation.minSmellLevel!.index;
  final timeOk = expectation.maxHoursToRise == null ||
      (entry.hoursToRise != null && entry.hoursToRise! <= expectation.maxHoursToRise!);

  final allOk = riseOk && smellOk && timeOk;

  if (allOk && plan.isReadinessTestDay) {
    return const DayAnalysis(
      verdict: DayVerdict.sudahSiap,
      message: 'Naik cukup tinggi, cukup cepat, dan aromanya sudah pas — starter ini tampak siap dipanggang.',
    );
  }
  if (allOk) {
    return const DayAnalysis(
      verdict: DayVerdict.sesuaiJadwal,
      message: 'Sesuai perkiraan untuk hari ini — lanjutkan rutinitas feeding.',
    );
  }

  final gaps = <String>[
    if (!riseOk) 'kenaikan masih kurang dari target',
    if (!smellOk) 'aroma belum sekuat yang diharapkan',
    if (!timeOk) 'belum naik cukup cepat',
  ];
  return DayAnalysis(
    verdict: DayVerdict.masihDiBawahEkspektasi,
    message: 'Masih di bawah ekspektasi (${gaps.join(', ')}) — wajar, terutama di dapur yang dingin. '
        'Lanjutkan feeding rutin dan cek lagi beberapa jam ke depan.',
  );
}

DayAnalysis latestAnalysisFor(StarterAttempt attempt) {
  final latestUnlocked =
      attempt.days.lastWhere((d) => d.isUnlocked, orElse: () => attempt.days.first);
  return analyzeDay(latestUnlocked, dayPlanFor(latestUnlocked.dayNumber));
}
