// Runs a Firebase write and tells the user what happened with a snackbar.

import 'dart:async';

import 'package:flutter/material.dart';

Future<void> runWithFeedback(
  BuildContext context,
  Future<void> Function() action, {
  String success = 'Done',
}) async {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  try {
    await action().timeout(const Duration(seconds: 5));
    messenger.showSnackBar(
      SnackBar(content: Text(success), duration: const Duration(seconds: 2)),
    );
  } on TimeoutException {
    // Firebase keeps the write queued and sends it when the connection returns.
    messenger.showSnackBar(const SnackBar(
      content: Text('No connection. It will be sent when you\'re back online.'),
    ));
  } catch (_) {
    messenger.showSnackBar(const SnackBar(
      content: Text('Couldn\'t save. Check your connection and try again.'),
    ));
  }
}
