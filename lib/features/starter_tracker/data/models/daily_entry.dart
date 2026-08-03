import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show DateUtils;

import 'day_plan.dart';
import 'rise_level.dart';
import 'smell_level.dart';

class DailyEntry extends Equatable {
  const DailyEntry({
    required this.dayNumber,
    required this.date,
    required this.completedSteps,
    this.note,
    this.riseMultiplier,
    this.smellLevel,
    this.hoursToRise,
  });

  final int dayNumber;
  final DateTime date;

  final List<bool> completedSteps;

  final String? note;

  final double? riseMultiplier;

  final SmellLevel? smellLevel;

  final double? hoursToRise;

  factory DailyEntry.forDay(int dayNumber, DateTime date) => DailyEntry(
        dayNumber: dayNumber,
        date: date,
        completedSteps: List.filled(dayPlanFor(dayNumber).steps.length, false),
      );

  RiseLevel? get riseLevel =>
      riseMultiplier == null ? null : classifyRiseLevel(riseMultiplier!);

  bool get isDone => completedSteps.isNotEmpty && completedSteps.every((done) => done);

  bool get isUnlocked => !DateUtils.dateOnly(date).isAfter(DateUtils.dateOnly(DateTime.now()));

  DailyEntry copyWith({
    List<bool>? completedSteps,
    String? note,
    double? riseMultiplier,
    SmellLevel? smellLevel,
    double? hoursToRise,
  }) =>
      DailyEntry(
        dayNumber: dayNumber,
        date: date,
        completedSteps: completedSteps ?? this.completedSteps,
        note: note ?? this.note,
        riseMultiplier: riseMultiplier ?? this.riseMultiplier,
        smellLevel: smellLevel ?? this.smellLevel,
        hoursToRise: hoursToRise ?? this.hoursToRise,
      );

  DailyEntry withStepToggled(int stepIndex) {
    final updated = [...completedSteps];
    updated[stepIndex] = !updated[stepIndex];
    return copyWith(completedSteps: updated);
  }

  Map<String, dynamic> toMap() => {
        'dayNumber': dayNumber,
        'date': date.toIso8601String(),
        'completedSteps': completedSteps,
        'note': note,
        'riseMultiplier': riseMultiplier,
        'smellLevel': smellLevel?.name,
        'hoursToRise': hoursToRise,
      };

  factory DailyEntry.fromMap(Map<String, dynamic> map) => DailyEntry(
        dayNumber: map['dayNumber'] as int,
        date: DateTime.parse(map['date'] as String),
        completedSteps: (map['completedSteps'] as List?)?.cast<bool>() ?? const [],
        note: map['note'] as String?,
        riseMultiplier: (map['riseMultiplier'] as num?)?.toDouble(),
        smellLevel: SmellLevel.fromName(map['smellLevel'] as String?),
        hoursToRise: (map['hoursToRise'] as num?)?.toDouble(),
      );

  @override
  List<Object?> get props =>
      [dayNumber, date, completedSteps, note, riseMultiplier, smellLevel, hoursToRise];
}
