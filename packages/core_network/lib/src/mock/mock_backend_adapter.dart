import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:core_common/core_common.dart';
import 'package:dio/dio.dart';

import 'mock_jwt_factory.dart';
import 'mock_seed_data.dart';

class _MockAccount {
  const _MockAccount({
    required this.userId,
    required this.email,
    required this.password,
    required this.role,
  });

  final String userId;
  final String email;
  final String password;
  final UserRole role;
}

/// In-process Dio [HttpClientAdapter] simulating the TYRIOS Field Sales backend.
///
/// Features:
/// - Seeded with 35 Karnataka retail leads across `rep1@tyrios.test` and `rep2@tyrios.test`
/// - Real 3-segment JWT access tokens expiring after [tokenTtl] (60 seconds default)
/// - Configurable random HTTP 500 rate ([failureRate], 10% default)
/// - Respects [NetworkStatusController.isOffline] for realistic offline transitions
/// - Idempotent `POST /leads` by client-generated UUID
/// - Optimistic concurrency check on `PATCH /leads/{id}` returning `409 Conflict` when stale
/// - Server-side RBAC enforcement for `rep` vs `manager`
class MockBackendAdapter implements HttpClientAdapter {
  MockBackendAdapter({
    required NetworkStatusController networkStatus,
    JwtDecoder jwtDecoder = const JwtDecoder(),
    Random? random,
    this.failureRate = 0.10,
    this.tokenTtl = const Duration(seconds: 60),
    this.simulatedLatency = const Duration(milliseconds: 140),
    DateTime Function()? clock,
  })  : _networkStatus = networkStatus,
        _jwtDecoder = jwtDecoder,
        _random = random ?? Random(),
        _clock = clock ?? (() => DateTime.now().toUtc()) {
    _seed();
  }

  final NetworkStatusController _networkStatus;
  final JwtDecoder _jwtDecoder;
  final Random _random;
  final DateTime Function() _clock;

  double failureRate;
  Duration tokenTtl;
  Duration simulatedLatency;

  static const int _pageSize = 20;
  static const Set<String> _validStatuses = <String>{
    'new',
    'contacted',
    'qualified',
    'won',
    'lost',
  };

  final Map<String, _MockAccount> _accountsByEmail = <String, _MockAccount>{
    MockSeedData.rep1Email: const _MockAccount(
      userId: 'usr_rep_1',
      email: MockSeedData.rep1Email,
      password: r'Pass@123',
      role: UserRole.rep,
    ),
    MockSeedData.rep2Email: const _MockAccount(
      userId: 'usr_rep_2',
      email: MockSeedData.rep2Email,
      password: r'Pass@123',
      role: UserRole.rep,
    ),
    MockSeedData.managerEmail: const _MockAccount(
      userId: 'usr_mgr_1',
      email: MockSeedData.managerEmail,
      password: r'Pass@123',
      role: UserRole.manager,
    ),
  };

  /// Maps active `refreshToken` -> `email`.
  final Map<String, String> _refreshTokens = <String, String>{};
  final Set<String> _revokedRefreshTokens = <String>{};
  bool _rejectUnissuedRefreshTokens = false;

  /// Maps `lead.id` -> lead JSON map.
  final Map<String, Map<String, dynamic>> _leadsById =
      <String, Map<String, dynamic>>{};

  int refreshCallCount = 0;

  void _seed() {
    _leadsById.clear();
    final initial = MockSeedData.buildInitialLeads(baseTime: _clock());
    for (final lead in initial) {
      _leadsById[lead['id'] as String] = Map<String, dynamic>.from(lead);
    }
  }

  /// Test/demo helper to mutate a lead directly on the server (e.g. simulating
  /// another user updating the record while this device is offline, causing a 409).
  Map<String, dynamic> mutateLeadOnServer({
    required String id,
    String? status,
    String? name,
    String? company,
    String? phone,
  }) {
    final existing = _leadsById[id];
    if (existing == null) {
      throw StateError('Lead $id does not exist on mock server.');
    }
    final updated = Map<String, dynamic>.from(existing)
      ..['status'] = status ?? existing['status']
      ..['name'] = name ?? existing['name']
      ..['company'] = company ?? existing['company']
      ..['phone'] = phone ?? existing['phone']
      ..['version'] = (existing['version'] as int) + 1
      ..['updatedAt'] = _clock().toIso8601String();
    _leadsById[id] = updated;
    return Map<String, dynamic>.from(updated);
  }

  /// Test helper to invalidate all refresh tokens so the next `/auth/refresh` returns 401.
  void revokeAllRefreshTokens() {
    _revokedRefreshTokens.addAll(_refreshTokens.keys);
    _refreshTokens.clear();
    _rejectUnissuedRefreshTokens = true;
  }

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    if (_networkStatus.isOffline) {
      AppLogger.warn(
        'MOCK-API',
        'OFFLINE -> Rejecting ${options.method} ${options.uri.path}',
      );
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'Device is offline.',
      );
    }

    if (simulatedLatency > Duration.zero) {
      await Future<void>.delayed(simulatedLatency);
      if (_networkStatus.isOffline) {
        throw DioException.connectionError(
          requestOptions: options,
          reason: 'Connection lost during request.',
        );
      }
    }

    final body = await _readJsonBody(options, requestStream);
    final path = options.uri.path;
    final method = options.method.toUpperCase();

    if (path == '/auth/refresh' && method == 'POST') {
      refreshCallCount++;
    }

    // ~10% transient 500 error simulation across endpoints
    if (failureRate > 0 && _random.nextDouble() < failureRate) {
      AppLogger.warn(
        'MOCK-API',
        '500 CHAOS -> Simulated HTTP 500 on $method $path',
      );
      return _jsonResponse(
        500,
        <String, dynamic>{
          'error': 'Simulated transient server error (HTTP 500). Please retry.',
        },
      );
    }

    if (method == 'POST' && path == '/auth/token') {
      return _handleLogin(body);
    }

    if (method == 'POST' && path == '/auth/refresh') {
      return _handleRefresh(body);
    }

    // Protected endpoints require a valid, non-expired Bearer JWT
    final authResult = _authenticateRequest(options);
    if (authResult.$2 != null) {
      return authResult.$2!;
    }
    final claims = authResult.$1!;

    if (method == 'GET' && path == '/leads') {
      return _handleGetLeads(options.uri.queryParameters, claims);
    }

    if (method == 'POST' && path == '/leads') {
      return _handleCreateLead(body, claims);
    }

    if (method == 'PATCH' && path.startsWith('/leads/')) {
      final leadId = path.substring('/leads/'.length);
      return _handlePatchLead(leadId, body, claims);
    }

    if (method == 'GET' && path.startsWith('/leads/')) {
      final leadId = path.substring('/leads/'.length);
      return _handleGetLeadById(leadId, claims);
    }

    return _jsonResponse(
      404,
      <String, dynamic>{'error': 'Endpoint not found: $method $path'},
    );
  }

  ResponseBody _handleLogin(Map<String, dynamic> body) {
    final email = (body['email'] as String?)?.trim().toLowerCase() ?? '';
    final password = body['password'] as String? ?? '';

    final account = _accountsByEmail[email];
    if (account == null || account.password != password) {
      AppLogger.warn('MOCK-API', 'POST /auth/token -> 401 Invalid credentials for $email');
      return _jsonResponse(
        401,
        <String, dynamic>{'error': 'Invalid email or password.'},
      );
    }

    final tokens = _issueTokens(account);
    AppLogger.info(
      'MOCK-API',
      'POST /auth/token -> 200 Issued JWT for ${account.email} (role=${account.role.claimValue}, ttl=${tokenTtl.inSeconds}s)',
    );
    return _jsonResponse(200, <String, dynamic>{
      'accessToken': tokens.accessToken,
      'refreshToken': tokens.refreshToken,
    });
  }

  ResponseBody _handleRefresh(Map<String, dynamic> body) {
    final refreshToken = body['refreshToken'] as String?;
    if (refreshToken == null || _revokedRefreshTokens.contains(refreshToken)) {
      AppLogger.warn('MOCK-API', 'POST /auth/refresh -> 401 Invalid or expired refresh token');
      return _jsonResponse(
        401,
        <String, dynamic>{'error': 'Refresh token is invalid or expired.'},
      );
    }

    String? email = _refreshTokens.remove(refreshToken);

    // Because this mock backend runs in-process, allow valid `rt_<userId>_...`
    // tokens persisted in flutter_secure_storage to survive cold app restarts.
    if (email == null && !_rejectUnissuedRefreshTokens) {
      for (final account in _accountsByEmail.values) {
        if (refreshToken.startsWith('rt_${account.userId}_')) {
          email = account.email;
          break;
        }
      }
    }

    if (email == null) {
      AppLogger.warn('MOCK-API', 'POST /auth/refresh -> 401 Invalid or expired refresh token');
      return _jsonResponse(
        401,
        <String, dynamic>{'error': 'Refresh token is invalid or expired.'},
      );
    }

    _revokedRefreshTokens.add(refreshToken);
    final account = _accountsByEmail[email]!;
    final newTokens = _issueTokens(account);

    AppLogger.info(
      'MOCK-API',
      'POST /auth/refresh -> 200 Rotated tokens for ${account.email} (ttl=${tokenTtl.inSeconds}s)',
    );
    return _jsonResponse(200, <String, dynamic>{
      'accessToken': newTokens.accessToken,
      'refreshToken': newTokens.refreshToken,
    });
  }

  TokenPair _issueTokens(_MockAccount account) {
    final now = _clock();
    final accessToken = MockJwtFactory.createAccessToken(
      userId: account.userId,
      email: account.email,
      role: account.role,
      issuedAt: now,
      ttl: tokenTtl,
    );
    final refreshToken = MockJwtFactory.createRefreshToken(
      userId: account.userId,
    );
    _refreshTokens[refreshToken] = account.email;
    return TokenPair(accessToken: accessToken, refreshToken: refreshToken);
  }

  (JwtClaims?, ResponseBody?) _authenticateRequest(RequestOptions options) {
    final authHeader = options.headers['Authorization']?.toString() ??
        options.headers['authorization']?.toString();
    if (authHeader == null || !authHeader.startsWith('Bearer ')) {
      return (
        null,
        _jsonResponse(
          401,
          <String, dynamic>{'error': 'Missing Authorization Bearer token.'},
        ),
      );
    }

    final token = authHeader.substring('Bearer '.length).trim();
    try {
      final claims = _jwtDecoder.decode(token);
      if (claims.isExpired(now: _clock())) {
        AppLogger.warn(
          'MOCK-API',
          '401 Expired JWT on ${options.method} ${options.uri.path} (expired at ${claims.expiresAt.toIso8601String()})',
        );
        return (
          null,
          _jsonResponse(
            401,
            <String, dynamic>{'error': 'Access token has expired.'},
          ),
        );
      }
      return (claims, null);
    } catch (_) {
      return (
        null,
        _jsonResponse(
          401,
          <String, dynamic>{'error': 'Malformed access token.'},
        ),
      );
    }
  }

  ResponseBody _handleGetLeads(
    Map<String, String> queryParams,
    JwtClaims claims,
  ) {
    final page = int.tryParse(queryParams['page'] ?? '1') ?? 1;
    final safePage = page < 1 ? 1 : page;
    final query = (queryParams['q'] ?? '').trim().toLowerCase();

    final matching = _leadsById.values.where((lead) {
      if (!claims.role.isManager && lead['assignedTo'] != claims.email) {
        return false;
      }
      if (query.isNotEmpty) {
        final name = (lead['name'] as String? ?? '').toLowerCase();
        return name.contains(query);
      }
      return true;
    }).toList();

    matching.sort((a, b) {
      final aUpdated = a['updatedAt'] as String? ?? '';
      final bUpdated = b['updatedAt'] as String? ?? '';
      return bUpdated.compareTo(aUpdated);
    });

    final totalCount = matching.length;
    final start = (safePage - 1) * _pageSize;
    final items = start >= totalCount
        ? <Map<String, dynamic>>[]
        : matching
            .skip(start)
            .take(_pageSize)
            .map(Map<String, dynamic>.from)
            .toList();
    final hasMore = start + items.length < totalCount;

    AppLogger.info(
      'MOCK-API',
      'GET /leads?page=$safePage&q=$query (${claims.role.claimValue}:${claims.email}) -> 200 (${items.length}/$totalCount leads)',
    );

    return _jsonResponse(200, <String, dynamic>{
      'items': items,
      'page': safePage,
      'pageSize': _pageSize,
      'totalCount': totalCount,
      'hasMore': hasMore,
    });
  }

  ResponseBody _handleGetLeadById(String leadId, JwtClaims claims) {
    final existing = _leadsById[leadId];
    if (existing == null) {
      return _jsonResponse(404, <String, dynamic>{'error': 'Lead not found.'});
    }
    if (!claims.role.isManager && existing['assignedTo'] != claims.email) {
      return _jsonResponse(
        403,
        <String, dynamic>{'error': 'Access denied to another rep\'s lead.'},
      );
    }
    return _jsonResponse(200, Map<String, dynamic>.from(existing));
  }

  ResponseBody _handleCreateLead(
    Map<String, dynamic> body,
    JwtClaims claims,
  ) {
    final id = (body['id'] as String?)?.trim() ?? '';
    if (id.isEmpty) {
      return _jsonResponse(
        400,
        <String, dynamic>{'error': 'Client-generated UUID `id` is required.'},
      );
    }

    // Idempotency guarantee: repeating POST /leads with same UUID returns existing lead
    final existing = _leadsById[id];
    if (existing != null) {
      AppLogger.info(
        'MOCK-API',
        'POST /leads -> 200 Idempotent hit for existing lead id=$id',
      );
      return _jsonResponse(200, Map<String, dynamic>.from(existing));
    }

    final status = (body['status'] as String?)?.trim().toLowerCase() ?? 'new';
    if (!_validStatuses.contains(status)) {
      return _jsonResponse(
        400,
        <String, dynamic>{'error': 'Invalid lead status: $status'},
      );
    }

    if (!claims.role.canSetWonOrLost &&
        (status == 'won' || status == 'lost')) {
      AppLogger.warn(
        'MOCK-API',
        'POST /leads -> 403 Rep ${claims.email} attempted to set status=$status',
      );
      return _jsonResponse(
        403,
        <String, dynamic>{
          'error': 'Only a Sales Manager can mark a lead Won or Lost.',
        },
      );
    }

    final assignedTo = claims.role.isManager
        ? ((body['assignedTo'] as String?)?.trim().isNotEmpty == true
            ? (body['assignedTo'] as String).trim()
            : claims.email)
        : claims.email;

    final created = <String, dynamic>{
      'id': id,
      'name': (body['name'] as String? ?? '').trim(),
      'company': (body['company'] as String? ?? '').trim(),
      'phone': (body['phone'] as String? ?? '').trim(),
      'status': status,
      'assignedTo': assignedTo,
      'version': 1,
      'updatedAt': _clock().toIso8601String(),
    };

    _leadsById[id] = created;
    AppLogger.info(
      'MOCK-API',
      'POST /leads -> 201 Created lead id=$id (${created["name"]}) v1',
    );
    return _jsonResponse(201, Map<String, dynamic>.from(created));
  }

  ResponseBody _handlePatchLead(
    String leadId,
    Map<String, dynamic> body,
    JwtClaims claims,
  ) {
    final existing = _leadsById[leadId];
    if (existing == null) {
      return _jsonResponse(
        404,
        <String, dynamic>{'error': 'Lead $leadId not found.'},
      );
    }

    if (!claims.role.isManager && existing['assignedTo'] != claims.email) {
      return _jsonResponse(
        403,
        <String, dynamic>{'error': 'Sales Reps can only edit their own leads.'},
      );
    }

    final incomingVersion = body['version'];
    final currentVersion = existing['version'] as int;
    if (incomingVersion is! int || incomingVersion != currentVersion) {
      AppLogger.warn(
        'MOCK-API',
        'PATCH /leads/$leadId -> 409 Conflict (client v$incomingVersion != server v$currentVersion)',
      );
      return _jsonResponse(409, <String, dynamic>{
        'error':
            'Version conflict: client sent v$incomingVersion, server is at v$currentVersion.',
        'serverLead': Map<String, dynamic>.from(existing),
      });
    }

    final existingStatus = existing['status'] as String;
    final targetStatus =
        (body['status'] as String?)?.trim().toLowerCase() ?? existingStatus;

    if (!_validStatuses.contains(targetStatus)) {
      return _jsonResponse(
        400,
        <String, dynamic>{'error': 'Invalid lead status: $targetStatus'},
      );
    }

    final isTargetTerminal = targetStatus == 'won' || targetStatus == 'lost';
    final isExistingTerminal =
        existingStatus == 'won' || existingStatus == 'lost';

    if (!claims.role.canSetWonOrLost) {
      if (isTargetTerminal && targetStatus != existingStatus) {
        return _jsonResponse(403, <String, dynamic>{
          'error': 'Only a Sales Manager can mark a lead Won or Lost.',
        });
      }
      if (isExistingTerminal && targetStatus != existingStatus) {
        return _jsonResponse(403, <String, dynamic>{
          'error':
              'Only a Sales Manager can reopen a lead marked Won or Lost.',
        });
      }
    }

    final updated = Map<String, dynamic>.from(existing)
      ..['name'] = (body['name'] as String?)?.trim() ?? existing['name']
      ..['company'] =
          (body['company'] as String?)?.trim() ?? existing['company']
      ..['phone'] = (body['phone'] as String?)?.trim() ?? existing['phone']
      ..['status'] = targetStatus
      ..['assignedTo'] = claims.role.isManager
          ? ((body['assignedTo'] as String?)?.trim() ?? existing['assignedTo'])
          : existing['assignedTo']
      ..['version'] = currentVersion + 1
      ..['updatedAt'] = _clock().toIso8601String();

    _leadsById[leadId] = updated;
    AppLogger.info(
      'MOCK-API',
      'PATCH /leads/$leadId -> 200 Updated (${updated["name"]}) v$currentVersion -> v${updated["version"]}',
    );
    return _jsonResponse(200, Map<String, dynamic>.from(updated));
  }

  Future<Map<String, dynamic>> _readJsonBody(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
  ) async {
    if (options.data is Map<String, dynamic>) {
      return Map<String, dynamic>.from(options.data as Map<String, dynamic>);
    }
    if (requestStream == null) {
      return const <String, dynamic>{};
    }
    final bytes = <int>[];
    await for (final chunk in requestStream) {
      bytes.addAll(chunk);
    }
    if (bytes.isEmpty) {
      return const <String, dynamic>{};
    }
    final decoded = jsonDecode(utf8.decode(bytes));
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }
    return const <String, dynamic>{};
  }

  ResponseBody _jsonResponse(int statusCode, Map<String, dynamic> data) {
    return ResponseBody.fromString(
      jsonEncode(data),
      statusCode,
      headers: <String, List<String>>{
        Headers.contentTypeHeader: <String>[Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}
