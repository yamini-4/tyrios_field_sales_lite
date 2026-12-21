import 'package:core_common/core_common.dart';

import '../entities/lead.dart';
import '../entities/lead_status.dart';
import '../entities/paginated_leads.dart';

abstract interface class LeadsRepository {
  Future<Result<PaginatedLeads>> getLeads({
    int page = 1,
    String query = '',
  });

  Future<Result<Lead?>> getLeadById(String id);

  Future<Result<Lead>> createLead({
    String? clientId,
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
    String? assignedTo,
  });

  Future<Result<Lead>> updateLead({
    required String id,
    required String name,
    required String company,
    required String phone,
    required LeadStatus status,
    String? assignedTo,
  });
}
