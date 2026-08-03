import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart' show DateUtils;

import 'daily_entry.dart';
import 'starter_status.dart';

class StarterAttempt extends Equatable {
  const StarterAttempt({
    required this.id,
    required this.startDate,
    required this.plannedDays,
    required this.days,
    this.status = StarterStatus.active,
    this.readyToBakeDate,
    this.movedToFridgeDate,
  });

  final String id;
  final DateTime startDate;
  final int plannedDays;
  final List<DailyEntry> days;
  final StarterStatus status;
  final DateTime? readyToBakeDate;
  final DateTime? movedToFridgeDate;

  factory StarterAttempt.start({
    required String id,
    required DateTime startDate,
    required int plannedDays,
  }) {
    final start = DateUtils.dateOnly(startDate);
    return StarterAttempt(
      id: id,
      startDate: start,
      plannedDays: plannedDays,
      days: List.generate(
        plannedDays,
        (i) => DailyEntry.forDay(i + 1, start.add(Duration(days: i))),
      ),
    );
  }

  StarterAttempt copyWith({
    List<DailyEntry>? days,
    int? plannedDays,
    StarterStatus? status,
    DateTime? readyToBakeDate,
    DateTime? movedToFridgeDate,
  }) =>
      StarterAttempt(
        id: id,
        startDate: startDate,
        plannedDays: plannedDays ?? this.plannedDays,
        days: days ?? this.days,
        status: status ?? this.status,
        readyToBakeDate: readyToBakeDate ?? this.readyToBakeDate,
        movedToFridgeDate: movedToFridgeDate ?? this.movedToFridgeDate,
      );

  Map<String, dynamic> toMap() => {
        'id': id,
        'startDate': startDate.toIso8601String(),
        'plannedDays': plannedDays,
        'days': days.map((d) => d.toMap()).toList(),
        'status': status.name,
        'readyToBakeDate': readyToBakeDate?.toIso8601String(),
        'movedToFridgeDate': movedToFridgeDate?.toIso8601String(),
      };

  factory StarterAttempt.fromMap(Map<String, dynamic> map) => StarterAttempt(
        id: map['id'] as String,
        startDate: DateTime.parse(map['startDate'] as String),
        plannedDays: map['plannedDays'] as int,
        days: (map['days'] as List)
            .map((e) => DailyEntry.fromMap(Map<String, dynamic>.from(e as Map)))
            .toList(),
        status: StarterStatus.fromName(map['status'] as String?),
        readyToBakeDate: map['readyToBakeDate'] != null
            ? DateTime.parse(map['readyToBakeDate'] as String)
            : null,
        movedToFridgeDate: map['movedToFridgeDate'] != null
            ? DateTime.parse(map['movedToFridgeDate'] as String)
            : null,
      );

  @override
  List<Object?> get props =>
      [id, startDate, plannedDays, days, status, readyToBakeDate, movedToFridgeDate];
}
