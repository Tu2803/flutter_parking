import 'package:cloud_firestore/cloud_firestore.dart';
import '../models.dart';

class FirestoreService {
  FirestoreService(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, Object?>> get _users =>
      _db.collection('users');
  DocumentReference<Map<String, Object?>> get _settings =>
      _db.collection('app').doc('settings');

  Stream<List<AppUser>> watchUsers() {
    return _users
        .orderBy('name')
        .snapshots()
        .map(
          (s) => s.docs.map((d) => AppUser.fromMap(d.id, d.data())).toList(),
        );
  }

  Future<void> addUser({
    required String name,
    required String password,
    int balance = 0,
    String? rfidCode,
  }) async {
    await _users.add({
      'name': name,
      'password': password,
      'balance': balance,
      'visitCount': 0,
      'rfidCode': rfidCode,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  Future<void> deleteUser(String id) => _users.doc(id).delete();

  Future<void> updateBalance(String id, int newBalance) =>
      _users.doc(id).update({'balance': newBalance});

  Future<void> setRfid(String id, String? rfidCode) =>
      _users.doc(id).update({'rfidCode': rfidCode});

  Stream<AppSettings> watchSettings() {
    return _settings.snapshots().map((d) => AppSettings.fromMap(d.data()));
  }

  Future<void> updateSettings({String? bankAccount, int? pricePerHour}) async {
    final update = <String, Object?>{};
    if (bankAccount != null) update['bankAccount'] = bankAccount;
    if (pricePerHour != null) update['pricePerHour'] = pricePerHour;
    await _settings.set(update, SetOptions(merge: true));
  }
}
