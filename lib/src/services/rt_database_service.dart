import 'package:firebase_database/firebase_database.dart';
import '../models.dart';

class RealtimeDbService {
  RealtimeDbService(this._db);

  final FirebaseDatabase _db;

  DatabaseReference get _users => _db.ref('users');
  DatabaseReference get _settings => _db.ref('app/settings');

  Stream<List<AppUser>> watchUsers() {
    return _users.onValue.map((event) {
      final Object? raw = event.snapshot.value;
      if (raw == null) return <AppUser>[];
      final Map<Object?, Object?> map = raw as Map<Object?, Object?>;
      return map.entries.map((e) {
        final id = e.key.toString();
        final data = Map<String, Object?>.from(
          (e.value as Map).map((k, v) => MapEntry(k.toString(), v)),
        );
        return AppUser.fromMap(id, data);
      }).toList()..sort((a, b) => a.name.compareTo(b.name));
    });
  }

  Future<void> addUser({
    required String name,
    required String password,
    int balance = 0,
    String? rfidCode,
  }) async {
    final ref = _users.push();
    await ref.set({
      'name': name,
      'password': password,
      'balance': balance,
      'visitCount': 0,
      'rfidCode': rfidCode,
      'createdAt': ServerValue.timestamp,
    });
  }

  Future<void> deleteUser(String id) => _users.child(id).remove();

  Future<void> updateBalance(String id, int newBalance) =>
      _users.child(id).update({'balance': newBalance});

  Future<void> setRfid(String id, String? rfidCode) =>
      _users.child(id).update({'rfidCode': rfidCode});

  Stream<AppSettings> watchSettings() {
    return _settings.onValue.map((e) {
      final data = (e.snapshot.value as Map?)?.map(
        (k, v) => MapEntry(k.toString(), v),
      );
      return AppSettings.fromMap(data?.cast<String, Object?>());
    });
  }

  Future<void> updateSettings({String? bankAccount, int? pricePerHour}) async {
    final update = <String, Object?>{};
    if (bankAccount != null) update['bankAccount'] = bankAccount;
    if (pricePerHour != null) update['pricePerHour'] = pricePerHour;
    await _settings.update(update);
  }
}
