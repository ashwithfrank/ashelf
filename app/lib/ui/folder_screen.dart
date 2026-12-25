import 'package:flutter/material.dart';

import '../core/config.dart';
import '../core/theme.dart';
import '../data/library_repo.dart';
import '../data/models.dart';
import 'item_tile.dart';
import 'message.dart';
import 'neo.dart';

/// Shows a folder. At the root it shows the courses (BCA, BCOM, ...) as books.
class FolderScreen extends StatefulWidget {
  const FolderScreen({super.key, this.path = Config.rootPath});
  final String path;

  @override
  State<FolderScreen> createState() => _FolderScreenState();
}

class _FolderScreenState extends State<FolderScreen> {
  final _repo = LibraryRepo.instance;
  String? _category;

  bool get _isRoot => widget.path == Config.rootPath;

  @override
  Widget build(BuildContext context) {
    final parts = widget.path.split('/');
    return Scaffold(
      body: Column(
        children: [
          if (_isRoot)
            const AppTop()
          else
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                child: NeoHeader(
                  title: parts.last,
                  crumb: parts.length > 2
                      ? parts.sublist(1, parts.length - 1).join(' / ')
                      : 'Library',
                ),
              ),
            ),
          Expanded(
            child: ListenableBuilder(
              listenable: _repo,
              builder: (context, _) => _content(context),
            ),
          ),
        ],
      ),
    );
  }

  Widget _content(BuildContext context) {
    final n = context.neo;
    if (_repo.loading) {
      return Center(child: CircularProgressIndicator(color: n.line));
    }
    if (_repo.error != null) {
      return Message(
        title: "Couldn't load the library",
        text: 'Check your connection and try again.',
        action: 'Try again',
        onTap: _repo.refresh,
      );
    }
    final kids = _repo.children(widget.path);
    final folders = kids.where((k) => k.isFolder).toList();
    final files = kids.where((k) => !k.isFolder).toList();

    return RefreshIndicator(
      onRefresh: _repo.refresh,
      color: ink,
      backgroundColor: n.accent,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 20, 28),
        children: [
          if (_isRoot && _repo.fromCache) ...[
            NeoBox(
              color: n.accent,
              padding: const EdgeInsets.all(12),
              child: Text('Offline copy. Pull down to refresh.',
                  style: body(15, ink, FontWeight.w700)),
            ),
            const SizedBox(height: 16),
          ],
          if (kids.isEmpty)
            const Message(
                title: 'Nothing here yet',
                text: 'Files show up after they are added to the library.'),
          if (_isRoot) ..._courses(context, folders, files) else ..._folder(folders, files),
        ],
      ),
    );
  }

  List<Widget> _courses(BuildContext context, List<LibItem> folders, List<LibItem> files) {
    final line = context.neo.line;
    return [
      if (folders.isNotEmpty) ...[
        Text('Courses', style: head(22, line)),
        const SizedBox(height: 14),
      ],
      for (var i = 0; i < folders.length; i++) ...[
        BookCard(item: folders[i], index: i),
        const SizedBox(height: 16),
      ],
      if (files.isNotEmpty) ...[
        const SizedBox(height: 8),
        Text('More files', style: head(22, line)),
        const SizedBox(height: 14),
        for (final f in files) ...[FileRow(item: f), const SizedBox(height: 14)],
      ],
    ];
  }

  List<Widget> _folder(List<LibItem> folders, List<LibItem> files) {
    final shown =
        _category == null ? files : files.where((f) => f.category == _category).toList();
    return [
      CategoryChips(
        categories: files.map((f) => f.category).toSet(),
        selected: _category,
        onSelected: (c) => setState(() => _category = c),
      ),
      for (var i = 0; i < folders.length; i++) ...[
        FolderRow(item: folders[i], index: i),
        const SizedBox(height: 14),
      ],
      for (final f in shown) ...[FileRow(item: f), const SizedBox(height: 14)],
    ];
  }
}
