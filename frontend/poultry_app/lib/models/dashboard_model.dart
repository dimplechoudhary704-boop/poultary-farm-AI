class DashboardData {
  const DashboardData({
    required this.totalBirds,
    required this.eggsToday,
    required this.feedStock,
    required this.revenue,
  });

  final int totalBirds;
  final int eggsToday;
  final String feedStock;
  final String revenue;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      totalBirds: json['totalBirds'] as int,
      eggsToday: json['eggsToday'] as int,
      feedStock: json['feedStock'] as String,
      revenue: json['revenue'] as String,
    );
  }
}
