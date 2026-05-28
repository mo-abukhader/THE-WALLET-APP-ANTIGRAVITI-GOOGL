import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/wallet.dart';
import '../providers/wallet_provider.dart';
import '../theme/app_theme.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  void _showEditWalletDialog(BuildContext context, Wallet wallet) {
    final nameController = TextEditingController(text: wallet.name);
    final initialBalanceController = TextEditingController(text: wallet.initialBalance.toString());
    final formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          'تعديل إعدادات ${AppTheme.getWalletTypeName(wallet.id)}',
          textAlign: TextAlign.right,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
        content: Form(
          key: formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Wallet Name Input
              TextFormField(
                controller: nameController,
                textAlign: TextAlign.right,
                decoration: const InputDecoration(
                  labelText: 'اسم المحفظة',
                  hintText: 'كاش، الراتب، محفظة أمنية...',
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'الرجاء إدخال اسم المحفظة';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Wallet Initial Balance Input
              TextFormField(
                controller: initialBalanceController,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.right,
                textDirection: TextDirection.ltr,
                decoration: const InputDecoration(
                  labelText: 'الرصيد الافتتاحي (الأولي)',
                  prefixText: 'د.أ ',
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'الرجاء إدخال الرصيد الأولي';
                  }
                  final amount = double.tryParse(value);
                  if (amount == null || amount < 0) {
                    return 'الرجاء إدخال قيمة صحيحة تساوي صفر أو أكبر';
                  }
                  return null;
                },
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppTheme.primary,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              if (formKey.currentState!.validate()) {
                final name = nameController.text.trim();
                final initialBalance = double.tryParse(initialBalanceController.text) ?? 0.0;
                
                Provider.of<WalletProvider>(context, listen: false)
                    .updateWallet(wallet.id, name, initialBalance);
                
                Navigator.of(ctx).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('تم تحديث إعدادات المحفظة بنجاح', textAlign: TextAlign.right),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<WalletProvider>(context);
    final wallets = provider.wallets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('إعدادات المحافظ'),
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(16.0),
        itemCount: wallets.length,
        itemBuilder: (context, index) {
          final wallet = wallets[index];
          final color = AppTheme.getWalletColor(wallet.id);
          final icon = AppTheme.getWalletIcon(wallet.id);

          return Card(
            margin: const EdgeInsets.symmetric(vertical: 8.0),
            color: AppTheme.darkSurface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
              side: BorderSide(color: Colors.white.withOpacity(0.05)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20.0, vertical: 10.0),
              leading: Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 24),
              ),
              title: Text(
                wallet.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.white,
                ),
              ),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 4),
                  Text(
                    'النوع الأصلي: ${AppTheme.getWalletTypeName(wallet.id)}',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.4),
                    ),
                  ),
                  Text(
                    'الرصيد الأولي: ${wallet.initialBalance.toStringAsFixed(2)} د.أ',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.45),
                    ),
                  ),
                ],
              ),
              trailing: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${wallet.currentBalance.toStringAsFixed(2)} د.أ',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'الرصيد الحالي',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.35),
                      fontSize: 10,
                    ),
                  ),
                ],
              ),
              onTap: () => _showEditWalletDialog(context, wallet),
            ),
          );
        },
      ),
    );
  }
}
