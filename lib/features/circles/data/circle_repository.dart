import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';
import '../../dashboard/domain/entities.dart';
import '../../../core/errors/app_exception.dart';
import '../../auth/presentation/controllers/auth_controller.dart';
import '../../dashboard/domain/daily_log_entity.dart';

class CirclesRepository {
  final FirebaseFirestore _db;
  const CirclesRepository(this._db);

  // ── Watch user circles ────────────────────────────────────────
  Stream<List<CircleEntity>> watchUserCircles(String userId) {
    return _db
        .collection('circles')
        .where('memberIds', arrayContains: userId)
        .snapshots()
        .map((s) => s.docs.map((d) => CircleEntity.fromFirestore(d.data())).toList());
  }

  // ── Create circle ─────────────────────────────────────────────
  Future<Result<CircleEntity>> createCircle({
    required String userId,
    required String name,
    String? description,
    required int dailyTarget,
  }) async {
    try {
      final id = const Uuid().v4();
      final code = _generateCode();
      final circle = CircleEntity(
        circleId: id,
        name: name,
        description: description,
        creatorId: userId,
        memberIds: [userId],
        inviteCode: code,
        dailyTarget: dailyTarget,
        createdAt: DateTime.now(),
      );
      final batch = _db.batch();
      batch.set(_db.collection('circles').doc(id), circle.toFirestore());
      batch.update(_db.collection('users').doc(userId), {
        'circleIds': FieldValue.arrayUnion([id]),
      });
      await batch.commit();
      return Success(circle);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Join circle by code ───────────────────────────────────────
  Future<Result<CircleEntity>> joinCircle({
    required String userId,
    required String inviteCode,
  }) async {
    try {
      final query = await _db
          .collection('circles')
          .where('inviteCode', isEqualTo: inviteCode.toUpperCase().trim())
          .limit(1)
          .get();

      if (query.docs.isEmpty) return const Failure(InvalidInviteCodeException());
      final circle = CircleEntity.fromFirestore(query.docs.first.data());
      if (circle.memberIds.contains(userId)) return const Failure(AlreadyInCircleException());
      if (circle.isFull) return const Failure(CircleFullException());

      final batch = _db.batch();
      batch.update(_db.collection('circles').doc(circle.circleId), {
        'memberIds': FieldValue.arrayUnion([userId]),
      });
      batch.update(_db.collection('users').doc(userId), {
        'circleIds': FieldValue.arrayUnion([circle.circleId]),
      });
      await batch.commit();
      return Success(circle);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Get circle detail ─────────────────────────────────────────
  Stream<CircleEntity?> watchCircle(String circleId) {
    return _db.collection('circles').doc(circleId).snapshots().map((s) {
      if (!s.exists || s.data() == null) return null;
      return CircleEntity.fromFirestore(s.data()!);
    });
  }

  // ── Get circle members' today logs ────────────────────────────
  Stream<List<DailyLogEntity>> watchCircleTodayActivity(
      String circleId, List<String> memberIds) {
    if (memberIds.isEmpty) return Stream.value([]);
    final now = DateTime.now();
    final today = '${now.year.toString().padLeft(4,'0')}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    return _db
        .collection('daily_logs')
        .where('circleId', isEqualTo: circleId)
        .where('date', isEqualTo: today)
        .snapshots()
        .map((s) => s.docs.map((d) => DailyLogEntity.fromFirestore(d.data())).toList());
  }

  // ── Send spirit boost ─────────────────────────────────────────
  Future<Result<void>> sendSpiritBoost({
    required String fromUserId,
    required String fromUserName,
    required String toUserId,
    required String circleId,
    required String sticker,
    String? message,
  }) async {
    try {
      final id = const Uuid().v4();
      final interaction = InteractionEntity(
        interactionId: id,
        fromUserId: fromUserId,
        fromUserName: fromUserName,
        toUserId: toUserId,
        circleId: circleId,
        type: InteractionType.spiritBoost,
        sticker: sticker,
        message: message,
        createdAt: DateTime.now(),
      );
      await _db.collection('interactions').doc(id).set(interaction.toFirestore());
      return const Success(null);
    } on FirebaseException catch (e) {
      return Failure(FirestoreException(e.message ?? 'Error', code: e.code));
    }
  }

  // ── Watch notifications ───────────────────────────────────────
  Stream<List<InteractionEntity>> watchInteractions(String userId) {
    return _db
        .collection('interactions')
        .where('toUserId', isEqualTo: userId)
        .snapshots()
        .map((s) {
           final list = s.docs.map((d) => InteractionEntity.fromFirestore(d.data())).toList();
           list.sort((a,b) => b.createdAt.compareTo(a.createdAt));
           return list.take(20).toList();
        });
  }

  String _generateCode() {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final rand = DateTime.now().millisecondsSinceEpoch;
    return List.generate(6, (i) => chars[(rand >> (i * 4)) % chars.length]).join();
  }
}

final circlesRepositoryProvider = Provider<CirclesRepository>(
  (ref) => CirclesRepository(FirebaseFirestore.instance),
);

final userCirclesStreamProvider = StreamProvider<List<CircleEntity>>((ref) {
  final user = ref.watch(currentUserProvider);
  if (user == null) return Stream.value([]);
  return ref.read(circlesRepositoryProvider).watchUserCircles(user.uid);
});
