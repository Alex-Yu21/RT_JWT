import 'package:flutter/material.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  bool _isLogin = false;
  bool _isLoading = false;

  static const _appPadding = 24.0;
  static const _smallGap = SizedBox(height: 30.0);
  static const _bigGap = SizedBox(height: 50.0);
  static const _orange = Color(0xFFF2796B);

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter your email';
    }
    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email';
    }
    return null;
  }

  Future<void> _handleSubmit() async {
    if (_formKey.currentState?.validate() ?? false) {
      setState(() => _isLoading = true);
      //TODO логика здесь или перенести все в провайдер
      setState(() => _isLoading = false);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              _isLogin ? 'Login successful!' : 'Sign up successful!',
            ),
          ),
        );
      }
    }
  }

  void _toggleAuthMode() {
    setState(() {
      _isLogin = !_isLogin;
      _formKey.currentState?.reset();
    });
  }

  @override
  Widget build(BuildContext context) {
    final TextStyle textSmall = TextStyle(
      fontSize: 12,
      color: const Color(0xFF5B5B5B),
    );
    final TextStyle textMedium = TextStyle(
      fontSize: 18,
      fontWeight: FontWeight.w800,
    );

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
                    Text(_isLogin ? 'Login' : 'Sign Up', style: textMedium),
                    SizedBox(width: 4),
                    Image.asset('assets/user.png'),
                  ],
                ),
                Text(_isLogin ? 'Welcome back' : 'Welcome', style: textSmall),
                _bigGap,
                Center(child: Image.asset('assets/login.png')),
                _smallGap,
                Center(
                  child: Text(
                    'Enter Your Email Address',
                    style: textMedium.copyWith(color: _orange),
                  ),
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
                  validator: _validateEmail,
                  enabled: !_isLoading,
                  onFieldSubmitted: (_) => _handleSubmit(),
                  keyboardType: TextInputType.emailAddress,
                ),
                _bigGap,
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _orange,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      elevation: 0,
                    ),
                    onPressed: _isLoading ? null : _handleSubmit,
                    child: _isLoading
                        ? const Center(child: CircularProgressIndicator())
                        : Text(
                            _isLogin ? 'Login' : 'Sign Up',
                            style: textMedium.copyWith(color: Colors.white),
                          ),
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
                      onPressed: _isLoading ? null : _toggleAuthMode,
                      style: TextButton.styleFrom(
                        padding: EdgeInsets.zero,
                        minimumSize: Size(0, 0),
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
