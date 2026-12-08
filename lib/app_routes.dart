import 'package:cleanstack/features/backlog/views/backlog_view.dart';
import 'package:cleanstack/features/register/views/register_view.dart';
import 'package:flutter/widgets.dart';

class AppRoutes {
  const AppRoutes._();
  
  static String initial = BacklogView.route;

  static final Map<String, WidgetBuilder> routes = {
    BacklogView.route: (context) => const BacklogView(),
    RegisterView.route: (context) => const BacklogView(),
  };
}
