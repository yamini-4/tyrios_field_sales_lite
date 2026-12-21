import '../../domain/entities/lead.dart';
import '../../domain/entities/lead_status.dart';
import '../../domain/entities/sync_operation.dart';

class LeadMapper {
  const LeadMapper._();

  static Lead fromJson(
    Map<String, dynamic> json, {
    bool isPendingSync = false,
  }) {
    return Lead(
      id: json['id'] as String,
      name: json['name'] as String,
      company: json['company'] as String,
      phone: json['phone'] as String,
      status: LeadStatus.fromApi(json['status'] as String),
      assignedTo: json['assignedTo'] as String,
      version: (json['version'] as num).toInt(),
      updatedAt: DateTime.parse(json['updatedAt'] as String).toUtc(),
      isPendingSync:
          isPendingSync || (json['isPendingSync'] as bool? ?? false),
    );
  }

  static Map<String, dynamic> toHiveMap(Lead lead) {
    return <String, dynamic>{
      'id': lead.id,
      'name': lead.name,
      'company': lead.company,
      'phone': lead.phone,
      'status': lead.status.apiValue,
      'assignedTo': lead.assignedTo,
      'version': lead.version,
      'updatedAt': lead.updatedAt.toUtc().toIso8601String(),
      'isPendingSync': lead.isPendingSync,
    };
  }

  static Lead fromHiveMap(Map<dynamic, dynamic> raw) {
    final map = Map<String, dynamic>.from(raw);
    return fromJson(map);
  }

  static Map<String, dynamic> syncOpToHiveMap(SyncOperation op) {
    return <String, dynamic>{
      'leadId': op.leadId,
      'type': op.type.name,
      'name': op.name,
      'company': op.company,
      'phone': op.phone,
      'status': op.status.apiValue,
      'assignedTo': op.assignedTo,
      'baseVersion': op.baseVersion,
      'enqueuedAt': op.enqueuedAt.toUtc().toIso8601String(),
      'retryCount': op.retryCount,
    };
  }

  static SyncOperation syncOpFromHiveMap(Map<dynamic, dynamic> raw) {
    final map = Map<String, dynamic>.from(raw);
    return SyncOperation(
      leadId: map['leadId'] as String,
      type: (map['type'] as String) == SyncOperationType.create.name
          ? SyncOperationType.create
          : SyncOperationType.update,
      name: map['name'] as String,
      company: map['company'] as String,
      phone: map['phone'] as String,
      status: LeadStatus.fromApi(map['status'] as String),
      assignedTo: map['assignedTo'] as String,
      baseVersion: (map['baseVersion'] as num).toInt(),
      enqueuedAt: DateTime.parse(map['enqueuedAt'] as String).toUtc(),
      retryCount: (map['retryCount'] as num?)?.toInt() ?? 0,
    );
  }
}
