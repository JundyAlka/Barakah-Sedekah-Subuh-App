import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../dashboard/domain/entities.dart';
import '../../../core/errors/app_exception.dart';
import '../../auth/presentation/controllers/auth_controller.dart';

class GoalsRepository {
  final FirebaseFirestore _db;
  const GoalsRepository(this._db);

  Stream<List<MissionEntity>> watchMissions(String userId) {
    return _db
        .collection('missions')
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map((s) {
           final list = s.docs.map((d) => MissionEntity.fromFirestore(d.data())).toList();
           list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
           return list;
        });
  }

  Future<Result<MissionEntity>> createMission({
    required String userId,
    required String title,
    required MissionCategory category,
    required int targetAmount,
    required String motivation,
    DateTime? deadline,
    String? circleId,
  }) async {
    try {
      final id = const Uuid().v4();
      final mission = MissionEntity(
        missionId: id,
        userId: userId,
        circleId: circleId,
        title: title,
        category: category,
        targetAmount: targetAmount,
        motivation: motivation,
        deadline: deadline,
        createdAt: DateTime.now(),
      );
      await _db.collection('missions').doc(id).set(mission.toFirestore());
      return Success(mission);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  Future<Result<void>> updateMissionProgress(String missionId, int amount) async {
    try {
      final ref = _db.collection('missions').doc(missionId);
      final doc = await ref.get();
      if (!doc.exists) return const Failure(DataNotFoundException());
      final data = doc.data()!;
      final newAmount = (data['currentAmount'] as int? ?? 0) + amount;
      final target = data['targetAmount'] as int? ?? 0;
      await ref.update({
        'currentAmount': newAmount,
        'isCompleted': newAmount >= target,
      });
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  Future<Result<void>> deleteMission(String missionId) async {
    try {
      await _db.collection('missions').doc(missionId).delete();
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }
}

final goalsRepositoryProvider = Provider<GoalsRepository>(
  (ref) => GoalsRepository(FirebaseFirestore.instance),
);

final missionsStreamProvider = StreamProvider<List<MissionEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return const Stream.empty();
  return ref.read(goalsRepositoryProvider).watchMissions(user.uid);
});
