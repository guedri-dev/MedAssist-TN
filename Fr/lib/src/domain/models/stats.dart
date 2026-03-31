class Stats {
  final int usersCount;
  final int adminsCount;
  final int medicationsCount;
  final int appointmentsCount;

  const Stats({
    required this.usersCount,
    required this.adminsCount,
    required this.medicationsCount,
    required this.appointmentsCount,
  });

  factory Stats.fromJson(Map<String, dynamic> json) {
    return Stats(
      usersCount: (json['usersCount'] as num?)?.toInt() ?? 0,
      adminsCount: (json['adminsCount'] as num?)?.toInt() ?? 0,
      medicationsCount: (json['medicationsCount'] as num?)?.toInt() ?? 0,
      appointmentsCount: (json['appointmentsCount'] as num?)?.toInt() ?? 0,
    );
  }
}
