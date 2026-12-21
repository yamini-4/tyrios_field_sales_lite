enum UserRole {
  rep,
  manager;

  bool get isManager => this == UserRole.manager;

  bool get canSetWonOrLost => this == UserRole.manager;

  String get displayName => switch (this) {
        UserRole.rep => 'Sales Rep',
        UserRole.manager => 'Sales Manager',
      };

  String get claimValue => switch (this) {
        UserRole.rep => 'rep',
        UserRole.manager => 'manager',
      };

  static UserRole fromClaim(String? raw) {
    return switch (raw?.trim().toLowerCase()) {
      'manager' || 'sales_manager' => UserRole.manager,
      'rep' || 'sales_rep' => UserRole.rep,
      _ => throw FormatException('Unknown or missing JWT role claim: $raw'),
    };
  }
}
