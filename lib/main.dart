import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_auth/ui/views/auth_view.dart';

void main() {
  final orange = const Color(0xFFF2796B);
  runApp(
    ProviderScope(
      child: MaterialApp(
        theme: ThemeData(
          textTheme: TextTheme(
            bodySmall: TextStyle(fontSize: 12, color: Color(0xFF5B5B5B)),
            bodyMedium: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
              color: orange,
            ),
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: orange,
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              elevation: 0,
              textStyle: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ),
        home: AuthView(),
      ),
    ),
  );
}
