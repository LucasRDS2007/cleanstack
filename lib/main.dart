import 'package:cleanstack/app_routes.dart';
import 'package:cleanstack/initializer.dart';
import 'package:cleanstack/shared/theme/app_theme.dart';
import 'package:cleanstack/shared/theme/theme_controller.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Initializer.instance.init();
  runApp(const MainApp());
}

class MainApp extends StatelessWidget {
  const MainApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Controllers globais. Controllers de uma feature específica podem,
        // em vez daqui, ser providos na própria rota.
        ChangeNotifierProvider(create: (_) => ThemeController()),
      ],
      builder: (context, child) {
        return MaterialApp(
          title: 'Cleanstack',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          darkTheme: AppTheme.dark,
          themeMode: context.watch<ThemeController>().mode,
          // Um pouco mais longa que o padrão (200ms), com entrada e saída
          // suaves, para a troca de tema não parecer um piscar.
          themeAnimationDuration: const Duration(milliseconds: 350),
          themeAnimationCurve: Curves.easeInOut,
          routes: AppRoutes.routes,
          initialRoute: Initializer.instance.initialRoute,
          onGenerateInitialRoutes: (initialRouteName) {
            final builder = AppRoutes.routes[initialRouteName]!;
            return [
              MaterialPageRoute(
                settings: RouteSettings(
                  name: initialRouteName,
                  arguments: Initializer.instance.message,
                ),
                builder: builder,
              ),
            ];
          },
        );
      },
    );
  }
}
