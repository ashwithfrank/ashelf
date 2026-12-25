import 'package:flutter/material.dart';

import '../core/format.dart';
import '../core/settings.dart';
import '../core/theme.dart';
import '../data/library_repo.dart';
import 'about_screen.dart';
import 'neo.dart';
import 'update_dialog.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _s = Settings.instance;
  final _repo = LibraryRepo.instance;

  Widget _panel(String title, List<Widget> children) => Padding(
        padding: const EdgeInsets.only(bottom: 22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: head(22, context.neo.line)),
            const SizedBox(height: 12),
            NeoBox(
              offset: 4,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ],
        ),
      );

  Widget _labels(String title, String? subtitle) => Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: body(16, context.neo.line, FontWeight.w700)),
            if (subtitle != null) Text(subtitle, style: body(13, context.neo.mute)),
          ],
        ),
      );

  Widget _toggle(String title, String subtitle, bool value, ValueChanged<bool> onChanged) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(children: [
          _labels(title, subtitle),
          const SizedBox(width: 12),
          Switch(value: value, onChanged: onChanged),
        ]),
      );

  Widget _action(IconData icon, String title, String? subtitle, VoidCallback onTap) =>
      GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(children: [
            Icon(icon, color: context.neo.line),
            const SizedBox(width: 14),
            _labels(title, subtitle),
          ]),
        ),
      );

  Future<void> _refresh() async {
    final messenger = ScaffoldMessenger.of(context);
    await _repo.refresh();
    messenger.showSnackBar(SnackBar(
        content: Text(_repo.fromCache
            ? "Couldn't reach the library. Showing the saved copy."
            : 'Library updated.')));
  }

  Future<void> _clearDownloads() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Clear downloads?'),
        content: const Text(
            'Downloaded files are removed from this phone. You can download them again anytime.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancel')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Clear')),
        ],
      ),
    );
    if (ok == true) {
      await _repo.clearDownloads();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: _s,
          builder: (context, _) {
            final n = context.neo;
            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 20, 28),
              children: [
                Text('Settings', style: head(30, n.line)),
                const SizedBox(height: 18),
                _panel('Appearance', [
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final (mode, label) in const [
                          (ThemeMode.system, 'System'),
                          (ThemeMode.light, 'Light'),
                          (ThemeMode.dark, 'Dark'),
                        ])
                          NeoChip(
                            label: label,
                            selected: _s.themeMode == mode,
                            onTap: () => _s.setThemeMode(mode),
                          ),
                      ],
                    ),
                  ),
                  _toggle('Pure black dark theme', 'Saves battery on OLED screens',
                      _s.amoled, _s.setAmoled),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Highlight colour', style: body(16, n.line, FontWeight.w700)),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            for (var i = 0; i < Settings.accents.length; i++)
                              GestureDetector(
                                onTap: () => _s.setAccent(i),
                                child: Container(
                                  width: 36,
                                  height: 36,
                                  decoration: BoxDecoration(
                                    color: Settings.accents[i],
                                    shape: BoxShape.circle,
                                    border: Border.all(color: n.line, width: 2.5),
                                  ),
                                  child: _s.accent == i
                                      ? const Icon(Icons.check, size: 20, color: ink)
                                      : null,
                                ),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ]),
                _panel('Reading', [
                  _toggle('Open files inside Ashelf', 'PDFs and images use the built-in viewer',
                      _s.openInApp, _s.setOpenInApp),
                  _toggle('Dark PDF pages', 'Start PDFs in night mode', _s.nightPdf,
                      _s.setNightPdf),
                ]),
                _panel('Library', [
                  _action(Icons.refresh, 'Refresh library', null, _refresh),
                  FutureBuilder<int>(
                    future: _repo.downloadsSize(),
                    builder: (_, snap) => _action(
                      Icons.delete_outline,
                      'Clear downloads',
                      !snap.hasData
                          ? 'Calculating...'
                          : snap.data! > 0
                              ? '${formatSize(snap.data!)} used'
                              : 'Nothing downloaded',
                      _clearDownloads,
                    ),
                  ),
                ]),
                _panel('Updates', [
                  _toggle('Check automatically', 'Once a day when you open the app',
                      _s.autoUpdate, _s.setAutoUpdate),
                  _action(Icons.system_update_outlined, 'Check for updates now', null,
                      () => checkForUpdates(context)),
                ]),
                _panel('About', [
                  _action(
                    Icons.info_outline,
                    'About Ashelf',
                    null,
                    () => Navigator.push(
                        context, MaterialPageRoute(builder: (_) => const AboutScreen())),
                  ),
                ]),
              ],
            );
          },
        ),
      ),
    );
  }
}
