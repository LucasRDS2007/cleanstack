import 'package:cleanstack/features/backlog/controllers/backlog_controller.dart';
import 'package:cleanstack/features/backlog/models/debt_model.dart';
import 'package:cleanstack/features/backlog/views/backlog_view.dart';
import 'package:cleanstack/features/register/controllers/register_controller.dart';
import 'package:cleanstack/features/register/views/register_view.dart';
import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

class AppRoutes {
  const AppRoutes._();

  static String initial = BacklogView.route;

  static final Map<String, WidgetBuilder> routes = {
    BacklogView.route: (context) => ChangeNotifierProvider(
      create: (_) => BacklogController()..load(),
      child: const BacklogView(),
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
