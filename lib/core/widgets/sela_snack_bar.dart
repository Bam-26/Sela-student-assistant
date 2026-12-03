import 'package:flutter/material.dart';

/// Shared lifetime only: appearance continues to come from Sela's theme.
SnackBar selaSnackBar({required Widget content, SnackBarAction? action}) =>
    SnackBar(
      content: content,
      action: action,
      duration: const Duration(seconds: 3),
      persist: false,
    );
