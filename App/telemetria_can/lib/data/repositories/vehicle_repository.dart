import 'package:firebase_database/firebase_database.dart';

import '../models/vehicle_model.dart';

/// Veículo de cada usuário, no Firebase em /usuarios/{uid}/veiculo. Assim cada
/// conta vê só o próprio veículo, em qualquer celular.
class VehicleRepository {
  final _firebase = FirebaseDatabase.instance;

  DatabaseReference _ref(String uid) => _firebase.ref('usuarios/$uid/veiculo');

  /// Null se o usuário ainda não cadastrou veículo.
  Future<VehicleModel?> getVehicle(String uid) async {
    final snapshot = await _ref(uid).get();
    final value = snapshot.value;
    return value is Map ? VehicleModel.fromJson(value) : null;
  }

  Future<void> saveVehicle(String uid, VehicleModel vehicle) {
    return _ref(uid).set(vehicle.toJson());
  }
}
