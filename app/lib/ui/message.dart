import 'package:flutter/material.dart';

import '../core/theme.dart';
import 'neo.dart';

/// Centred empty or error state.
class Message extends StatelessWidget {
  const Message({super.key, this.title, required this.text, this.action, this.onTap});

  final String? title;
  final String text;
  final String? action;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (title != null) ...[
              Text(title!, textAlign: TextAlign.center, style: head(22, n.line)),
              const SizedBox(height: 10),
            ],
            Text(text, textAlign: TextAlign.center, style: body(16, n.mute)),
            if (action != null) ...[
              const SizedBox(height: 20),
              NeoButton(label: action!, onTap: onTap ?? () {}),
            ],
          ],
        ),
      ),
    );
  }
}
