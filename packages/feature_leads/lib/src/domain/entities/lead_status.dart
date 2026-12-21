enum LeadStatus {
  newLead('new', 'New'),
  contacted('contacted', 'Contacted'),
  qualified('qualified', 'Qualified'),
  won('won', 'Won'),
  lost('lost', 'Lost');

  const LeadStatus(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get isTerminal => this == LeadStatus.won || this == LeadStatus.lost;

  static LeadStatus fromApi(String raw) {
    final normalized = raw.trim().toLowerCase();
    for (final status in LeadStatus.values) {
      if (status.apiValue == normalized) {
        return status;
      }
    }
    return LeadStatus.newLead;
  }
}
