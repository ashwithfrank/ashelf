import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'core/nav.dart';
import 'core/settings.dart';
import 'core/theme.dart';
import 'data/library_repo.dart';
import 'ui/folder_screen.dart';
import 'ui/saved_screen.dart';
import 'ui/search_screen.dart';
import 'ui/settings_screen.dart';
import 'ui/update_dialog.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Settings.instance.init();
  final repo = LibraryRepo.instance;
  await repo.init(); // local only, so the app opens instantly
  runApp(const AshelfApp());
  repo.refresh(); // then update from the network in the background
}

class AshelfApp extends StatelessWidget {
  const AshelfApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Settings.instance,
      builder: (context, _) {
        final s = Settings.instance;
        return MaterialApp(
          title: 'Ashelf',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(s.accentColor),
          darkTheme: AppTheme.dark(s.accentColor, amoled: s.amoled),
          themeMode: s.themeMode,
          // Keep status bar icons readable without an AppBar.
          builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
            value: (Theme.of(context).brightness == Brightness.dark
                    ? SystemUiOverlayStyle.light
                    : SystemUiOverlayStyle.dark)
                .copyWith(statusBarColor: Colors.transparent),
            child: child!,
          ),
          home: const Shell(),
        );
      },
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  final _pages = const [FolderScreen(), SearchScreen(), SavedScreen(), SettingsScreen()];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final s = Settings.instance;
      final due = DateTime.now().millisecondsSinceEpoch - s.lastUpdateCheck > 86400000;
      if (mounted && s.autoUpdate && due) {
        s.markUpdateChecked();
        checkForUpdates(context, silent: true);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<int>(
      valueListenable: navTab,
      builder: (context, index, _) => Scaffold(
        body: IndexedStack(index: index, children: _pages),
        bottomNavigationBar: NeoNav(index: index),
      ),
    );
  }
}

class NeoNav extends StatelessWidget {
  const NeoNav({super.key, required this.index});
  final int index;

  static const _items = [
    (Icons.local_library_outlined, 'Library'),
    (Icons.search, 'Search'),
    (Icons.bookmark_border, 'Saved'),
    (Icons.settings_outlined, 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: n.paper,
        border: Border(top: BorderSide(color: n.line, width: 2.5)),
      ),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            for (var i = 0; i < _items.length; i++)
              Expanded(
                child: Semantics(
                  button: true,
                  selected: i == index,
                  child: GestureDetector(
                    behavior: HitTestBehavior.opaque,
                    onTap: () => navTab.value = i,
                    child: Container(
                      height: 64,
                      color: i == index ? n.accent : null,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(_items[i].$1, color: i == index ? ink : n.line),
                          const SizedBox(height: 2),
                          Text(_items[i].$2,
                              style: body(12, i == index ? ink : n.line, FontWeight.w700)),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
