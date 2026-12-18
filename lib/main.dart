import 'package:flutter/material.dart';

import 'di/injection.dart';
import 'router/router.dart';
import 'services/accounts.dart';
import 'core/theme/theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await configureDependencies();
    runApp(FieldLog(getIt<Accounts>()));
  } catch (e) {
    runApp(
      MaterialApp(
        home: Scaffold(
          body: Center(
            child: TextButton(
              onPressed: main,
              child: const Text('Could not open visit storage. Retry'),
            ),
          ),
        ),
      ),
    );
  }
}

class FieldLog extends StatelessWidget {
  FieldLog(this.accounts, {super.key}) : router = createRouter(accounts);
  final Accounts accounts;
  final RouterConfig<Object> router;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: accounts,
    builder: (_, _) => MaterialApp.router(
      themeMode: accounts.mode,
      debugShowCheckedModeBanner: false,
      title: 'Field Log',
      theme: theme(Brightness.light),
      darkTheme: theme(Brightness.dark),
      routerConfig: router,
    ),
  );
}
