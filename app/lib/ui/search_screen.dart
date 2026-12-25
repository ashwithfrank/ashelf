import 'package:flutter/material.dart';

import '../core/nav.dart';
import '../core/theme.dart';
import '../data/library_repo.dart';
import 'item_tile.dart';
import 'message.dart';
import 'neo.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _text = TextEditingController();
  final _focus = FocusNode();
  String? _category;

  @override
  void initState() {
    super.initState();
    navTab.addListener(_onTab);
  }

  // Show the keyboard when the Search tab is opened, hide it when leaving.
  void _onTab() {
    if (navTab.value == 1) {
      _focus.requestFocus();
    } else {
      _focus.unfocus();
    }
  }

  @override
  void dispose() {
    navTab.removeListener(_onTab);
    _text.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _changed(String _) => setState(() => _category = null);

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    final repo = LibraryRepo.instance;
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 20, 12),
              child: NeoBox(
                offset: 4,
                child: SizedBox(
                  height: 50,
                  child: Row(
                    children: [
                      const SizedBox(width: 14),
                      Icon(Icons.search, color: n.line),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _text,
                          focusNode: _focus,
                          onChanged: _changed,
                          textInputAction: TextInputAction.search,
                          cursorColor: n.line,
                          style: body(16, n.line),
                          decoration: InputDecoration(
                            border: InputBorder.none,
                            isCollapsed: true,
                            hintText: 'Search a subject, unit or year',
                            hintStyle: body(16, n.mute),
                          ),
                        ),
                      ),
                      IconButton(
                        icon: Icon(Icons.close, color: n.line),
                        tooltip: 'Clear',
                        onPressed: () {
                          _text.clear();
                          _changed('');
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Expanded(
              child: ListenableBuilder(
                listenable: repo,
                builder: (context, _) {
                  final query = _text.text.trim();
                  if (query.isEmpty) {
                    return const Message(
                        title: 'Find a file',
                        text: 'Try a subject like Java, or a year like 2025-26.');
                  }
                  final hits = repo.search(query);
                  if (hits.isEmpty) {
                    return Message(title: 'No match', text: 'Nothing found for "$query".');
                  }
                  final shown = (_category == null
                          ? hits
                          : hits.where((f) => f.category == _category))
                      .take(80)
                      .toList();
                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 4, 20, 28),
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    children: [
                      Text('${hits.length} ${hits.length == 1 ? 'file' : 'files'} found',
                          style: head(22, n.line)),
                      const SizedBox(height: 14),
                      CategoryChips(
                        categories: hits.map((f) => f.category).toSet(),
                        selected: _category,
                        onSelected: (c) => setState(() => _category = c),
                      ),
                      for (final f in shown) ...[
                        FileRow(item: f, showPath: true),
                        const SizedBox(height: 14),
                      ],
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
