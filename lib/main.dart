import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/content_screen.dart';
import 'screens/home_screen.dart';
import 'screens/qibla_screen.dart';
import 'screens/settings_screen.dart';
import 'services/ads_service.dart';
import 'services/notification_service.dart';
import 'widgets/ad_banner.dart';
import 'screens/zikir_screen.dart';
import 'state/app_state.dart';
import 'state/tracker_store.dart';
import 'state/zikir_store.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  await AppState.instance.load();
  await TrackerStore.instance.load();
  await ZikirStore.instance.load();
  await NotificationService.instance.init();
  runApp(const HuzurApp());
  // Açılışta bildirimleri ve widget'ı tazele (konum kayıtlıysa).
  AppState.instance.refreshSideEffects();
  // Reklamlar arka planda hazırlanır; açılışı bekletmez.
  AdsService.instance.init();
}

class HuzurApp extends StatelessWidget {
  const HuzurApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Huzur',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      home: const Shell(),
    );
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;

  void goTo(int i) => setState(() => _tab = i);

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeScreen(onOpenContent: () => goTo(2)),
      const QiblaScreen(),
      const ContentScreen(),
      const ZikirScreen(),
      const SettingsScreen(),
    ];
    return Scaffold(
      body: SafeArea(
        child: Column(children: [
          Expanded(child: IndexedStack(index: _tab, children: pages)),
          // Reklam yalnızca İçerik (2) ve Ayarlar (4) sekmelerinde.
          // Vakitler, Kıble ve Zikir ibadet anı ekranları: reklamsız.
          Visibility(
            visible: _tab == 2 || _tab == 4,
            maintainState: true,
            child: const AdBanner(),
          ),
        ]),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tab,
        onDestinationSelected: goTo,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Vakitler'),
          NavigationDestination(icon: Icon(Icons.explore_outlined), selectedIcon: Icon(Icons.explore), label: 'Kıble'),
          NavigationDestination(icon: Icon(Icons.menu_book_outlined), selectedIcon: Icon(Icons.menu_book), label: 'İçerik'),
          NavigationDestination(icon: Icon(Icons.touch_app_outlined), selectedIcon: Icon(Icons.touch_app), label: 'Zikir'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), selectedIcon: Icon(Icons.settings), label: 'Ayarlar'),
        ],
      ),
    );
  }
}
