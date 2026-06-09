import 'package:awesome_snackbar_content/awesome_snackbar_content.dart';
import 'package:flutter/material.dart';

class AppSnackbar {
  static SnackBar _build({
    required String title,
    required String message,
    required ContentType contentType,
  }) {
    return SnackBar(
      elevation: 0,
      behavior: SnackBarBehavior.floating,
      backgroundColor: Colors.transparent,
      content: AwesomeSnackbarContent(
        title: title,
        message: message,
        contentType: contentType,
      ),
    );
  }

  static void showMessenger(
    ScaffoldMessengerState messenger, {
    required String title,
    required String message,
    required ContentType contentType,
  }) {
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(_build(title: title, message: message, contentType: contentType));
  }

  static void show(
    BuildContext context, {
    required String title,
    required String message,
    required ContentType contentType,
  }) {
    showMessenger(
      ScaffoldMessenger.of(context),
      title: title,
      message: message,
      contentType: contentType,
    );
  }

  static void success(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(
      context,
      title: title,
      message: message,
      contentType: ContentType.success,
    );
  }

  static void successMessenger(
    ScaffoldMessengerState messenger, {
    required String title,
    required String message,
  }) {
    showMessenger(
      messenger,
      title: title,
      message: message,
      contentType: ContentType.success,
    );
  }

  static void failure(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(
      context,
      title: title,
      message: message,
      contentType: ContentType.failure,
    );
  }

  static void failureMessenger(
    ScaffoldMessengerState messenger, {
    required String title,
    required String message,
  }) {
    showMessenger(
      messenger,
      title: title,
      message: message,
      contentType: ContentType.failure,
    );
  }

  static void warning(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(
      context,
      title: title,
      message: message,
      contentType: ContentType.warning,
    );
  }

  static void help(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    show(
      context,
      title: title,
      message: message,
      contentType: ContentType.help,
    );
  }
}
