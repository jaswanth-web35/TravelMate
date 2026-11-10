/// A saved travel plan.
/// [days] has one list per day; each list holds Place ids (e.g. "goa_baga").
class Trip {
  final String id;
  final String name;
  final String destinationId;
  final DateTime startDate;
  final DateTime endDate;
  final List<List<String>> days;

  Trip({
    required this.id,
    required this.name,
    required this.destinationId,
    required this.startDate,
    required this.endDate,
    required this.days,
  });

  static int countDays(DateTime start, DateTime end) {
    final s = DateTime.utc(start.year, start.month, start.day);
    final e = DateTime.utc(end.year, end.month, end.day);
    return e.difference(s).inDays + 1;
  }

  int get dayCount => countDays(startDate, endDate);

  int get placeCount => days.fold<int>(0, (sum, d) => sum + d.length);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'destinationId': destinationId,
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'days': days,
      };

  factory Trip.fromJson(Map<String, dynamic> json) {
    final rawDays = (json['days'] as List?) ?? [];
    return Trip(
      id: json['id'].toString(),
      name: json['name'].toString(),
      destinationId: json['destinationId'].toString(),
      startDate: DateTime.parse(json['startDate'].toString()),
      endDate: DateTime.parse(json['endDate'].toString()),
      days: rawDays
          .map<List<String>>(
              (d) => (d as List).map((e) => e.toString()).toList())
          .toList(),
    );
  }
}
