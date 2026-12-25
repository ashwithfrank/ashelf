import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'theme.dart';

/// User preferences, saved on the device.
class Settings extends ChangeNotifier {
  Settings._();
  static final instance = Settings._();

  /// Highlight colours, matching the website's palette.
  static const accents = <Color>[
    kMustard, // default
    kSky,
    kMint,
    kPink,
    kLilac,
    Color(0xFFFF9F68), // orange
  ];

  late SharedPreferences _p;
  ThemeMode themeMode = ThemeMode.system;
  int accent = 0;
  bool amoled = false;
  bool openInApp = true;
  bool nightPdf = false;
  bool autoUpdate = true;
  int lastUpdateCheck = 0;

  Color get accentColor => accents[accent];

  Future<void> init() async {
    _p = await SharedPreferences.getInstance();
    themeMode = ThemeMode.values[(_p.getInt('themeMode') ?? 0).clamp(0, 2).toInt()];
    accent = (_p.getInt('accent') ?? 0).clamp(0, accents.length - 1).toInt();
    amoled = _p.getBool('amoled') ?? false;
    openInApp = _p.getBool('openInApp') ?? true;
    nightPdf = _p.getBool('nightPdf') ?? false;
    autoUpdate = _p.getBool('autoUpdate') ?? true;
    lastUpdateCheck = _p.getInt('lastUpdateCheck') ?? 0;
  }

  void setThemeMode(ThemeMode m) {
    themeMode = m;
    _p.setInt('themeMode', m.index);
    notifyListeners();
  }

  void setAccent(int i) {
    accent = i;
    _p.setInt('accent', i);
    notifyListeners();
  }

  void setAmoled(bool v) {
    amoled = v;
    _p.setBool('amoled', v);
    notifyListeners();
  }

  void setOpenInApp(bool v) {
    openInApp = v;
    _p.setBool('openInApp', v);
    notifyListeners();
  }

  void setNightPdf(bool v) {
    nightPdf = v;
    _p.setBool('nightPdf', v);
    notifyListeners();
  }

  void setAutoUpdate(bool v) {
    autoUpdate = v;
    _p.setBool('autoUpdate', v);
    notifyListeners();
  }

  void markUpdateChecked() {
    lastUpdateCheck = DateTime.now().millisecondsSinceEpoch;
    _p.setInt('lastUpdateCheck', lastUpdateCheck);
  }
}
