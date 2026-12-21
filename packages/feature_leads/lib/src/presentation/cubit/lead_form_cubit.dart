import 'package:core_common/core_common.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../domain/entities/lead.dart';
import '../../domain/entities/lead_status.dart';
import '../../domain/repositories/leads_repository.dart';
import '../../domain/validators/lead_validators.dart';
import 'lead_form_state.dart';

@injectable
class LeadFormCubit extends Cubit<LeadFormState> {
  LeadFormCubit(
    this._repository,
    SessionProvider sessionProvider, {
    @factoryParam Lead? initialLead,
  }) : super(_buildInitialState(sessionProvider, initialLead));

  final LeadsRepository _repository;

  static LeadFormState _buildInitialState(
    SessionProvider sessionProvider,
    Lead? initialLead,
  ) {
    final session = sessionProvider.currentSession;
    final role = session?.role ?? UserRole.rep;
    final email = session?.email ?? '';

    if (initialLead != null) {
      return LeadFormState(
        initialLead: initialLead,
        userRole: role,
        currentUserEmail: email,
        name: initialLead.name,
        company: initialLead.company,
        phone: initialLead.phone,
        status: initialLead.status,
        assignedTo: initialLead.assignedTo,
      );
    }

    return LeadFormState(
      userRole: role,
      currentUserEmail: email,
      assignedTo: email,
    );
  }

  void onNameChanged(String value) {
    emit(
      state.copyWith(
        name: value,
        nameError: null,
        submitErrorMessage: null,
      ),
    );
  }

  void onCompanyChanged(String value) {
    emit(
      state.copyWith(
        company: value,
        companyError: null,
        submitErrorMessage: null,
      ),
    );
  }

  void onPhoneChanged(String value) {
    emit(
      state.copyWith(
        phone: value,
        phoneError: null,
        submitErrorMessage: null,
      ),
    );
  }

  void onStatusChanged(LeadStatus? value) {
    if (value == null) return;
    emit(
      state.copyWith(
        status: value,
        statusError: null,
        submitErrorMessage: null,
      ),
    );
  }

  void onAssignedToChanged(String? value) {
    if (value == null) return;
    emit(
      state.copyWith(
        assignedTo: value,
        submitErrorMessage: null,
      ),
    );
  }

  Future<void> submit() async {
    if (state.isSubmitting) return;

    final nameError = LeadValidators.validateName(state.name);
    final companyError = LeadValidators.validateCompany(state.company);
    final phoneError = LeadValidators.validatePhone(state.phone);
    final statusError = LeadValidators.validateRoleStatusTransition(
      role: state.userRole,
      targetStatus: state.status,
      existingStatus: state.initialLead?.status,
    );

    if (nameError != null ||
        companyError != null ||
        phoneError != null ||
        statusError != null) {
      emit(
        state.copyWith(
          nameError: nameError,
          companyError: companyError,
          phoneError: phoneError,
          statusError: statusError,
          submitErrorMessage: null,
        ),
      );
      return;
    }

    emit(
      state.copyWith(
        isSubmitting: true,
        nameError: null,
        companyError: null,
        phoneError: null,
        statusError: null,
        submitErrorMessage: null,
      ),
    );

    final Result<Lead> result;
    if (state.isEditMode) {
      result = await _repository.updateLead(
        id: state.initialLead!.id,
        name: state.name,
        company: state.company,
        phone: state.phone,
        status: state.status,
        assignedTo: state.assignedTo,
      );
    } else {
      result = await _repository.createLead(
        name: state.name,
        company: state.company,
        phone: state.phone,
        status: state.status,
        assignedTo: state.assignedTo,
      );
    }

    if (isClosed) return;

    result.fold(
      onFailure: (failure) {
        emit(
          state.copyWith(
            isSubmitting: false,
            submitErrorMessage: failure.message,
          ),
        );
      },
      onSuccess: (lead) {
        emit(
          state.copyWith(
            isSubmitting: false,
            isSaved: true,
            savedLead: lead,
          ),
        );
      },
    );
  }
}
