/// Veículo de um usuário, guardado no Firebase em /usuarios/{uid}/veiculo.
class VehicleModel {
  final String brand;
  final String model;
  final int year;
  final String plate;

  /// ID do ESP32 que lê o CAN desse veículo; os dados ficam em
  /// /telemetria/{canDeviceId}.
  final String canDeviceId;

  VehicleModel({
    required this.brand,
    required this.model,
    required this.year,
    required this.plate,
    required this.canDeviceId,
  });

  Map<String, dynamic> toJson() {
    return {
      'marca': brand,
      'modelo': model,
      'ano': year,
      'placa': plate,
      'esp_id': canDeviceId,
    };
  }

  factory VehicleModel.fromJson(Map<dynamic, dynamic> json) {
    return VehicleModel(
      brand: json['marca'] as String? ?? '',
      model: json['modelo'] as String? ?? '',
      year: (json['ano'] as num?)?.toInt() ?? 0,
      plate: json['placa'] as String? ?? '',
      canDeviceId: json['esp_id'] as String? ?? '',
    );
  }
}
