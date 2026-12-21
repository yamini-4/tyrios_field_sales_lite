import 'dart:async';

import 'package:core_common/core_common.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:feature_leads/feature_leads.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

class _GoRouterRefreshStream extends ChangeNotifier {
  _GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.asBroadcastStream().listen((_) {
      notifyListeners();
    });
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class AppRouter {
  AppRouter({
    required AuthCubit authCubit,
    required GetIt serviceLocator,
  })  : _authCubit = authCubit,
        _getIt = serviceLocator,
        _refreshListenable = _GoRouterRefreshStream(authCubit.stream);

  final AuthCubit _authCubit;
  final GetIt _getIt;
  final _GoRouterRefreshStream _refreshListenable;

  late final GoRouter router = GoRouter(
    initialLocation: '/splash',
    refreshListenable: _refreshListenable,
    redirect: (context, state) {
      final authState = _authCubit.state;
      final location = state.matchedLocation;

      return switch (authState) {
        AuthInitial() => location == '/splash' ? null : '/splash',
        AuthUnauthenticated() => location == '/login' ? null : '/login',
        AuthAuthenticated() =>
          (location == '/splash' || location == '/login') ? '/leads' : null,
      };
    },
    routes: <RouteBase>[
      GoRoute(
        path: '/splash',
        builder: (context, state) => const Scaffold(
          body: Center(
            child: CircularProgressIndicator(),
          ),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) {
          return BlocProvider<LoginCubit>(
            create: (_) => _getIt<LoginCubit>(),
            child: LoginPage(
              envConfig: _getIt<EnvConfig>(),
              networkStatus: _getIt<NetworkStatusController>(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/leads',
        builder: (context, state) {
          final authState = _authCubit.state;
          if (authState is! AuthAuthenticated) {
            return const Scaffold(
              body: Center(child: CircularProgressIndicator()),
            );
          }

          return MultiBlocProvider(
            providers: <BlocProvider<dynamic>>[
              BlocProvider<LeadListCubit>(
                create: (_) => _getIt<LeadListCubit>()..loadInitial(),
              ),
              BlocProvider<SyncCubit>(
                create: (_) => _getIt<SyncCubit>(),
              ),
            ],
            child: LeadListPage(
              session: authState.session,
              onCreateLead: () => context.push<bool>('/leads/new'),
              onEditLead: (lead) => context.push<bool>(
                '/leads/${lead.id}/edit',
                extra: lead,
              ),
              onLogoutConfirmed: () => _authCubit.logout(),
            ),
          );
        },
      ),
      GoRoute(
        path: '/leads/new',
        builder: (context, state) {
          return BlocProvider<LeadFormCubit>(
            create: (_) => _getIt<LeadFormCubit>(),
            child: LeadFormPage(
              onSaved: () => context.pop(true),
            ),
          );
        },
      ),
      GoRoute(
        path: '/leads/:id/edit',
        builder: (context, state) {
          final extraLead = state.extra;
          if (extraLead is Lead) {
            return BlocProvider<LeadFormCubit>(
              create: (_) => _getIt<LeadFormCubit>(param1: extraLead),
              child: LeadFormPage(
                onSaved: () => context.pop(true),
              ),
            );
          }

          final leadId = state.pathParameters['id']!;
          return _AsyncLeadFormLoader(
            leadId: leadId,
            repository: _getIt<LeadsRepository>(),
            createCubit: (lead) => _getIt<LeadFormCubit>(param1: lead),
            onSaved: () => context.pop(true),
          );
        },
      ),
    ],
  );

  void dispose() {
    _refreshListenable.dispose();
    router.dispose();
  }
}

class _AsyncLeadFormLoader extends StatelessWidget {
  const _AsyncLeadFormLoader({
    required this.leadId,
    required this.repository,
    required this.createCubit,
    required this.onSaved,
  });

  final String leadId;
  final LeadsRepository repository;
  final LeadFormCubit Function(Lead lead) createCubit;
  final VoidCallback onSaved;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Result<Lead?>>(
      future: repository.getLeadById(leadId),
      builder: (context, snapshot) {
        if (!snapshot.hasData) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final lead = snapshot.data!.dataOrNull;
        if (lead == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Lead Not Found')),
            body: const Center(
              child: Text('Could not locate the requested lead.'),
            ),
          );
        }

        return BlocProvider<LeadFormCubit>(
          create: (_) => createCubit(lead),
          child: LeadFormPage(onSaved: onSaved),
        );
      },
    );
  }
}
