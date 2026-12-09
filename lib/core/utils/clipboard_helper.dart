import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Copies text to clipboard and shows a snackbar confirmation.
class ClipboardHelper {
  ClipboardHelper._();

  static Future<void> copy(BuildContext context, String text,
      {String label = 'Copied to clipboard'}) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(label)));
    }
  }
}
