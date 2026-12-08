import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter/foundation.dart';

import '../data/models/vehicle_model.dart';
import '../data/repositories/vehicle_repository.dart';

/// Veículo da conta logada. Troca sozinho quando alguém entra ou sai.
class VehicleProvider extends ChangeNotifier {
  VehicleProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(_onAuthStateChanged);
  }

  final _repository = VehicleRepository();
  late final StreamSubscription<User?> _authSubscription;

  String? _uid;
  VehicleModel? _selectedVehicle;
  bool _isLoading = false;
  bool _hasLoadError = false;

  VehicleModel? get selectedVehicle => _selectedVehicle;
  bool get isLoading => _isLoading;
  bool get hasLoadError => _hasLoadError;

  void _onAuthStateChanged(User? user) {
    if (user?.uid == _uid) return;
    _uid = user?.uid;
    // Nunca mostrar o veículo da conta anterior.
    _selectedVehicle = null;
    _hasLoadError = false;
    notifyListeners();
    if (_uid != null) loadVehicles();
  }

  Future<void> loadVehicles() async {
    final uid = _uid;
    if (uid == null) return;

    _isLoading = true;
    notifyListeners();

    VehicleModel? vehicle;
    var failed = false;
    try {
      vehicle = await _repository.getVehicle(uid);
    } catch (error) {
      debugPrint('Erro ao carregar o veículo: $error');
      failed = true;
    }

    // Alguém pode ter saído ou trocado de conta enquanto carregava.
    if (uid != _uid) return;
    if (!failed) _selectedVehicle = vehicle;
    _hasLoadError = failed;
    _isLoading = false;
    notifyListeners();
  }

  /// Cadastra ou substitui o veículo da conta logada.
  Future<void> saveVehicle(VehicleModel vehicle) async {
    final uid = _uid;
    if (uid == null) throw StateError('Ninguém logado');
    await _repository.saveVehicle(uid, vehicle);
    if (uid != _uid) return;
    _selectedVehicle = vehicle;
    _hasLoadError = false;
    notifyListeners();
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    super.dispose();
  }
}
