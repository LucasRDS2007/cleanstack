import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/dashboard/controllers/dashboard_controller.dart';
import 'package:cleanstack/features/register/controllers/register_controller.dart';
import 'package:cleanstack/features/register/views/register_view.dart';
import 'package:cleanstack/shared/views/home_view.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class AppRoutes {
  const AppRoutes._();

  static String initial = HomeView.route;

  static final Map<String, WidgetBuilder> routes = {
    // Lista e Painel dividem o mesmo BacklogController.
    HomeView.route: (context) => MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => BacklogController()..load()),
        Provider(create: (_) => DashboardController()),
      ],
      child: const HomeView(),
    ),
    // Sem argumento, cadastra. Com uma DebtModel, abre a edição dela.
    RegisterView.route: (context) {
      final debt = ModalRoute.settingsOf(context)?.arguments as DebtModel?;
      return ChangeNotifierProvider(
        create: (_) => RegisterController(initial: debt),
        child: const RegisterView(),
      );
    },
  };
}
