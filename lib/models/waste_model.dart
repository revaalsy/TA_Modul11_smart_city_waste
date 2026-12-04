
class WasteModel {
  final String? id;
  final String? userId;
  final String wasteType;
  final double weight;
  final String location;
  final DateTime wasteDate;
  final String depositStatus;
  final DateTime? createdAt;

  WasteModel({
    this.id,
    this.userId,
    required this.wasteType,
    required this.weight,
    required this.location,
    required this.wasteDate,
    required this.depositStatus,
    this.createdAt,
  });

  factory WasteModel.fromMap(Map<String, dynamic> map) {
    return WasteModel(
      id: map['id']?.toString(),
      userId: map['user_id']?.toString(),
      wasteType: map['waste_type'] ?? '',
      weight: (map['weight'] as num).toDouble(),
      location: map['location'] ?? '',
      wasteDate: DateTime.parse(map['waste_date']),
      depositStatus: map['deposit_status'] ?? 'Belum Disetor',
      createdAt: map['created_at'] == null
          ? null
          : DateTime.parse(map['created_at']),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'waste_type': wasteType,
      'weight': weight,
      'location': location,
      'waste_date': wasteDate.toIso8601String().split('T').first,
      'deposit_status': depositStatus,
    };
  }
}