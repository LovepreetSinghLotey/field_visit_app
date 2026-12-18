import '../ui/sync_center.dart';
import '../ui/detail/detail.dart';

import 'package:go_router/go_router.dart';

import '../services/accounts.dart';
import '../ui/account/account.dart';
import '../ui/editor/editor.dart';
import '../ui/today/today.dart';

GoRouter createRouter(Accounts accounts) => GoRouter(
  refreshListenable: accounts,
  redirect: (_, state) {
    final login = state.uri.path == '/login';
    if (accounts.active == null) return login ? null : '/login';
    return login ? '/' : null;
  },
  routes: [
    GoRoute(path: '/login', builder: (_, _) => Login(accounts)),
    GoRoute(
      path: '/',
      builder: (_, _) => Today(accounts.visits!, accounts),
      routes: [
        GoRoute(
          path: 'visit/:id',
          builder: (_, state) =>
              VisitDetail(accounts.visits!, state.pathParameters['id']!),
        ),
        GoRoute(path: 'sync', builder: (_, _) => SyncCenter(accounts.visits!)),
        GoRoute(path: 'log', builder: (_, _) => Editor(accounts.visits!)),
        GoRoute(path: 'profile', builder: (_, _) => Profile(accounts)),
      ],
    ),
  ],
);
