import 'package:flutter/foundation.dart';

import '../data/models/vehicle_model.dart';
import '../data/repositories/vehicle_repository.dart';

class VehicleProvider extends ChangeNotifier {
  final _repository = VehicleRepository();

  List<VehicleModel> _vehicles = [];
  VehicleModel? _selectedVehicle;
  bool _isLoading = false;

  List<VehicleModel> get vehicles => _vehicles;
  VehicleModel? get selectedVehicle => _selectedVehicle;
  bool get isLoading => _isLoading;

  Future<void> loadVehicles() async {
    _isLoading = true;
    notifyListeners();

    _vehicles = await _repository.getAllVehicles();
    // Pega a versão recém-lida do veículo escolhido: depois de editar, o
    // objeto antigo ainda teria o ID de dispositivo anterior.
    final selectedId = _selectedVehicle?.id;
    _selectedVehicle = _vehicles.where((v) => v.id == selectedId).firstOrNull ??
        (_vehicles.isNotEmpty ? _vehicles.first : null);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> addVehicle(VehicleModel vehicle) async {
    final id = await _repository.insertVehicle(vehicle);
    await loadVehicles();
    _selectedVehicle = _vehicles.firstWhere((v) => v.id == id);
    notifyListeners();
  }

  Future<void> updateVehicle(VehicleModel vehicle) async {
    await _repository.updateVehicle(vehicle);
    await loadVehicles();
  }
}
