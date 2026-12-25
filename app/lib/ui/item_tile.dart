import 'package:flutter/material.dart';
import 'package:open_filex/open_filex.dart';
import 'package:share_plus/share_plus.dart';

import '../core/format.dart';
import '../core/settings.dart';
import '../core/theme.dart';
import '../data/library_repo.dart';
import '../data/models.dart';
import 'folder_screen.dart';
import 'neo.dart';
import 'viewer_screen.dart';

/// Opens PDFs and images in the built-in viewer, anything else in another app.
Future<void> openItem(BuildContext context, LibItem item) async {
  final inApp =
      Settings.instance.openInApp && (item.type == 'pdf' || item.type == 'image');
  if (inApp) {
    await Navigator.push(
        context, MaterialPageRoute(builder: (_) => ViewerScreen(item: item)));
  } else {
    await openExternal(context, item);
  }
}

/// Downloads the file if needed, then opens it in the phone's PDF/file app.
Future<void> openExternal(BuildContext context, LibItem item) async {
  final messenger = ScaffoldMessenger.of(context);
  try {
    final file = await LibraryRepo.instance.download(item);
    final result = await OpenFilex.open(file.path);
    if (result.type != ResultType.done) {
      messenger.showSnackBar(SnackBar(
          content: Text('No app on this phone can open ${item.ext.toUpperCase()} files.')));
    }
  } catch (_) {
    messenger.showSnackBar(const SnackBar(
        content: Text("Couldn't download the file. Check your connection and try again.")));
  }
}

/// Extra actions for a file (long-press, or the viewer's menu button).
void showFileMenu(BuildContext context, LibItem item) {
  final repo = LibraryRepo.instance;
  showModalBottomSheet<void>(
    context: context,
    builder: (sheet) {
      Widget action(IconData icon, String label, VoidCallback run) => ListTile(
            leading: Icon(icon),
            title: Text(label, style: body(16, null, FontWeight.w700)),
            onTap: () {
              Navigator.pop(sheet);
              run();
            },
          );
      return SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            action(Icons.open_in_new, 'Open in another app',
                () => openExternal(context, item)),
            action(Icons.share_outlined, 'Share link',
                () => Share.share('${item.title}\n${item.url}')),
            if (repo.isDownloaded(item))
              action(Icons.delete_outline, 'Delete download',
                  () => repo.deleteDownload(item)),
          ],
        ),
      );
    },
  );
}

/// Download button that shows progress and whether the file is saved offline.
class DownloadButton extends StatelessWidget {
  const DownloadButton({super.key, required this.item});
  final LibItem item;

  @override
  Widget build(BuildContext context) {
    final repo = LibraryRepo.instance;
    return ListenableBuilder(
      listenable: repo,
      builder: (context, _) {
        final p = repo.progress[item.path];
        if (p != null) {
          return NeoBox(
            radius: 10,
            offset: 2,
            child: SizedBox(
              width: 40,
              height: 40,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: CircularProgressIndicator(
                    value: p, strokeWidth: 3, color: context.neo.line),
              ),
            ),
          );
        }
        final done = repo.isDownloaded(item);
        return NeoIconButton(
          icon: done ? Icons.download_done_rounded : Icons.download_rounded,
          tooltip: done ? 'Saved for offline' : 'Download for offline',
          onTap: () async {
            final messenger = ScaffoldMessenger.of(context);
            if (done) {
              messenger.showSnackBar(const SnackBar(
                  content: Text('Already on your phone. Long-press the file to delete it.')));
              return;
            }
            try {
              await repo.download(item);
            } catch (_) {
              messenger.showSnackBar(const SnackBar(
                  content: Text("Couldn't download. Check your connection and try again.")));
            }
          },
        );
      },
    );
  }
}

class FileRow extends StatelessWidget {
  const FileRow({super.key, required this.item, this.showPath = false});
  final LibItem item;
  final bool showPath;

  @override
  Widget build(BuildContext context) {
    final repo = LibraryRepo.instance;
    final n = context.neo;
    final saved = repo.favs.contains(item.path);
    final where = item.parent.split('/').skip(1).join(' / ');
    final color = categoryColor(item.category);

    return NeoBox(
      padding: const EdgeInsets.all(10),
      onTap: () => openItem(context, item),
      onLongPress: () => showFileMenu(context, item),
      child: Row(
        children: [
          IconTile(
            icon: item.type == 'image' ? Icons.image_outlined : Icons.description_outlined,
            color: color,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: body(15, n.line, FontWeight.w700)),
                if (showPath && where.isNotEmpty)
                  Text(where,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: body(13, n.mute)),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Tag(label: categoryLabels[item.category] ?? 'Notes', color: color),
                    if (item.year != null) Tag(label: item.year!),
                    if (item.size > 0)
                      Text(formatSize(item.size), style: body(13, n.mute)),
                    if (repo.isNew(item)) const Tag(label: 'New', color: kPink),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          NeoIconButton(
            icon: saved ? Icons.bookmark : Icons.bookmark_border,
            tooltip: saved ? 'Remove from Saved' : 'Save',
            active: saved,
            onTap: () => repo.toggleFav(item),
          ),
          const SizedBox(width: 8),
          DownloadButton(item: item),
        ],
      ),
    );
  }
}

void _openFolder(BuildContext context, LibItem item) => Navigator.push(
    context, MaterialPageRoute(builder: (_) => FolderScreen(path: item.path)));

class FolderRow extends StatelessWidget {
  const FolderRow({super.key, required this.item, required this.index});
  final LibItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return NeoBox(
      padding: const EdgeInsets.all(10),
      onTap: () => _openFolder(context, item),
      child: Row(
        children: [
          IconTile(
              icon: Icons.folder_outlined,
              color: kCourseColors[index % kCourseColors.length]),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.name, style: body(16, n.line, FontWeight.w700)),
                Text(countFiles(LibraryRepo.instance.fileCount(item.path)),
                    style: body(13, n.mute)),
              ],
            ),
          ),
          Icon(Icons.chevron_right, color: n.mute),
        ],
      ),
    );
  }
}

/// A course drawn as a book with a spine.
class BookCard extends StatelessWidget {
  const BookCard({super.key, required this.item, required this.index});
  final LibItem item;
  final int index;

  @override
  Widget build(BuildContext context) {
    final repo = LibraryRepo.instance;
    final subs = repo.subfolderNames(item.path).join(', ');
    return NeoBox(
      color: kCourseColors[index % kCourseColors.length],
      radius: 14,
      offset: 5,
      onTap: () => _openFolder(context, item),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(11.5),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              CustomPaint(size: const Size(26, 0), painter: _SpinePainter()),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(item.name, style: head(38, ink)),
                      const SizedBox(height: 12),
                      Text(countFiles(repo.fileCount(item.path)),
                          style: body(14, ink)),
                      if (subs.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(subs,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: body(14, ink)),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final line = Paint()..color = ink;
    canvas.drawRect(Offset.zero & size, Paint()..color = const Color(0x24000000));
    for (final y in [18.0, 28.0, size.height - 30]) {
      canvas.drawRect(Rect.fromLTWH(0, y, size.width, 3), line);
    }
    canvas.drawRect(Rect.fromLTWH(size.width - 2.5, 0, 2.5, size.height), line);
  }

  @override
  bool shouldRepaint(_SpinePainter old) => false;
}
