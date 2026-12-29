class BookingModel {
  const BookingModel({
    required this.id,
    required this.startDate,
    required this.endDate,
    required this.totalCost,
    required this.status,
    required this.machineryName,
    required this.farmerName,
    this.machineryId = '',
    this.machineryCategory = '',
    this.machineryLocation = '',
    this.machineryLatitude,
    this.machineryLongitude,
    this.pricePerDay = 0,
    this.farmerId = '',
    this.farmerEmail = '',
    this.farmerPhone = '',
    this.farmerLocation = '',
    this.operatorRequested = false,
    this.transportRequested = false,
    this.notes = '',
    this.conditionStatus = '',
    this.returnNotes = '',
    this.returnedAt,
    this.createdAt,
  });

  final String id;
  final DateTime startDate;
  final DateTime endDate;
  final double totalCost;
  final String status;
  final String machineryName;
  final String farmerName;
  final String machineryId;
  final String machineryCategory;
  final String machineryLocation;
  final double? machineryLatitude;
  final double? machineryLongitude;
  final double pricePerDay;
  final String farmerId;
  final String farmerEmail;
  final String farmerPhone;
  final String farmerLocation;
  final bool operatorRequested;
  final bool transportRequested;
  final String notes;
  final String conditionStatus;
  final String returnNotes;
  final DateTime? returnedAt;
  final DateTime? createdAt;

  int get durationDays {
    final hours = endDate.difference(startDate).inHours;
    final days = (hours / 24).ceil();
    return days < 1 ? 1 : days;
  }

  bool get isOverdue {
    if (status != 'confirmed') return false;
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final localEnd = endDate.toLocal();
    final endDay = DateTime(localEnd.year, localEnd.month, localEnd.day);
    return endDay.isBefore(todayStart);
  }

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    final machinery = json['machineryId'];
    final mCoords =
        machinery is Map && machinery['coordinates'] is Map
            ? machinery['coordinates'] as Map
            : null;
    final farmer = json['farmerId'];
    return BookingModel(
      id: (json['id'] ?? json['_id'] ?? '').toString(),
      startDate: DateTime.parse(json['startDate'].toString()),
      endDate: DateTime.parse(json['endDate'].toString()),
      totalCost: (json['totalCost'] as num?)?.toDouble() ?? 0,
      status: (json['bookingStatus'] ?? 'pending').toString(),
      machineryName: machinery is Map
          ? (machinery['name'] ?? 'Machinery').toString()
          : 'Machinery',
      machineryId: machinery is Map
          ? (machinery['id'] ?? machinery['_id'] ?? '').toString()
          : (machinery ?? '').toString(),
      machineryCategory:
          machinery is Map ? (machinery['category'] ?? '').toString() : '',
      machineryLocation:
          machinery is Map ? (machinery['location'] ?? '').toString() : '',
      machineryLatitude: (mCoords?['latitude'] as num?)?.toDouble(),
      machineryLongitude: (mCoords?['longitude'] as num?)?.toDouble(),
      pricePerDay: machinery is Map
          ? (machinery['pricePerDay'] as num?)?.toDouble() ?? 0
          : 0,
      farmerName: farmer is Map
          ? (farmer['fullName'] ?? 'Farmer').toString()
          : 'Farmer',
      farmerId: farmer is Map
          ? (farmer['id'] ?? farmer['_id'] ?? '').toString()
          : (farmer ?? '').toString(),
      farmerEmail: farmer is Map ? (farmer['email'] ?? '').toString() : '',
      farmerPhone:
          farmer is Map ? (farmer['phoneNumber'] ?? '').toString() : '',
      farmerLocation:
          farmer is Map ? (farmer['location'] ?? '').toString() : '',
      operatorRequested: json['operatorRequested'] == true,
      transportRequested: json['transportRequested'] == true,
      notes: (json['notes'] ?? '').toString(),
      conditionStatus: (json['conditionStatus'] ?? '').toString(),
      returnNotes: (json['returnNotes'] ?? '').toString(),
      returnedAt: json['returnedAt'] != null
          ? DateTime.tryParse(json['returnedAt'].toString())
          : null,
      createdAt: json['createdAt'] != null
          ? DateTime.tryParse(json['createdAt'].toString())
          : null,
    );
  }
}
