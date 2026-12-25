import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:pdfx/pdfx.dart';

import '../core/settings.dart';
import '../core/theme.dart';
import '../data/library_repo.dart';
import '../data/models.dart';
import 'item_tile.dart';
import 'message.dart';
import 'neo.dart';

/// In-app viewer for PDFs and images. Reads the saved copy when there is
/// one, otherwise streams the file live.
class ViewerScreen extends StatefulWidget {
  const ViewerScreen({super.key, required this.item});
  final LibItem item;

  @override
  State<ViewerScreen> createState() => _ViewerScreenState();
}

class _ViewerScreenState extends State<ViewerScreen> {
  final _repo = LibraryRepo.instance;
  final _progress = ValueNotifier<double?>(null);
  PdfControllerPinch? _pdf;
  bool _night = Settings.instance.nightPdf;
  bool _loaded = false;
  Object? _error;

  LibItem get _item => widget.item;

  @override
  void initState() {
    super.initState();
    if (_item.type == 'pdf') {
      _pdf = PdfControllerPinch(
        document: _repo.isDownloaded(_item)
            ? PdfDocument.openFile(_repo.localFile(_item).path)
            : PdfDocument.openData(_fetch()),
        initialPage: _repo.lastPage(_item),
      );
    }
  }

  @override
  void dispose() {
    _pdf?.dispose();
    _progress.dispose();
    super.dispose();
  }

  Future<Uint8List> _fetch() async {
    final client = http.Client();
    try {
      final res = await client.send(http.Request('GET', Uri.parse(_item.dlUrl)));
      if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
      final total = res.contentLength ?? _item.size;
      final bytes = BytesBuilder(copy: false);
      var got = 0;
      await for (final chunk in res.stream) {
        bytes.add(chunk);
        got += chunk.length;
        if (total > 0) _progress.value = got / total;
      }
      _progress.value = null;
      return bytes.takeBytes();
    } finally {
      client.close();
    }
  }

  Widget _body() {
    if (_item.type == 'image') {
      final img = _repo.isDownloaded(_item)
          ? Image.file(_repo.localFile(_item))
          : Image.network(
              _item.dlUrl,
              loadingBuilder: (_, child, p) => p == null
                  ? child
                  : const Center(child: CircularProgressIndicator()),
              errorBuilder: (_, __, ___) =>
                  const Message(text: "Couldn't load this image."),
            );
      return InteractiveViewer(minScale: 0.5, maxScale: 5, child: Center(child: img));
    }
    if (_error != null) {
      return Message(
        text: "Couldn't open this PDF. Check your connection, or open it in another app.",
        action: 'Open in another app',
        onTap: () => openExternal(context, _item),
      );
    }
    final viewer = PdfViewPinch(
      controller: _pdf!,
      onPageChanged: (p) => _repo.setLastPage(_item, p),
      onDocumentLoaded: (_) => setState(() => _loaded = true),
      onDocumentError: (e) => setState(() => _error = e),
    );
    return Stack(
      children: [
        ColorFiltered(
          colorFilter: _night
              ? const ColorFilter.matrix(<double>[
                  -1, 0, 0, 0, 255, //
                  0, -1, 0, 0, 255, //
                  0, 0, -1, 0, 255, //
                  0, 0, 0, 1, 0,
                ])
              : const ColorFilter.mode(Colors.transparent, BlendMode.dst),
          child: viewer,
        ),
        ValueListenableBuilder<double?>(
          valueListenable: _progress,
          builder: (_, v, __) =>
              v == null ? const SizedBox.shrink() : LinearProgressIndicator(value: v),
        ),
        if (_loaded)
          Positioned(
            bottom: 16,
            left: 0,
            right: 0,
            child: Center(
              child: NeoBox(
                radius: 20,
                offset: 2,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                child: ValueListenableBuilder<int>(
                  valueListenable: _pdf!.pageListenable,
                  builder: (context, page, _) => Text(
                    '$page / ${_pdf!.pagesCount ?? ''}',
                    style: body(14, context.neo.line, FontWeight.w700),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(12, 8, 14, 12),
              decoration: BoxDecoration(
                border: Border(bottom: BorderSide(color: n.line, width: 2.5)),
              ),
              child: Row(
                children: [
                  NeoIconButton(
                    icon: Icons.arrow_back_rounded,
                    tooltip: 'Back',
                    onTap: () => Navigator.maybePop(context),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(_item.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: body(16, n.line, FontWeight.w700)),
                  ),
                  if (_item.type == 'pdf') ...[
                    const SizedBox(width: 8),
                    NeoIconButton(
                      icon: _night ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
                      tooltip: _night ? 'Light pages' : 'Dark pages',
                      active: _night,
                      onTap: () => setState(() => _night = !_night),
                    ),
                  ],
                  const SizedBox(width: 8),
                  DownloadButton(item: _item),
                  const SizedBox(width: 8),
                  NeoIconButton(
                    icon: Icons.more_vert,
                    tooltip: 'More',
                    onTap: () => showFileMenu(context, _item),
                  ),
                ],
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }
}
