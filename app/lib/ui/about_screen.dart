import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../core/config.dart';
import '../core/theme.dart';
import 'neo.dart';
import 'update_dialog.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Widget _link(IconData icon, String title, String value, {String? url}) {
    return ListTile(
      leading: Icon(icon),
      title: Text(title, style: body(16, null, FontWeight.w700)),
      subtitle: Text(value, style: body(13)),
      onTap: url == null
          ? null
          : () => launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }

  @override
  Widget build(BuildContext context) {
    final n = context.neo;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 20, 28),
          children: [
            const NeoHeader(title: 'About'),
            const SizedBox(height: 24),
            const Center(child: BrandMark(size: 96)),
            const SizedBox(height: 12),
            Center(child: Text('Ashelf', style: head(36, n.line))),
            Center(
              child: FutureBuilder<PackageInfo>(
                future: PackageInfo.fromPlatform(),
                builder: (_, s) => Text(
                  s.hasData ? 'Version ${s.data!.version} (${s.data!.buildNumber})' : '',
                  style: body(14, n.mute),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'A study library for notes, question papers and records, with offline reading.',
              textAlign: TextAlign.center,
              style: body(16, n.line),
            ),
            const SizedBox(height: 22),
            NeoBox(
              offset: 4,
              child: Material(
                type: MaterialType.transparency,
                child: Column(
                  children: [
                    _link(Icons.person_outline, 'Developer', 'Ashwith Frank',
                        url: Config.portfolioUrl),
                    _link(Icons.auto_awesome_outlined, 'Powered by', 'AlphaOmega Studio'),
                    _link(Icons.code, 'App source code', 'github.com/ashwithfrank/ashelf',
                        url: Config.appRepoUrl),
                    _link(Icons.folder_copy_outlined, 'Library files',
                        'github.com/ashwithfrank/ashelf-library',
                        url: Config.libraryRepoUrl),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Center(
              child: NeoButton(
                label: 'Check for updates',
                icon: Icons.system_update_outlined,
                onTap: () => checkForUpdates(context),
              ),
            ),
            const SizedBox(height: 12),
            Center(
              child: TextButton(
                onPressed: () =>
                    showLicensePage(context: context, applicationName: 'Ashelf'),
                child: const Text('Open-source licences'),
              ),
            ),
            Center(child: Text('© 2026 AlphaOmega Studio', style: body(13, n.mute))),
          ],
        ),
      ),
    );
  }
}
