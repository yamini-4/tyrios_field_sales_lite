import 'package:core_common/core_common.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/lead.dart';
import '../cubit/lead_list_cubit.dart';
import '../cubit/lead_list_state.dart';
import '../cubit/sync_cubit.dart';
import '../cubit/sync_state.dart';
import '../widgets/lead_status_badge.dart';

class LeadListPage extends StatefulWidget {
  const LeadListPage({
    required this.session,
    required this.onCreateLead,
    required this.onEditLead,
    required this.onLogoutConfirmed,
    super.key,
  });

  final UserSession session;
  final Future<bool?> Function() onCreateLead;
  final Future<bool?> Function(Lead lead) onEditLead;
  final VoidCallback onLogoutConfirmed;

  @override
  State<LeadListPage> createState() => _LeadListPageState();
}

class _LeadListPageState extends State<LeadListPage> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final maxScroll = _scrollController.position.maxScrollExtent;
    final currentScroll = _scrollController.offset;
    if (currentScroll >= maxScroll - 220) {
      context.read<LeadListCubit>().loadNextPage();
    }
  }

  Future<void> _confirmAndLogout(int pendingCount) async {
    if (pendingCount > 0) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Unsynced Offline Changes'),
          content: Text(
            'You have $pendingCount unsynced offline change${pendingCount == 1 ? '' : 's'}. '
            'Logging out clears local tokens and cached data. Log out anyway?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Log Out & Clear'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }
    widget.onLogoutConfirmed();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final syncState = context.watch<SyncCubit>().state;

    return Scaffold(
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const Text('Leads'),
            Text(
              '${widget.session.email} • ${widget.session.role.displayName}',
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
        actions: <Widget>[
          if (syncState.pendingCount > 0)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: ActionChip(
                avatar: syncState.isSyncing
                    ? const SizedBox(
                        width: 14,
                        height: 14,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.sync, size: 16),
                label: Text('${syncState.pendingCount} queued'),
                onPressed: syncState.isOffline
                    ? null
                    : () => context.read<SyncCubit>().syncNow(),
              ),
            ),
          const SizedBox(width: 4),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                syncState.isSimulatingOffline
                    ? Icons.cloud_off
                    : Icons.cloud_done_outlined,
                size: 18,
                color: syncState.isSimulatingOffline
                    ? Colors.amber.shade800
                    : null,
              ),
              Switch(
                key: const Key('leads_simulate_offline_switch'),
                value: syncState.isSimulatingOffline,
                onChanged: context.read<SyncCubit>().toggleSimulateOffline,
              ),
            ],
          ),
          IconButton(
            key: const Key('leads_logout_button'),
            tooltip: 'Log out',
            icon: const Icon(Icons.logout),
            onPressed: () => _confirmAndLogout(syncState.pendingCount),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        key: const Key('create_lead_fab'),
        onPressed: () async {
          final changed = await widget.onCreateLead();
          if (changed == true && context.mounted) {
            await context.read<LeadListCubit>().refresh(silent: true);
          }
        },
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('New Lead'),
      ),
      body: MultiBlocListener(
        listeners: <BlocListener<dynamic, dynamic>>[
          BlocListener<LeadListCubit, LeadListState>(
            listenWhen: (prev, curr) =>
                prev.actionFailure != curr.actionFailure &&
                curr.actionFailure != null,
            listener: (context, state) {
              final failure = state.actionFailure;
              if (failure == null) return;
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(
                  SnackBar(
                    content: Text(failure.message),
                    action: SnackBarAction(
                      label: 'Retry',
                      onPressed: () => context.read<LeadListCubit>().refresh(),
                    ),
                  ),
                );
              context.read<LeadListCubit>().clearActionFailure();
            },
          ),
        ],
        child: Column(
          children: <Widget>[
            _OfflineAndSyncBanners(syncState: syncState),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                key: const Key('leads_search_field'),
                controller: _searchController,
                onChanged: (value) {
                  setState(() {});
                  context.read<LeadListCubit>().onSearchChanged(value);
                },
                decoration: InputDecoration(
                  hintText: 'Search leads by customer name...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                            context
                                .read<LeadListCubit>()
                                .onSearchChanged('');
                          },
                        )
                      : null,
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Expanded(
              child: BlocBuilder<LeadListCubit, LeadListState>(
                builder: (context, state) {
                  if (state.isInitialLoading && state.leads.isEmpty) {
                    return const Center(child: CircularProgressIndicator());
                  }

                  if (state.initialFailure != null && state.leads.isEmpty) {
                    return _ErrorStateView(
                      message: state.initialFailure!.message,
                      onRetry: () =>
                          context.read<LeadListCubit>().loadInitial(),
                    );
                  }

                  if (state.leads.isEmpty) {
                    return _EmptyStateView(
                      hasQuery: state.searchQuery.trim().isNotEmpty,
                      isOffline:
                          syncState.isOffline || state.isFromOfflineCache,
                      onRefresh: () => context.read<LeadListCubit>().refresh(),
                    );
                  }

                  return RefreshIndicator(
                    onRefresh: () => context.read<LeadListCubit>().refresh(),
                    child: ListView.separated(
                      controller: _scrollController,
                      physics: const AlwaysScrollableScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 92),
                      itemCount:
                          state.leads.length + (state.hasMore ? 1 : 0),
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        if (index >= state.leads.length) {
                          return Padding(
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            child: Center(
                              child: state.isLoadingMore
                                  ? const CircularProgressIndicator()
                                  : TextButton.icon(
                                      onPressed: () => context
                                          .read<LeadListCubit>()
                                          .loadNextPage(),
                                      icon: const Icon(Icons.expand_more),
                                      label: const Text('Load more leads'),
                                    ),
                            ),
                          );
                        }

                        final lead = state.leads[index];
                        return _LeadCard(
                          lead: lead,
                          showAssignee: widget.session.role.isManager,
                          onTap: () async {
                            final changed = await widget.onEditLead(lead);
                            if (changed == true && context.mounted) {
                              await context
                                  .read<LeadListCubit>()
                                  .refresh(silent: true);
                            }
                          },
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OfflineAndSyncBanners extends StatelessWidget {
  const _OfflineAndSyncBanners({required this.syncState});

  final SyncState syncState;

  @override
  Widget build(BuildContext context) {
    final listFromCache =
        context.select((LeadListCubit c) => c.state.isFromOfflineCache);
    final showOfflineBanner = syncState.isOffline || listFromCache;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        if (showOfflineBanner)
          Container(
            key: const Key('offline_banner'),
            width: double.infinity,
            color: Colors.amber.shade100,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: <Widget>[
                Icon(Icons.wifi_off, size: 18, color: Colors.amber.shade900),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'Offline — showing cached leads. Edits will queue and sync automatically when online.',
                    style: TextStyle(
                      color: Colors.amber.shade900,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        if (syncState.noticeMessage != null)
          Container(
            width: double.infinity,
            color: syncState.isConflictNotice
                ? Colors.orange.shade100
                : Colors.teal.shade50,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: <Widget>[
                Icon(
                  syncState.isConflictNotice
                      ? Icons.merge_type
                      : Icons.cloud_done_outlined,
                  size: 18,
                  color: syncState.isConflictNotice
                      ? Colors.deepOrange.shade900
                      : Colors.teal.shade900,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    syncState.noticeMessage!,
                    style: TextStyle(
                      fontSize: 12,
                      color: syncState.isConflictNotice
                          ? Colors.deepOrange.shade900
                          : Colors.teal.shade900,
                    ),
                  ),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  icon: const Icon(Icons.close, size: 16),
                  onPressed: () => context.read<SyncCubit>().dismissNotice(),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _LeadCard extends StatelessWidget {
  const _LeadCard({
    required this.lead,
    required this.showAssignee,
    required this.onTap,
  });

  final Lead lead;
  final bool showAssignee;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: EdgeInsets.zero,
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          lead.name,
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          lead.company,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  LeadStatusBadge(status: lead.status),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 12,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(
                        Icons.phone_outlined,
                        size: 15,
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        lead.phone,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                  if (showAssignee)
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Icon(
                          Icons.badge_outlined,
                          size: 15,
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          lead.assignedTo,
                          style: theme.textTheme.bodySmall,
                        ),
                      ],
                    ),
                  Text(
                    'v${lead.version}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.outline,
                    ),
                  ),
                  if (lead.isPendingSync)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.amber.shade100,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: <Widget>[
                          Icon(
                            Icons.schedule,
                            size: 12,
                            color: Colors.amber.shade900,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Pending sync',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                              color: Colors.amber.shade900,
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorStateView extends StatelessWidget {
  const _ErrorStateView({
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              Icons.cloud_off_outlined,
              size: 48,
              color: theme.colorScheme.error,
            ),
            const SizedBox(height: 12),
            Text(
              'Could not load leads',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              message,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            FilledButton.icon(
              key: const Key('leads_retry_button'),
              onPressed: onRetry,
              icon: const Icon(Icons.refresh),
              label: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateView extends StatelessWidget {
  const _EmptyStateView({
    required this.hasQuery,
    required this.isOffline,
    required this.onRefresh,
  });

  final bool hasQuery;
  final bool isOffline;
  final VoidCallback onRefresh;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            Icon(
              hasQuery ? Icons.search_off : Icons.inbox_outlined,
              size: 48,
              color: theme.colorScheme.outline,
            ),
            const SizedBox(height: 12),
            Text(
              hasQuery ? 'No matching leads found' : 'No leads available',
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: 6),
            Text(
              hasQuery
                  ? 'Try adjusting your search query.'
                  : isOffline
                      ? 'No cached leads yet. Create a lead offline or reconnect to sync.'
                      : 'Tap "New Lead" to create your first retail lead.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onRefresh,
              icon: const Icon(Icons.refresh),
              label: const Text('Refresh'),
            ),
          ],
        ),
      ),
    );
  }
}
