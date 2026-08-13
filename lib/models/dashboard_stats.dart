class DashboardStats {
  final int totalTickets;
  final int pendingTickets;
  final int closedTickets;
  final List<StatusBreakdown> statusBreakdown;

  DashboardStats({
    required this.totalTickets,
    required this.pendingTickets,
    required this.closedTickets,
    required this.statusBreakdown,
  });

  factory DashboardStats.fromJson(Map<String, dynamic> json) {
    var distributionList = json['status_distribution'] as List? ?? [];
    List<StatusBreakdown> breakdowns = distributionList
        .map((item) => StatusBreakdown.fromJson(item))
        .toList();

    return DashboardStats(
      totalTickets: json['total_tickets'] ?? 0,
      pendingTickets: json['pending_tickets_count'] ?? 0,
      closedTickets: json['closed_tickets_count'] ?? 0,
      statusBreakdown: breakdowns,
    );
  }
}

class StatusBreakdown {
  final int id;
  final String name;
  final String color;
  final int count;

  StatusBreakdown({
    required this.id,
    required this.name,
    required this.color,
    required this.count,
  });

  factory StatusBreakdown.fromJson(Map<String, dynamic> json) {
    return StatusBreakdown(
      id: json['status_id'] ?? 0,
      name: json['status_name'] ?? '',
      color: json['color'] ?? '#000000',
      count: json['count'] ?? 0,
    );
  }
}
