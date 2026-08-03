import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/models/daily_entry.dart';
import '../data/models/day_analysis.dart';
import '../data/models/smell_level.dart';
import '../data/models/starter_attempt.dart';
import '../data/models/starter_status.dart';
import '../data/starter_repository.dart';
import 'starter_state.dart';

class StarterCubit extends Cubit<StarterState> {
  StarterCubit(this._repository) : super(const StarterState());

  final StarterRepository _repository;

  Future<void> loadStarter() async {
    emit(state.copyWith(loadStatus: StarterLoadStatus.loading));
    try {
      final attempt = _repository.load();
      emit(StarterState(loadStatus: StarterLoadStatus.loaded, attempt: attempt));
    } catch (e) {
      emit(state.copyWith(loadStatus: StarterLoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> startNewStarter({DateTime? startDate, int plannedDays = 7}) {
    final attempt = StarterAttempt.start(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      startDate: startDate ?? DateTime.now(),
      plannedDays: plannedDays,
    );
    return _persist(attempt);
  }

  Future<void> toggleStep({required int dayNumber, required int stepIndex}) {
    return _updateEntry(dayNumber, (entry) => entry.withStepToggled(stepIndex));
  }

  Future<void> updateDay({
    required int dayNumber,
    String? note,
    double? riseMultiplier,
    SmellLevel? smellLevel,
    double? hoursToRise,
  }) {
    return _updateEntry(
      dayNumber,
      (entry) => entry.copyWith(
        note: note,
        riseMultiplier: riseMultiplier,
        smellLevel: smellLevel,
        hoursToRise: hoursToRise,
      ),
    );
  }

  Future<void> _updateEntry(int dayNumber, DailyEntry Function(DailyEntry) transform) {
    final attempt = state.attempt;
    if (attempt == null || attempt.status != StarterStatus.active) {
      return Future.value();
    }

    final index = attempt.days.indexWhere((d) => d.dayNumber == dayNumber);
    if (index == -1 || !attempt.days[index].isUnlocked) return Future.value();

    final updatedDays = [...attempt.days];
    updatedDays[index] = transform(updatedDays[index]);
    return _persist(attempt.copyWith(days: updatedDays));
  }

  Future<void> extendPlan({required int extraDays}) {
    final attempt = state.attempt;
    if (attempt == null) return Future.value();

    final currentLength = attempt.days.length;
    final newDays = List.generate(
      extraDays,
      (i) => DailyEntry.forDay(
        currentLength + i + 1,
        attempt.startDate.add(Duration(days: currentLength + i)),
      ),
    );
    return _persist(attempt.copyWith(
      days: [...attempt.days, ...newDays],
      plannedDays: attempt.plannedDays + extraDays,
    ));
  }

  Future<void> markReadyToBake() {
    final attempt = state.attempt;
    if (attempt == null || attempt.status != StarterStatus.active) return Future.value();
    if (latestAnalysisFor(attempt).verdict != DayVerdict.sudahSiap) return Future.value();
    return _persist(attempt.copyWith(
      status: StarterStatus.readyToBake,
      readyToBakeDate: DateTime.now(),
    ));
  }

  Future<void> moveToFridge() {
    final attempt = state.attempt;
    if (attempt == null || attempt.status != StarterStatus.readyToBake) return Future.value();
    return _persist(attempt.copyWith(
      status: StarterStatus.movedToFridge,
      movedToFridgeDate: DateTime.now(),
    ));
  }

  Future<void> resetStarter() async {
    try {
      await _repository.clear();
      emit(const StarterState(loadStatus: StarterLoadStatus.loaded, attempt: null));
    } catch (e) {
      emit(state.copyWith(loadStatus: StarterLoadStatus.error, errorMessage: e.toString()));
    }
  }

  Future<void> _persist(StarterAttempt attempt) async {
    try {
      await _repository.save(attempt);
      emit(state.copyWith(loadStatus: StarterLoadStatus.loaded, attempt: attempt));
    } catch (e) {
      emit(state.copyWith(loadStatus: StarterLoadStatus.error, errorMessage: e.toString()));
    }
  }
}
