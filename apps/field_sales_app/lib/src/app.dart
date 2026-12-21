import 'package:core_common/core_common.dart';
import 'package:feature_auth/feature_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import 'router/app_router.dart';

class TyriosFieldSalesApp extends StatefulWidget {
  const TyriosFieldSalesApp({
    required this.envConfig,
    required this.authCubit,
    required this.serviceLocator,
    super.key,
  });

  final EnvConfig envConfig;
  final AuthCubit authCubit;
  final GetIt serviceLocator;

  @override
  State<TyriosFieldSalesApp> createState() => _TyriosFieldSalesAppState();
}

class _TyriosFieldSalesAppState extends State<TyriosFieldSalesApp> {
  late final AppRouter _appRouter;

  @override
  void initState() {
    super.initState();
    _appRouter = AppRouter(
      authCubit: widget.authCubit,
      serviceLocator: widget.serviceLocator,
    );
  }

  @override
  void dispose() {
    _appRouter.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthCubit>.value(
      value: widget.authCubit,
      child: MaterialApp.router(
        title: widget.envConfig.appName,
        debugShowCheckedModeBanner: widget.envConfig.flavor.isDev,
        theme: ThemeData(
          useMaterial3: true,
          colorSchemeSeed: const Color(0xFF0F766E),
          brightness: Brightness.light,
        ),
        routerConfig: _appRouter.router,
      ),
    );
  }
}
