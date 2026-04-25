import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'screens/home_screen.dart';
import 'screens/intro_screen.dart';
import 'language/language_controller.dart';
import 'favorites/favorites_store.dart';
import 'favorites/favorites_controller.dart';

// ✅ İnternet yoksa uygulamayı kilitleyen gate
import 'core/internet_gate.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<FavoritesStore>(create: (_) => FavoritesStore()),
        ChangeNotifierProvider(create: (_) => LanguageController()),
        ChangeNotifierProvider(
          create: (ctx) => FavoritesController(ctx.read<FavoritesStore>()),
        ),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,

        // 🔥 Intro ile başlat
        home: IntroScreen(),
      ),
    );
  }
}