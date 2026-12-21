import 'package:core_common/core_common.dart';
import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/sync_operation.dart';
import '../models/lead_mapper.dart';

abstract interface class LeadsLocalDataSource {
  Future<void> upsertLeads(List<Lead> leads);
  Future<void> upsertLead(Lead lead);
  Future<Lead?> getLeadById(String id);
  Future<List<Lead>> getAllCachedLeads();

  Future<List<SyncOperation>> getPendingOperations();
  Future<SyncOperation?> getPendingOperationForLead(String leadId);
  Future<void> putPendingOperation(SyncOperation operation);
  Future<void> removePendingOperation(String leadId);
  Future<int> getPendingCount();
}

@LazySingleton(as: LeadsLocalDataSource)
class HiveLeadsLocalDataSource
    implements LeadsLocalDataSource, ClearableCache {
  HiveLeadsLocalDataSource(CacheClearerRegistry cacheClearerRegistry)
      : _leadsBoxName = defaultLeadsBoxName,
        _syncQueueBoxName = defaultSyncQueueBoxName {
    cacheClearerRegistry.register(this);
  }

  @visibleForTesting
  HiveLeadsLocalDataSource.forTesting({
    required CacheClearerRegistry cacheClearerRegistry,
    required String leadsBoxName,
    required String syncQueueBoxName,
  })  : _leadsBoxName = leadsBoxName,
        _syncQueueBoxName = syncQueueBoxName {
    cacheClearerRegistry.register(this);
  }

  static const String defaultLeadsBoxName = 'tyrios_leads_cache_v1';
  static const String defaultSyncQueueBoxName = 'tyrios_sync_queue_v1';

  final String _leadsBoxName;
  final String _syncQueueBoxName;

  Box<Map<dynamic, dynamic>>? _leadsBox;
  Box<Map<dynamic, dynamic>>? _syncQueueBox;

  @override
  String get cacheName => 'HiveLeadsAndSyncQueue';

  Future<Box<Map<dynamic, dynamic>>> _openLeadsBox() async {
    if (_leadsBox != null && _leadsBox!.isOpen) {
      return _leadsBox!;
    }
    _leadsBox = await Hive.openBox<Map<dynamic, dynamic>>(_leadsBoxName);
    return _leadsBox!;
  }

  Future<Box<Map<dynamic, dynamic>>> _openQueueBox() async {
    if (_syncQueueBox != null && _syncQueueBox!.isOpen) {
      return _syncQueueBox!;
    }
    _syncQueueBox =
        await Hive.openBox<Map<dynamic, dynamic>>(_syncQueueBoxName);
    return _syncQueueBox!;
  }

  @override
  Future<void> upsertLeads(List<Lead> leads) async {
    final box = await _openLeadsBox();
    final entries = <String, Map<String, dynamic>>{
      for (final lead in leads) lead.id: LeadMapper.toHiveMap(lead),
    };
    await box.putAll(entries);
  }

  @override
  Future<void> upsertLead(Lead lead) async {
    final box = await _openLeadsBox();
    await box.put(lead.id, LeadMapper.toHiveMap(lead));
  }

  @override
  Future<Lead?> getLeadById(String id) async {
    final box = await _openLeadsBox();
    final raw = box.get(id);
    if (raw == null) return null;
    return LeadMapper.fromHiveMap(raw);
  }

  @override
  Future<List<Lead>> getAllCachedLeads() async {
    final box = await _openLeadsBox();
    return box.values.map(LeadMapper.fromHiveMap).toList();
  }

  @override
  Future<List<SyncOperation>> getPendingOperations() async {
    final box = await _openQueueBox();
    final ops = box.values.map(LeadMapper.syncOpFromHiveMap).toList()
      ..sort((a, b) => a.enqueuedAt.compareTo(b.enqueuedAt));
    return ops;
  }

  @override
  Future<SyncOperation?> getPendingOperationForLead(String leadId) async {
    final box = await _openQueueBox();
    final raw = box.get(leadId);
    if (raw == null) return null;
    return LeadMapper.syncOpFromHiveMap(raw);
  }

  @override
  Future<void> putPendingOperation(SyncOperation operation) async {
    final box = await _openQueueBox();
    await box.put(operation.leadId, LeadMapper.syncOpToHiveMap(operation));
  }

  @override
  Future<void> removePendingOperation(String leadId) async {
    final box = await _openQueueBox();
    await box.delete(leadId);
  }

  @override
  Future<int> getPendingCount() async {
    final box = await _openQueueBox();
    return box.length;
  }

  @override
  Future<void> clearOnLogout() async {
    final leadsBox = await _openLeadsBox();
    final queueBox = await _openQueueBox();
    await leadsBox.clear();
    await queueBox.clear();
  }
}
