class VehicleModel {
  final int? id;
  final String brand;
  final String model;
  final int year;
  final String plate;
  final String canDeviceId;

  VehicleModel({
    this.id,
    required this.brand,
    required this.model,
    required this.year,
    required this.plate,
    required this.canDeviceId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'brand': brand,
      'model': model,
      'year': year,
      'plate': plate,
      'can_device_id': canDeviceId,
    };
  }

  factory VehicleModel.fromMap(Map<String, dynamic> map) {
    return VehicleModel(
      id: map['id'] as int?,
      brand: map['brand'] as String,
      model: map['model'] as String,
      year: map['year'] as int,
      plate: map['plate'] as String,
      canDeviceId: map['can_device_id'] as String,
    );
  }
}
