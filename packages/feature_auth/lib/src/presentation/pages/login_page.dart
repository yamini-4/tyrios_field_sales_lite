import 'package:core_common/core_common.dart';
import 'package:core_network/core_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubit/auth_cubit.dart';
import '../cubit/auth_state.dart';
import '../cubit/login_cubit.dart';
import '../cubit/login_state.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({
    required this.envConfig,
    required this.networkStatus,
    super.key,
  });

  final EnvConfig envConfig;
  final NetworkStatusController networkStatus;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _syncControllers(LoginState state) {
    if (_emailController.text != state.email) {
      _emailController.value = TextEditingValue(
        text: state.email,
        selection: TextSelection.collapsed(offset: state.email.length),
      );
    }
    if (_passwordController.text != state.password) {
      _passwordController.value = TextEditingValue(
        text: state.password,
        selection: TextSelection.collapsed(offset: state.password.length),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final authState = context.watch<AuthCubit>().state;
    final sessionNotice = switch (authState) {
      AuthUnauthenticated(:final message) => message,
      _ => null,
    };

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.envConfig.appName),
        actions: <Widget>[
          StreamBuilder<bool>(
            stream: widget.networkStatus.onOnlineChanged,
            initialData: widget.networkStatus.isOnline,
            builder: (context, _) {
              final simulating = widget.networkStatus.isSimulatingOffline;
              return Padding(
                padding: const EdgeInsets.only(right: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Icon(
                      simulating ? Icons.cloud_off : Icons.cloud_done_outlined,
                      size: 18,
                      color: simulating ? Colors.amber.shade800 : null,
                    ),
                    const SizedBox(width: 4),
                    const Text(
                      'Offline',
                      style: TextStyle(fontSize: 12),
                    ),
                    Switch(
                      key: const Key('login_simulate_offline_switch'),
                      value: simulating,
                      onChanged: widget.networkStatus.setSimulateOffline,
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: BlocConsumer<LoginCubit, LoginState>(
                listener: (context, state) => _syncControllers(state),
                builder: (context, state) {
                  final cubit = context.read<LoginCubit>();
                  final errorBannerText =
                      state.submitErrorMessage ?? sessionNotice;

                  return Card(
                    elevation: 2,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              CircleAvatar(
                                backgroundColor:
                                    theme.colorScheme.primaryContainer,
                                child: Icon(
                                  Icons.storefront_outlined,
                                  color: theme.colorScheme.onPrimaryContainer,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'TYRIOS Field Sales Lite',
                                      style:
                                          theme.textTheme.titleLarge?.copyWith(
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    Text(
                                      'Karnataka Retail CRM',
                                      style:
                                          theme.textTheme.bodySmall?.copyWith(
                                        color:
                                            theme.colorScheme.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              if (widget.envConfig.flavor.isDev)
                                Chip(
                                  label: const Text('DEV'),
                                  visualDensity: VisualDensity.compact,
                                  backgroundColor:
                                      theme.colorScheme.tertiaryContainer,
                                ),
                            ],
                          ),
                          const SizedBox(height: 20),
                          if (errorBannerText != null) ...<Widget>[
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.errorContainer,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Icon(
                                    Icons.error_outline,
                                    color: theme.colorScheme.onErrorContainer,
                                    size: 20,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      errorBannerText,
                                      style: TextStyle(
                                        color:
                                            theme.colorScheme.onErrorContainer,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          TextField(
                            key: const Key('login_email_field'),
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            autocorrect: false,
                            textInputAction: TextInputAction.next,
                            enabled: !state.isSubmitting,
                            onChanged: cubit.onEmailChanged,
                            decoration: InputDecoration(
                              labelText: 'Email',
                              hintText: 'rep1@tyrios.test',
                              prefixIcon: const Icon(Icons.email_outlined),
                              border: const OutlineInputBorder(),
                              errorText: state.emailError,
                            ),
                          ),
                          const SizedBox(height: 16),
                          TextField(
                            key: const Key('login_password_field'),
                            controller: _passwordController,
                            obscureText: state.obscurePassword,
                            textInputAction: TextInputAction.done,
                            enabled: !state.isSubmitting,
                            onChanged: cubit.onPasswordChanged,
                            onSubmitted: (_) => cubit.submit(),
                            decoration: InputDecoration(
                              labelText: 'Password',
                              prefixIcon: const Icon(Icons.lock_outline),
                              border: const OutlineInputBorder(),
                              errorText: state.passwordError,
                              suffixIcon: IconButton(
                                onPressed: cubit.togglePasswordVisibility,
                                icon: Icon(
                                  state.obscurePassword
                                      ? Icons.visibility_outlined
                                      : Icons.visibility_off_outlined,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          FilledButton.icon(
                            key: const Key('login_submit_button'),
                            onPressed: state.isSubmitting ? null : cubit.submit,
                            icon: state.isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : const Icon(Icons.login),
                            label: Text(
                              state.isSubmitting ? 'Signing in...' : 'Sign In',
                            ),
                          ),
                          if (widget.envConfig.showDemoHelpers) ...<Widget>[
                            const SizedBox(height: 20),
                            const Divider(),
                            const SizedBox(height: 8),
                            Text(
                              'Quick-fill Demo Accounts (Dev only)',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                ActionChip(
                                  avatar: const Icon(Icons.person_outline, size: 16),
                                  label: const Text('Rep 1'),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => cubit.fillDemoCredentials(
                                            email: MockSeedData.rep1Email,
                                            password: r'Pass@123',
                                          ),
                                ),
                                ActionChip(
                                  avatar: const Icon(Icons.person_outline, size: 16),
                                  label: const Text('Rep 2'),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => cubit.fillDemoCredentials(
                                            email: MockSeedData.rep2Email,
                                            password: r'Pass@123',
                                          ),
                                ),
                                ActionChip(
                                  avatar: const Icon(
                                    Icons.verified_user_outlined,
                                    size: 16,
                                  ),
                                  label: const Text('Manager'),
                                  onPressed: state.isSubmitting
                                      ? null
                                      : () => cubit.fillDemoCredentials(
                                            email: MockSeedData.managerEmail,
                                            password: r'Pass@123',
                                          ),
                                ),
                              ],
                            ),
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
