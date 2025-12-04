import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:test_auth/ui/providers/auth_provider.dart';

class CodeWindowWidget {
  static Future<String?> show(BuildContext context, String email) async {
    final controller = TextEditingController();

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) => _CodeDialog(email: email, controller: controller),
    );
  }
}

class _CodeDialog extends ConsumerWidget {
  const _CodeDialog({required this.email, required this.controller});

  final String email;
  final TextEditingController controller;

  void _handleConfirm(BuildContext context, TextTheme textTheme) {
    final code = controller.text.trim();
    if (code.isNotEmpty) {
      Navigator.of(context).pop(code);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Please enter a code', style: textTheme.bodySmall),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final textTheme = Theme.of(context).textTheme;
    final isLoading = ref.watch(authProvider.select((s) => s.isLoading));

    return AlertDialog(
      title: Text(
        'Enter the Code',
        style: textTheme.bodyMedium,
        textAlign: TextAlign.center,
      ),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('Code was sent to $email', style: textTheme.bodySmall),
          TextField(
            controller: controller,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Enter the code',
              border: OutlineInputBorder(),
            ),
            enabled: !isLoading,
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: isLoading ? null : () => Navigator.of(context).pop(),
          child: Text('Cancel', style: textTheme.bodySmall),
        ),
        ElevatedButton(
          onPressed: isLoading
              ? null
              : () => _handleConfirm(context, textTheme),
          child: isLoading
              ? const CircularProgressIndicator(color: Colors.white)
              : Text(
                  'Confirm',
                  style: textTheme.bodyMedium?.copyWith(color: Colors.white),
                ),
        ),
      ],
    );
  }
}
