import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_auth/ui/constants/ui_constans.dart';
import 'package:test_auth/ui/providers/auth_provider.dart';
import 'package:test_auth/ui/views/auth_view.dart';

class UserIdView extends ConsumerWidget {
  const UserIdView({super.key});

  Future<void> _handleLogout(BuildContext context, WidgetRef ref) async {
    await ref.read(authProvider.notifier).logout();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const AuthView()),
        (_) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userId = ref.watch(authProvider.select((s) => s.userId));
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(UiConstants.appPadding),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _buildUserCard(textTheme, userId),
              UiConstants.smallGap,
              _buildLogoutButton(context, ref),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildUserCard(TextTheme textTheme, String? userId) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(UiConstants.appPadding),
        child: Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('Авторизован', style: textTheme.bodyMedium),
                UiConstants.xsWidth,
                const Icon(Icons.check_circle_outline, color: Colors.green),
              ],
            ),
            Text.rich(
              TextSpan(
                children: [
                  TextSpan(
                    text: 'User ID: ',
                    style: textTheme.bodyMedium?.copyWith(
                      color: Colors.black54,
                    ),
                  ),
                  TextSpan(text: userId ?? 'N/A', style: textTheme.bodySmall),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, WidgetRef ref) {
    return ElevatedButton.icon(
      onPressed: () => _handleLogout(context, ref),
      icon: const Icon(Icons.logout),
      label: const Text('Logout'),
    );
  }
}
