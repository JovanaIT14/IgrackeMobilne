import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/user_provider.dart';

class AdminSectionScaffold extends StatelessWidget {
  const AdminSectionScaffold({super.key, required this.title, this.body});

  final String title;
  final Widget? body;

  @override
  Widget build(BuildContext context) {
    if (!context.watch<UserProvider>().isAdmin) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(
          child: Text('Pristup je dozvoljen samo administratoru.'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: body,
    );
  }
}
