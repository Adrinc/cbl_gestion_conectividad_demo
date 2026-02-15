import 'package:flutter/material.dart';
import 'package:uyfi_network_intelligence/helpers/globals.dart';
import 'package:uyfi_network_intelligence/theme/theme.dart';

/// Simple SnackBar helper for UYFI Network Intelligence Demo
/// No real API errors, just UI feedback
class MessageHandler {
  static void showSnackBar(
    String msg, {
    Color? backgroundColor,
    Duration duration = const Duration(seconds: 3),
  }) {
    final context = snackbarKey.currentContext;
    if (context == null) return;

    final theme = AppTheme.of(context);
    final snackBar = SnackBar(
      content: Text(
        msg,
        style: TextStyle(color: Colors.white),
      ),
      backgroundColor: backgroundColor ?? theme.success,
      duration: duration,
      behavior: SnackBarBehavior.floating,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  }

  static void showSuccess(String msg) {
    final context = snackbarKey.currentContext;
    if (context == null) return;
    showSnackBar(msg, backgroundColor: AppTheme.of(context).success);
  }

  static void showError(String msg) {
    final context = snackbarKey.currentContext;
    if (context == null) return;
    showSnackBar(msg, backgroundColor: AppTheme.of(context).error);
  }

  static void showWarning(String msg) {
    final context = snackbarKey.currentContext;
    if (context == null) return;
    showSnackBar(msg, backgroundColor: AppTheme.of(context).warning);
  }
}
