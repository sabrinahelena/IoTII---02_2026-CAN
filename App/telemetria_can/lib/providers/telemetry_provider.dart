import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter/foundation.dart';

import '../data/models/daily_summary_model.dart';
import '../data/models/vehicle_snapshot_model.dart';
import '../data/repositories/telemetry_repository.dart';
import 'vehicle_provider.dart';

/// Dados vindos do dispositivo CAN (ESP32) pelo Firebase.
///
/// Lê o ESP32 vinculado ao veículo cadastrado (campo "ID do dispositivo").
/// As regras do banco exigem login, então a leitura começa quando alguém entra
/// no app com um veículo cadastrado e termina quando sai.
class TelemetryProvider extends ChangeNotifier {
  TelemetryProvider(this._vehicles) {
    _deviceId = _selectedDeviceId();
    _vehicles.addListener(_onVehicleChanged);
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(_onAuthStateChanged);
  }

  /// Sem amostra nova há mais que isso → dispositivo considerado offline.
  /// O firmware grava a média a cada 30 s (e na hora de cada mudança de
  /// estado do motor), então espera passar mais de dois envios.
  static const offlineAfter = Duration(seconds: 75);
  static const _onlineCheckInterval = Duration(seconds: 5);
  static const _retryDelay = Duration(seconds: 5);

  final VehicleProvider _vehicles;
  final _repository = TelemetryRepository();

  late final StreamSubscription<User?> _authSubscription;
  StreamSubscription<VehicleSnapshotModel?>? _currentSubscription;
  Timer? _onlineTimer;
  Timer? _retryTimer;

  bool _loggedIn = false;
  String? _deviceId;
  VehicleSnapshotModel? _current;
  bool _hasLoadError = false;
  bool _isDeviceOnline = false;
  bool _receivedInitialValue = false;
  DateTime? _lastUpdateReceivedAt;

  /// ID do ESP32 do veículo cadastrado; null se não há veículo ou o ID é
  /// inválido.
  String? get deviceId => _deviceId;
  VehicleSnapshotModel? get current => _current;
  bool get hasLoadError => _hasLoadError;

  /// Ainda não chegou nem o valor que já estava no banco.
  bool get isLoading => _currentSubscription != null && !_receivedInitialValue && !_hasLoadError;

  /// O último valor gravado continua no banco mesmo com o ESP32 desligado,
  /// então só conta como online se a amostra for recente.
  bool get isDeviceOnline => _isDeviceOnline;

  Future<DailySummaryModel> dailySummary(DateTime day) {
    final deviceId = _deviceId;
    if (deviceId == null) return Future.value(DailySummaryModel.fromSamples(const []));
    return _repository.getDailySummary(deviceId, day);
  }

  void _onAuthStateChanged(User? user) {
    _loggedIn = user != null;
    _restart();
  }

  String? _selectedDeviceId() {
    final id = _vehicles.selectedVehicle?.canDeviceId.trim();
    return id != null && TelemetryRepository.isValidDeviceId(id) ? id : null;
  }

  void _onVehicleChanged() {
    final deviceId = _selectedDeviceId();
    if (deviceId == _deviceId) return;
    _deviceId = deviceId;
    _restart();
  }

  void _restart() {
    _stopListening();
    _current = null;
    _hasLoadError = false;
    if (_loggedIn && _deviceId != null) _startListening(_deviceId!);
    _updateOnlineStatus();
    notifyListeners();
  }

  void _startListening(String deviceId) {
    _receivedInitialValue = false;
    _lastUpdateReceivedAt = null;

    _currentSubscription = _repository.watchCurrent(deviceId).listen(
      (snapshot) {
        // O primeiro valor é só o que já estava no banco, pode ser antigo.
        // Do segundo em diante, o ESP32 acabou de gravar.
        if (_receivedInitialValue) _lastUpdateReceivedAt = DateTime.now();
        _receivedInitialValue = true;

        _current = snapshot;
        _hasLoadError = false;
        _updateOnlineStatus();
        notifyListeners();
      },
      onError: (Object error) {
        debugPrint('Erro ao ler /telemetria/$deviceId/atual: $error');
        _hasLoadError = true;
        notifyListeners();
        // Um erro encerra a escuta do Firebase. Tenta de novo enquanto
        // houver alguém logado (ex: o login ainda estava sendo propagado).
        _retryTimer?.cancel();
        _retryTimer = Timer(_retryDelay, () {
          if (_loggedIn && _deviceId == deviceId) {
            _currentSubscription?.cancel();
            _startListening(deviceId);
          }
        });
      },
    );

    // Sem isso, nada avisaria a tela quando o ESP32 parasse de enviar.
    _onlineTimer?.cancel();
    _onlineTimer = Timer.periodic(_onlineCheckInterval, (_) {
      final wasOnline = _isDeviceOnline;
      _updateOnlineStatus();
      if (_isDeviceOnline != wasOnline) notifyListeners();
    });
  }

  void _stopListening() {
    _currentSubscription?.cancel();
    _currentSubscription = null;
    _onlineTimer?.cancel();
    _retryTimer?.cancel();
  }

  void _updateOnlineStatus() {
    final now = DateTime.now();
    final timestamp = _current?.timestamp;
    final hasRecentTimestamp =
        timestamp != null && now.toUtc().difference(timestamp) <= offlineAfter;
    // Cobre o relógio do ESP32 sem sincronizar e o relógio do celular errado.
    final hasRecentUpdate = _lastUpdateReceivedAt != null &&
        now.difference(_lastUpdateReceivedAt!) <= offlineAfter;
    _isDeviceOnline = _current != null && (hasRecentTimestamp || hasRecentUpdate);
  }

  @override
  void dispose() {
    _vehicles.removeListener(_onVehicleChanged);
    _authSubscription.cancel();
    _stopListening();
    super.dispose();
  }
}
