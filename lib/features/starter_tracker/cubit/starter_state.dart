import 'package:equatable/equatable.dart';

import '../data/models/starter_attempt.dart';

enum StarterLoadStatus { initial, loading, loaded, error }

class StarterState extends Equatable {
  const StarterState({
    this.loadStatus = StarterLoadStatus.initial,
    this.attempt,
    this.errorMessage,
  });

  final StarterLoadStatus loadStatus;

  final StarterAttempt? attempt;
  final String? errorMessage;

  StarterState copyWith({
    StarterLoadStatus? loadStatus,
    StarterAttempt? attempt,
    String? errorMessage,
  }) =>
      StarterState(
        loadStatus: loadStatus ?? this.loadStatus,
        attempt: attempt ?? this.attempt,
        errorMessage: errorMessage,
      );

  @override
  List<Object?> get props => [loadStatus, attempt, errorMessage];
}
