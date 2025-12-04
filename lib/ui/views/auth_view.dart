import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_auth/ui/constants/ui_constans.dart';
import 'package:test_auth/ui/providers/auth_provider.dart';
import 'package:test_auth/ui/providers/email_validator_provider.dart';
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

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _setupErrorListener();
  }

  void _setupErrorListener() {
    ref.listenManual(authProvider, (previous, next) {
      if (next.error != null && next.error != previous?.error) {
        _showErrorSnackBar(next.error!);
        ref.read(authProvider.notifier).clearError();
      }
    });
  }

  void _showErrorSnackBar(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _handleSubmit() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();

    // oтправка кода на почту
    final success = await ref.read(authProvider.notifier).sendCode(email);
    if (!success || !mounted) return;

    // окно ввода кода
    final code = await CodeWindowWidget.show(context, email);
    if (code == null || code.isEmpty || !mounted) return;

    // код введён, подтверждаем его
    final confirmed = await ref
        .read(authProvider.notifier)
        .confirmCode(email, code);

    // авторизация
    if (confirmed && mounted) {
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const UserIdView()));
    }
  }

  void _toggleAuthMode() {
    setState(() => _isLogin = !_isLogin);
    _formKey.currentState?.reset();
    ref.read(emailValidatorProvider.notifier).clearError();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final authState = ref.watch(authProvider);

    return SafeArea(
      child: Scaffold(
        body: Padding(
          padding: const EdgeInsets.all(UiConstants.appPadding),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(textTheme),
                UiConstants.bigGap,
                UiConstants.smallGap,
                Center(child: Image.asset('assets/login.png')),
                UiConstants.smallGap,
                Center(
                  child: Text(
                    'Enter Your Email Address',
                    style: textTheme.bodyMedium,
                  ),
                ),
                UiConstants.smallGap,
                _buildEmailField(authState.isLoading),
                UiConstants.smallGap,
                _buildSubmitButton(authState.isLoading),
                UiConstants.bigGap,
                _buildDivider(textTheme),
                UiConstants.smallGap,
                _buildToggleAuth(textTheme, authState.isLoading),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(TextTheme textTheme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              _isLogin ? 'Login' : 'Sign Up',
              style: textTheme.bodyMedium?.copyWith(color: Colors.black),
            ),
            UiConstants.xsWidth,
            Image.asset('assets/user.png'),
          ],
        ),
        Text(_isLogin ? 'Welcome back' : 'Welcome', style: textTheme.bodySmall),
      ],
    );
  }

  Widget _buildEmailField(bool isLoading) {
    return TextFormField(
      controller: _emailController,
      decoration: InputDecoration(
        hintText: 'Enter Email',
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(UiConstants.borderRadius),
          borderSide: BorderSide.none,
        ),
      ),
      textInputAction: TextInputAction.done,
      validator: (value) =>
          ref.read(emailValidatorProvider.notifier).validate(value),
      enabled: !isLoading,
      onFieldSubmitted: (_) => _handleSubmit(),
      keyboardType: TextInputType.emailAddress,
    );
  }

  Widget _buildSubmitButton(bool isLoading) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: isLoading ? null : _handleSubmit,
        child: isLoading
            ? const CircularProgressIndicator(color: Colors.white)
            : Text(_isLogin ? 'Login' : 'Sign Up'),
      ),
    );
  }

  Widget _buildDivider(TextTheme textTheme) {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.grey[300], thickness: 2)),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: UiConstants.appPadding,
          ),
          child: Text(
            'Or',
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(child: Divider(color: Colors.grey[300], thickness: 2)),
      ],
    );
  }

  Widget _buildToggleAuth(TextTheme textTheme, bool isLoading) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          _isLogin
              ? "You Don't have an account? "
              : "Already have an account? ",
          style: textTheme.bodySmall,
        ),
        TextButton(
          onPressed: isLoading ? null : _toggleAuthMode,
          style: TextButton.styleFrom(
            padding: EdgeInsets.zero,
            minimumSize: const Size(0, 0),
          ),
          child: Text(
            _isLogin ? 'Sign up' : 'Login',
            style: textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w800),
          ),
        ),
      ],
    );
  }
}
