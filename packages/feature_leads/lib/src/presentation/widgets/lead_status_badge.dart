import 'package:flutter/material.dart';

import '../../domain/entities/lead_status.dart';

class LeadStatusBadge extends StatelessWidget {
  const LeadStatusBadge({
    required this.status,
    super.key,
  });

  final LeadStatus status;

  @override
  Widget build(BuildContext context) {
    final (bgColor, fgColor) = switch (status) {
      LeadStatus.newLead => (Colors.blue.shade50, Colors.blue.shade800),
      LeadStatus.contacted => (Colors.indigo.shade50, Colors.indigo.shade800),
      LeadStatus.qualified => (Colors.purple.shade50, Colors.purple.shade800),
      LeadStatus.won => (Colors.green.shade50, Colors.green.shade800),
      LeadStatus.lost => (Colors.red.shade50, Colors.red.shade800),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: fgColor.withValues(alpha: 0.25)),
      ),
      child: Text(
        status.label,
        style: TextStyle(
          color: fgColor,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
