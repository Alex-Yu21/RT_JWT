import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_auth/ui/providers/auth_provider.dart';
import 'package:test_auth/ui/providers/email_validator_provider.dart'; // добавь импорт
import 'package:test_auth/ui/views/user_id_view.dart';
import 'package:test_auth/ui/widgets/code_window_widget.dart';

class AuthView extends ConsumerStatefulWidget {
  const AuthView({super.key});

  @override
  ConsumerState<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends ConsumerState<AuthView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLogin = false;

  static const _appPadding = 24.0;
  static const _smallGap = SizedBox(height: 30.0);
  static const _bigGap = SizedBox(height: 50.0);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      final email = _emailController.text.trim();

      // oтправка кода на почту
      final success = await ref.read(authProvider.notifier).sendCode(email);

      if (success && mounted) {
        // окно ввода кода
        final code = await CodeWindowWidget.show(context, email);

        // код введён, подтверждаем его
        if (code != null && code.isNotEmpty && mounted) {
          final confirmed = await ref
              .read(authProvider.notifier)
              .confirmCode(email, code);

          if (mounted) {
            // авторизация
            if (confirmed) {
              Navigator.of(context).pushReplacement(
                MaterialPageRoute(builder: (context) => const HomeView()),
              );
            }
          }
        }
      }
    }
  }

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
      ref.read(emailValidatorProvider.notifier).clearError();
    });
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final textSmall = textTheme.bodySmall!;
    final textMedium = textTheme.bodyMedium!;

    // состояние авторизации
    final authState = ref.watch(authProvider);
    final isLoading = authState.isLoading;

    // ошибки если есть
    ref.listen(authProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.error!),
            backgroundColor: Colors.red,
            duration: const Duration(seconds: 3),
          ),
        );
        // отказ = очищаем ошибку
        Future.microtask(() {
          if (mounted) {
            ref.read(authProvider.notifier).clearError();
          }
        });
      }
    });

    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(_appPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      _isLogin ? 'Login' : 'Sign Up',
                      style: textMedium.copyWith(color: Colors.black),
                    ),
                    const SizedBox(width: 4),
                    Image.asset('assets/user.png'),
                  ],
                ),
                Text(_isLogin ? 'Welcome back' : 'Welcome', style: textSmall),
                _bigGap,
                Center(child: Image.asset('assets/login.png')),
                _smallGap,
                Center(
                  child: Text('Enter Your Email Address', style: textMedium),
                ),
                _smallGap,
                TextFormField(
                  controller: _emailController,
                  decoration: InputDecoration(
                    hintText: 'Enter Email',
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  textInputAction: TextInputAction.done,
                  validator: (value) =>
                      ref.read(emailValidatorProvider.notifier).validate(value),
                  enabled: !isLoading,
                  onFieldSubmitted: (_) => _handleSubmit(),
                  keyboardType: TextInputType.emailAddress,
                ),
                _bigGap,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : _handleSubmit,
                    child: isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Text(_isLogin ? 'Login' : 'Sign Up'),
                  ),
                ),
                _bigGap,
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      _isLogin
                          ? "You Don't have an account? "
                          : "Already have an account? ",
                      style: textSmall,
                    ),
                    TextButton(
                      onPressed: isLoading ? null : _toggleAuthMode,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: const Size(0, 0),
                      ),
                      child: Text(
                        _isLogin ? 'Sign up' : 'Login',
                        style: textSmall.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
