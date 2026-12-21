import 'package:core_common/core_common.dart';
import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/lead_status.dart';

part 'lead_form_state.freezed.dart';

@freezed
abstract class LeadFormState with _$LeadFormState {
  const LeadFormState._();

  const factory LeadFormState({
    Lead? initialLead,
    required UserRole userRole,
    required String currentUserEmail,
    @Default('') String name,
    @Default('') String company,
    @Default('') String phone,
    @Default(LeadStatus.newLead) LeadStatus status,
    @Default('') String assignedTo,
    @Default(false) bool isSubmitting,
    @Default(false) bool isSaved,
    String? nameError,
    String? companyError,
    String? phoneError,
    String? statusError,
    String? submitErrorMessage,
    Lead? savedLead,
  }) = _LeadFormState;

  bool get isEditMode => initialLead != null;

  /// Reps cannot reopen a lead that a Manager already marked Won or Lost.
  bool get isStatusLockedForRep =>
      !userRole.canSetWonOrLost &&
      (initialLead?.status.isTerminal ?? false);

  /// Statuses available for selection in the form dropdown.
  List<LeadStatus> get selectableStatuses {
    if (userRole.canSetWonOrLost) {
      return LeadStatus.values;
    }
    if (isStatusLockedForRep) {
      return <LeadStatus>[initialLead!.status];
    }
    return LeadStatus.values.where((s) => !s.isTerminal).toList();
  }
}
