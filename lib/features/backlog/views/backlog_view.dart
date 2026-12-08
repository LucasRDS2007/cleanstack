
import 'package:flutter/material.dart';

class BacklogView extends StatelessWidget {

  static String route = '/backlog';

  const BacklogView({ super.key });

   @override
   Widget build(BuildContext context) {
       return Scaffold(
            body: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text('Olá, esse é o frontend')],),
       );
  }
}