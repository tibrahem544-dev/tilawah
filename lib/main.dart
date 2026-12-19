import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'data/quran.dart';
import 'data/reciters.dart';
import 'screens/surah_list_screen.dart';
import 'state/player.dart';
import 'state/position_store.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const TilawahApp());
}

class _Bootstrap {
  _Bootstrap(this.quran, this.last, this.reciterId);
  final Quran quran;
  final (int, int)? last;
  final String? reciterId;
}

class TilawahApp extends StatefulWidget {
  const TilawahApp({super.key});

  @override
  State<TilawahApp> createState() => _TilawahAppState();
}

class _TilawahAppState extends State<TilawahApp> {
  late final TilawahPlayer _player;
  late Future<_Bootstrap> _boot;
  (int, int)? _last;

  @override
  void initState() {
    super.initState();
    _player = TilawahPlayer(onAyahChanged: (surah, ayah) {
      PositionStore.saveLast(surah.number, ayah);
      if (mounted) setState(() => _last = (surah.number, ayah));
    });
    _boot = _load();
  }

  Future<_Bootstrap> _load() async {
    final quran = await Quran.load();
    final last = await PositionStore.readLast();
    final reciterId = await PositionStore.readReciter();
    _last = last;
    _player.reciter = reciterById(reciterId);
    return _Bootstrap(quran, last, reciterId);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'تلاوة',
      debugShowCheckedModeBanner: false,
      locale: const Locale('ar'),
      supportedLocales: const [Locale('ar'), Locale('en')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: _buildTheme(Brightness.light),
      darkTheme: _buildTheme(Brightness.dark),
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: FutureBuilder<_Bootstrap>(
        future: _boot,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Scaffold(body: Center(child: CircularProgressIndicator()));
          }
          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text('تعذر تحميل نص القرآن.\n${snapshot.error}',
                      textAlign: TextAlign.center),
                ),
              ),
            );
          }
          final boot = snapshot.data!;
          return SurahListScreen(
            quran: boot.quran,
            player: _player,
            lastPosition: _last,
            onPositionChanged: (pos) => setState(() => _last = pos),
          );
        },
      ),
    );
  }
}

ThemeData _buildTheme(Brightness brightness) {
  final light = brightness == Brightness.light;
  final surface = light ? const Color(0xFFFBF6EC) : const Color(0xFF101615);
  final scheme = ColorScheme.fromSeed(
    seedColor: const Color(0xFF0F6B5C),
    brightness: brightness,
  ).copyWith(surface: surface);
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: surface,
    appBarTheme: AppBarTheme(
      backgroundColor: surface,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: true,
    ),
    cardTheme: CardThemeData(
      color: light ? Colors.white : const Color(0xFF1A2221),
      elevation: 0,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
    ),
  );
}
