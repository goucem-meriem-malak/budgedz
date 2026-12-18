import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'core/theme.dart';
import 'data/store.dart';
import 'ui/shell.dart';
import 'ui/widgets.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final store = Store(prefs)..load();
  runApp(BudgedzApp(store: store));
}

class BudgedzApp extends StatelessWidget {
  const BudgedzApp({super.key, required this.store});
  final Store store;
  static final ThemeData _light = buildTheme(Brightness.light);
  static final ThemeData _dark = buildTheme(Brightness.dark);

  @override
  Widget build(BuildContext context) => StoreScope(
        store: store,
        child: Builder(builder: (ctx) {
          final st = StoreScope.of(ctx);
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Budgedz',
            locale: Locale(st.lang),
            supportedLocales: const [Locale('en'), Locale('ar'), Locale('fr')],
            localizationsDelegates: const [GlobalMaterialLocalizations.delegate, GlobalWidgetsLocalizations.delegate, GlobalCupertinoLocalizations.delegate],
            themeMode: st.mode,
            theme: _light,
            darkTheme: _dark,
            builder: (c, child) => Backdrop(child: child!),
            home: const SplashGate(child: Shell()),
          );
        }),
      );
}
