import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

const platform = MethodChannel('kiosk_mode');

void showPasswordDialog(BuildContext context) {
  showDialog(
    context: context,
    barrierDismissible: false,
    builder: (_) {
      return AlertDialog(
        title: const Text("Admin Access"),
        content: TextField(
          obscureText: true,
          decoration: const InputDecoration(hintText: "Enter password"),
          onSubmitted: (value) async {
            if (value == "1234") {
              await platform.invokeMethod("exitKiosk");
            }
          },
        ),
      );
    },
  );
}
