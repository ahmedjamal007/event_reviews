import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../api/client.dart';
import '../auth/auth_provider.dart';
import '../theme.dart';
import '../widgets/ui.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _username = TextEditingController();
  final _password = TextEditingController();
  String _error = '';
  bool _loading = false;

  @override
  void dispose() {
    _username.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _onSubmit() async {
    setState(() {
      _error = '';
      _loading = true;
    });
    try {
      await context
          .read<AuthProvider>()
          .signIn(_username.text.trim(), _password.text);
    } catch (e) {
      setState(() => _error = apiError(e));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                margin: const EdgeInsets.only(bottom: Spacing.xl),
                child: Column(
                  children: [
                    Container(
                      width: 64,
                      height: 64,
                      margin: const EdgeInsets.only(bottom: Spacing.md),
                      decoration: const BoxDecoration(
                        color: AppColors.brand,
                        shape: BoxShape.circle,
                      ),
                      alignment: Alignment.center,
                      child: const Text('★',
                          style: TextStyle(
                              color: AppColors.white, fontSize: 28)),
                    ),
                    const Text('قاعة الصداقة',
                        style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.w800,
                            color: AppColors.brandDark)),
                    const SizedBox(height: 2),
                    const Text('لوحة تحكم الإدارة',
                        style: TextStyle(color: AppColors.muted)),
                  ],
                ),
              ),
              // Form
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: Spacing.xl),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    ErrorNote(message: _error),
                    AppField(
                      label: 'اسم المستخدم',
                      controller: _username,
                      placeholder: 'admin',
                      autocorrect: false,
                    ),
                    AppField(
                      label: 'كلمة المرور',
                      controller: _password,
                      placeholder: '••••••••',
                      obscureText: true,
                    ),
                    AppButton(
                      title: 'تسجيل الدخول',
                      onPressed: _onSubmit,
                      loading: _loading,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
