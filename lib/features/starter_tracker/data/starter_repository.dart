import 'package:hive/hive.dart';

import '../../../core/constants/hive_boxes.dart';
import 'models/starter_attempt.dart';

class StarterRepository {
  const StarterRepository(this._box);

  final Box _box;

  StarterAttempt? load() {
    final raw = _box.get(HiveKeys.currentAttempt);
    if (raw == null) return null;
    return StarterAttempt.fromMap(Map<String, dynamic>.from(raw as Map));
  }

  Future<void> save(StarterAttempt attempt) => _box.put(HiveKeys.currentAttempt, attempt.toMap());

  Future<void> clear() => _box.delete(HiveKeys.currentAttempt);
}
