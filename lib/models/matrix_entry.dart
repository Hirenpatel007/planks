class MatrixEntry {
  final String id;
  final String name;
  final double thickness;
  final double totalCFT;
  final String details; // JSON string or formatted string of the matrix data
  final DateTime date;

  MatrixEntry({
    required this.id,
    required this.name,
    required this.thickness,
    required this.totalCFT,
    required this.details,
    required this.date,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'thickness': thickness,
    'totalCFT': totalCFT,
    'details': details,
    'date': date.toIso8601String(),
  };

  factory MatrixEntry.fromJson(Map<String, dynamic> json) => MatrixEntry(
    id: json['id'],
    name: json['name'],
    thickness: json['thickness'],
    totalCFT: json['totalCFT'],
    details: json['details'],
    date: DateTime.parse(json['date']),
  );
}
