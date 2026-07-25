import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../auth/auth_provider.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final user = auth.user;

    return Container(
      color: AppColors.bg,
      padding: const EdgeInsets.all(Spacing.md),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('المستخدم',
                    style: TextStyle(
                        color: AppColors.muted, fontWeight: FontWeight.w600)),
                Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(user?.fullName ?? '',
                      style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: AppColors.text)),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text('@${user?.username ?? ''}',
                      style: const TextStyle(color: AppColors.muted)),
                ),
              ],
            ),
          ),
          AppButton(
            title: 'تسجيل الخروج',
            variant: ButtonVariant.danger,
            onPressed: () => context.read<AuthProvider>().signOut(),
          ),
        ],
      ),
    );
  }
}
