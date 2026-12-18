import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class WaterService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  String get _uid {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) throw StateError('กรุณาเข้าสู่ระบบ');
    return user.uid;
  }

  String get todayKey {
    final d = DateTime.now();
    return '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
  }

  CollectionReference<Map<String, dynamic>> get _days =>
      _db.collection('users').doc(_uid).collection('days');
  CollectionReference<Map<String, dynamic>> get _entries =>
      _db.collection('users').doc(_uid).collection('water_entries');
  DocumentReference<Map<String, dynamic>> get _today => _days.doc(todayKey);

  Stream<Map<String, dynamic>> watchToday() => _today.snapshots().map((s) =>
      s.data() ?? {'consumedMl': 0, 'goalMl': 2000, 'weatherExtraMl': 0, 'activityExtraMl': 0});

  Future<void> saveProfile({
    required String name,
    required double weightKg,
    required int age,
  }) async {
    await _db.collection('users').doc(_uid).set({
      'name': name,
      'weightKg': weightKg,
      'age': age,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> addWater(int ml, {String source = 'บันทึกเอง'}) async {
    if (ml <= 0 || ml > 3000) throw ArgumentError('ปริมาณน้ำไม่ถูกต้อง');
    final batch = _db.batch();
    final entry = _entries.doc();
    batch.set(entry, {
      'ml': ml,
      'source': source,
      'dayKey': todayKey,
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(_today, {
      'consumedMl': FieldValue.increment(ml),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> deleteEntry(String entryId, int ml) async {
    final batch = _db.batch();
    batch.delete(_entries.doc(entryId));
    batch.set(_today, {
      'consumedMl': FieldValue.increment(-ml),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    await batch.commit();
  }

  Future<void> setGoal({
    required int baseGoal,
    required int weatherExtra,
    required int activityExtra,
  }) async {
    final total = (baseGoal + weatherExtra + activityExtra).clamp(500, 6000);
    await _today.set({
      'baseGoalMl': baseGoal,
      'weatherExtraMl': weatherExtra,
      'activityExtraMl': activityExtra,
      'goalMl': total,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> addActivity({
    required String title,
    required int minutes,
    required String intensity,
    required int extraMl,
  }) async {
    await _db.collection('users').doc(_uid).collection('activities').add({
      'title': title,
      'minutes': minutes,
      'intensity': intensity,
      'extraMl': extraMl,
      'dayKey': todayKey,
      'createdAt': FieldValue.serverTimestamp(),
    });
    final current = await _today.get();
    final data = current.data() ?? {};
    final base = (data['baseGoalMl'] as num?)?.toInt() ?? 2000;
    final weather = (data['weatherExtraMl'] as num?)?.toInt() ?? 0;
    final oldActivity = (data['activityExtraMl'] as num?)?.toInt() ?? 0;
    await setGoal(
      baseGoal: base,
      weatherExtra: weather,
      activityExtra: oldActivity + extraMl,
    );
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> watchEntries() => _entries
      .orderBy('createdAt', descending: true).limit(50).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchDays() => _days
      .orderBy('updatedAt', descending: true).limit(14).snapshots();

  Stream<QuerySnapshot<Map<String, dynamic>>> watchActivities() =>
      _db.collection('users').doc(_uid).collection('activities')
        .orderBy('createdAt', descending: true).limit(30).snapshots();

  Future<Map<String, dynamic>> getProfile() async {
    final s = await _db.collection('users').doc(_uid).get();
    return s.data() ?? {};
  }

  Future<void> updateProfile(Map<String, dynamic> values) async {
    await _db.collection('users').doc(_uid).set({
      ...values,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
