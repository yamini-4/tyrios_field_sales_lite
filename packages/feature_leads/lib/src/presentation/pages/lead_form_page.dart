import 'package:core_network/core_network.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/lead_status.dart';
import '../cubit/lead_form_cubit.dart';
import '../cubit/lead_form_state.dart';

class LeadFormPage extends StatefulWidget {
  const LeadFormPage({
    required this.onSaved,
    super.key,
  });

  final VoidCallback onSaved;

  @override
  State<LeadFormPage> createState() => _LeadFormPageState();
}

class _LeadFormPageState extends State<LeadFormPage> {
  late final TextEditingController _nameController;
  late final TextEditingController _companyController;
  late final TextEditingController _phoneController;

  static const List<String> _teamAssignees = <String>[
    MockSeedData.rep1Email,
    MockSeedData.rep2Email,
    MockSeedData.managerEmail,
  ];

  @override
  void initState() {
    super.initState();
    final initial = context.read<LeadFormCubit>().state;
    _nameController = TextEditingController(text: initial.name);
    _companyController = TextEditingController(text: initial.company);
    _phoneController = TextEditingController(text: initial.phone);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _companyController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return BlocConsumer<LeadFormCubit, LeadFormState>(
      listenWhen: (prev, curr) => !prev.isSaved && curr.isSaved,
      listener: (context, state) {
        widget.onSaved();
      },
      builder: (context, state) {
        final cubit = context.read<LeadFormCubit>();
        final assignees = <String>{
          ..._teamAssignees,
          if (state.assignedTo.isNotEmpty) state.assignedTo,
        }.toList();

        return Scaffold(
          appBar: AppBar(
            title: Text(state.isEditMode ? 'Edit Lead' : 'Create Lead'),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: <Widget>[
                      if (state.submitErrorMessage != null) ...<Widget>[
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.errorContainer,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            state.submitErrorMessage!,
                            style: TextStyle(
                              color: theme.colorScheme.onErrorContainer,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],
                      TextField(
                        key: const Key('lead_name_field'),
                        controller: _nameController,
                        textInputAction: TextInputAction.next,
                        enabled: !state.isSubmitting,
                        onChanged: cubit.onNameChanged,
                        decoration: InputDecoration(
                          labelText: 'Customer Name *',
                          hintText: 'e.g. Ramesh Gowda',
                          prefixIcon: const Icon(Icons.person_outline),
                          border: const OutlineInputBorder(),
                          errorText: state.nameError,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('lead_company_field'),
                        controller: _companyController,
                        textInputAction: TextInputAction.next,
                        enabled: !state.isSubmitting,
                        onChanged: cubit.onCompanyChanged,
                        decoration: InputDecoration(
                          labelText: 'Company / Store Name *',
                          hintText: 'e.g. Sri Krishna Provision Store',
                          prefixIcon: const Icon(Icons.storefront_outlined),
                          border: const OutlineInputBorder(),
                          errorText: state.companyError,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        key: const Key('lead_phone_field'),
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        textInputAction: TextInputAction.done,
                        enabled: !state.isSubmitting,
                        onChanged: cubit.onPhoneChanged,
                        decoration: InputDecoration(
                          labelText: 'Phone (Indian Mobile) *',
                          hintText: '+91 9845011201',
                          helperText: '10-digit Indian mobile (starts with 6–9, optional +91)',
                          prefixIcon: const Icon(Icons.phone_outlined),
                          border: const OutlineInputBorder(),
                          errorText: state.phoneError,
                        ),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<LeadStatus>(
                        key: const Key('lead_status_dropdown'),
                        initialValue: state.status,
                        decoration: InputDecoration(
                          labelText: 'Lead Status *',
                          prefixIcon: const Icon(Icons.flag_outlined),
                          border: const OutlineInputBorder(),
                          errorText: state.statusError,
                          helperText: state.isStatusLockedForRep
                              ? 'This lead was closed (${state.status.label}) by a Sales Manager.'
                              : !state.userRole.canSetWonOrLost
                                  ? 'Only a Sales Manager can mark a lead Won or Lost.'
                                  : null,
                        ),
                        items: state.selectableStatuses
                            .map(
                              (s) => DropdownMenuItem<LeadStatus>(
                                value: s,
                                child: Text(s.label),
                              ),
                            )
                            .toList(),
                        onChanged: state.isSubmitting ||
                                state.isStatusLockedForRep
                            ? null
                            : cubit.onStatusChanged,
                      ),
                      if (state.userRole.isManager) ...<Widget>[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<String>(
                          key: const Key('lead_assignee_dropdown'),
                          initialValue: assignees.contains(state.assignedTo)
                              ? state.assignedTo
                              : assignees.first,
                          decoration: const InputDecoration(
                            labelText: 'Assigned Sales Rep',
                            prefixIcon: Icon(Icons.assignment_ind_outlined),
                            border: OutlineInputBorder(),
                          ),
                          items: assignees
                              .map(
                                (email) => DropdownMenuItem<String>(
                                  value: email,
                                  child: Text(email),
                                ),
                              )
                              .toList(),
                          onChanged: state.isSubmitting
                              ? null
                              : cubit.onAssignedToChanged,
                        ),
                      ],
                      const SizedBox(height: 24),
                      FilledButton.icon(
                        key: const Key('lead_save_button'),
                        onPressed: state.isSubmitting ? null : cubit.submit,
                        icon: state.isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.save_outlined),
                        label: Text(
                          state.isEditMode ? 'Save Changes' : 'Create Lead',
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
