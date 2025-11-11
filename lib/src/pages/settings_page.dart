import 'package:flutter/material.dart';
import 'package:firebase_database/firebase_database.dart';
import '../services/rt_database_service.dart';
import '../models.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late final RealtimeDbService service;

  @override
  void initState() {
    super.initState();
    service = RealtimeDbService(FirebaseDatabase.instance);
  }

  Future<void> _editBank(String? current) async {
    final controller = TextEditingController(text: current ?? '');
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Số tài khoản nhận tiền'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'Số tài khoản/QR link'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () async {
              await service.updateSettings(bankAccount: controller.text.trim());
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _editPrice(int current) async {
    final controller = TextEditingController(
      text: (current ~/ 1000).toString(),
    );
    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Giá đỗ theo giờ (nghìn/giờ)'),
        content: TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(labelText: 'Giá (nghìn VND/giờ)'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Huỷ'),
          ),
          FilledButton(
            onPressed: () async {
              final nghin =
                  int.tryParse(controller.text.trim()) ?? (current ~/ 1000);
              await service.updateSettings(pricePerHour: nghin * 1000);
              if (context.mounted) Navigator.pop(context);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<AppSettings>(
      stream: service.watchSettings(),
      builder: (context, snapshot) {
        final settings =
            snapshot.data ??
            const AppSettings(bankAccount: null, pricePerHour: 0);
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Cài đặt hệ thống',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Card(
                child: ListTile(
                  title: const Text('Số tài khoản nhận tiền'),
                  subtitle: Text(settings.bankAccount ?? 'Chưa cấu hình'),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _editBank(settings.bankAccount),
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: ListTile(
                  title: const Text('Giá đỗ theo giờ'),
                  subtitle: Text('${settings.pricePerHour ~/ 1000} nghìn/giờ'),
                  trailing: const Icon(Icons.edit),
                  onTap: () => _editPrice(settings.pricePerHour),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
