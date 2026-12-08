import 'package:flutter/material.dart';

class RegisterView extends StatelessWidget {

  const RegisterView({ super.key });

  static String route = '/register';

   @override
   Widget build(BuildContext context) {
       return Scaffold(

           body: Column(children: [Text('Olá, esse é o frontend')],),
       );
  }
}