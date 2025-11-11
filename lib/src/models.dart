class AppUser {
  final String id;
  final String name;
  final String password; // simple for demo only
  final int balance; // VND
  final int visitCount;
  final String? rfidCode;

  AppUser({
    required this.id,
    required this.name,
    required this.password,
    required this.balance,
    required this.visitCount,
    this.rfidCode,
  });

  Map<String, Object?> toMap() => {
    'name': name,
    'password': password,
    'balance': balance,
    'visitCount': visitCount,
    'rfidCode': rfidCode,
  };

  static AppUser fromMap(String id, Map<String, Object?> data) {
    return AppUser(
      id: id,
      name: (data['name'] as String?) ?? '',
      password: (data['password'] as String?) ?? '',
      balance: (data['balance'] as int?) ?? 0,
      visitCount: (data['visitCount'] as int?) ?? 0,
      rfidCode: data['rfidCode'] as String?,
    );
  }
}

class AppSettings {
  final String? bankAccount;
  final int pricePerHour; // nghìn/giờ -> store as VND

  const AppSettings({required this.bankAccount, required this.pricePerHour});

  Map<String, Object?> toMap() => {
    'bankAccount': bankAccount,
    'pricePerHour': pricePerHour,
  };

  static AppSettings fromMap(Map<String, Object?>? data) {
    data ??= {};
    return AppSettings(
      bankAccount: data['bankAccount'] as String?,
      pricePerHour: (data['pricePerHour'] as int?) ?? 0,
    );
  }
}
