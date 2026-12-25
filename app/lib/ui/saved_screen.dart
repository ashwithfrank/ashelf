import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../data/library_repo.dart';
import 'item_tile.dart';
import 'message.dart';

class SavedScreen extends StatelessWidget {
  const SavedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = LibraryRepo.instance;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: repo,
          builder: (context, _) {
            final list = repo.saved();
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 28),
              children: [
                Text('Saved', style: head(30, context.neo.line)),
                const SizedBox(height: 16),
                if (list.isEmpty)
                  const Message(
                    title: 'Nothing saved yet',
                    text: 'Tap the bookmark on a file, or download it, to keep it here.',
                  ),
                for (final f in list) ...[
                  FileRow(item: f, showPath: true),
                  const SizedBox(height: 14),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
