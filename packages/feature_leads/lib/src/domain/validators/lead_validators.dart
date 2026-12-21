import 'package:core_common/core_common.dart';

import '../entities/lead_status.dart';

class LeadValidators {
  const LeadValidators._();

  /// Matches valid Indian mobile numbers: optional `+91` (with optional space/hyphen)
  /// followed by 10 digits starting with 6, 7, 8, or 9.
  static final RegExp indianMobileRegex = RegExp(
    r'^(?:\+91[\s-]?)?[6-9]\d{9}$',
  );

  static String? validateName(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Contact name is required.';
    }
    if (trimmed.length < 2) {
      return 'Name must be at least 2 characters.';
    }
    return null;
  }

  static String? validateCompany(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Company / store name is required.';
    }
    if (trimmed.length < 2) {
      return 'Company name must be at least 2 characters.';
    }
    return null;
  }

  static String? validatePhone(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return 'Phone number is required.';
    }
    if (!indianMobileRegex.hasMatch(trimmed)) {
      return 'Enter a valid Indian mobile number (e.g. +91 9845011201).';
    }
    return null;
  }

  /// Validates role-based status permissions:
  /// - Only managers can transition a lead TO `won` or `lost`.
  /// - Only managers can reopen a lead OUT OF `won` or `lost`.
  static String? validateRoleStatusTransition({
    required UserRole role,
    required LeadStatus targetStatus,
    LeadStatus? existingStatus,
  }) {
    if (role.canSetWonOrLost) {
      return null;
    }

    if (targetStatus.isTerminal && targetStatus != existingStatus) {
      return 'Only a Sales Manager can mark a lead Won or Lost.';
    }

    if (existingStatus != null &&
        existingStatus.isTerminal &&
        targetStatus != existingStatus) {
      return 'Only a Sales Manager can reopen a Won or Lost lead.';
    }

    return null;
  }
}
