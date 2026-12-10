import 'package:cleanstack/app_routes.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:intl/intl.dart';

/// Ponto único de inicialização do app, chamado na `main` antes do `runApp`.
///
/// Serve para manter a `main` enxuta: tudo que precisa rodar na largada
/// (Firebase, RemoteConfig, storage, checar sessão...) entra aqui, dentro de
/// [init]. No fim, [init] decide a [initialRoute] e, se for o caso, os
/// argumentos ([message]) que a rota inicial deve receber.
///
/// ```dart
/// Future<void> main() async {
///   WidgetsFlutterBinding.ensureInitialized();
///   await Initializer.instance.init();
///   runApp(const MainApp());
/// }
/// ```
class Initializer {
  Initializer._();

  /// Instância única (singleton).
  static final Initializer instance = Initializer._();

  /// Rota exibida ao abrir o app. Definida em [init].
  String initialRoute = AppRoutes.initial;

  /// Argumento opcional entregue à rota inicial (via `settings.arguments`).
  Object? message;

  /// Roda as inicializações assíncronas e resolve a rota inicial.
  Future<void> init() async {
    // 0) Locale pt_BR para formatação de datas/moeda (ver Utils).
    Intl.defaultLocale = 'pt_BR';
    await initializeDateFormatting('pt_BR');

    // 1) Variáveis do .env (chave da IA). Sem o arquivo, o app abre
    // normalmente e só a sugestão da IA falha.
    await dotenv.load(isOptional: true);

    // 2) Serviços/plugins que exigem await antes da UI subir. Ex.:
    // await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    // await RemoteConfigService.instance.init();
    // await LocalStorage.instance.load();

    // 3) Decide por onde o app começa.
    await _resolveInitialRoute();
  }

  /// Decide a rota inicial. Troque esta lógica conforme a regra do app
  /// (ex.: se tem token salvo vai para a Home, senão para o Login).
  Future<void> _resolveInitialRoute() async {
    initialRoute = AppRoutes.initial;
    message = null;
  }
}
