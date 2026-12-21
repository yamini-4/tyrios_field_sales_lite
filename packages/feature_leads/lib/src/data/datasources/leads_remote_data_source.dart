import 'package:dio/dio.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/paginated_leads.dart';
import '../models/lead_mapper.dart';

abstract interface class LeadsRemoteDataSource {
  Future<PaginatedLeads> getLeads({
    required int page,
    required String query,
  });

  Future<Lead> getLeadById(String id);

  Future<Lead> createLead(Map<String, dynamic> payload);

  Future<Lead> patchLead(String id, Map<String, dynamic> payload);
}

@LazySingleton(as: LeadsRemoteDataSource)
class DioLeadsRemoteDataSource implements LeadsRemoteDataSource {
  const DioLeadsRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<PaginatedLeads> getLeads({
    required int page,
    required String query,
  }) async {
    final response = await _dio.get<Map<String, dynamic>>(
      '/leads',
      queryParameters: <String, dynamic>{
        'page': page,
        'q': query,
      },
    );

    final data = response.data!;
    final rawItems = data['items'] as List<dynamic>? ?? const <dynamic>[];
    final items = rawItems
        .map((item) => LeadMapper.fromJson(Map<String, dynamic>.from(item as Map)))
        .toList();

    return PaginatedLeads(
      items: items,
      page: (data['page'] as num?)?.toInt() ?? page,
      pageSize: (data['pageSize'] as num?)?.toInt() ?? 20,
      totalCount: (data['totalCount'] as num?)?.toInt() ?? items.length,
      hasMore: data['hasMore'] as bool? ?? false,
      isFromCache: false,
    );
  }

  @override
  Future<Lead> getLeadById(String id) async {
    final response = await _dio.get<Map<String, dynamic>>('/leads/$id');
    return LeadMapper.fromJson(response.data!);
  }

  @override
  Future<Lead> createLead(Map<String, dynamic> payload) async {
    final response = await _dio.post<Map<String, dynamic>>(
      '/leads',
      data: payload,
    );
    return LeadMapper.fromJson(response.data!);
  }

  @override
  Future<Lead> patchLead(String id, Map<String, dynamic> payload) async {
    final response = await _dio.patch<Map<String, dynamic>>(
      '/leads/$id',
      data: payload,
    );
    return LeadMapper.fromJson(response.data!);
  }
}
