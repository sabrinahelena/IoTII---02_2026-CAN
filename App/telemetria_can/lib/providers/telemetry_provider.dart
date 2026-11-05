import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart' show FirebaseAuth, User;
import 'package:flutter/foundation.dart';

import '../data/models/daily_summary_model.dart';
import '../data/models/vehicle_snapshot_model.dart';
import '../data/repositories/telemetry_repository.dart';

/// Dados vindos do dispositivo CAN (ESP32) pelo Firebase.
///
/// As regras do banco exigem login, então a leitura de /telemetria/atual
/// começa quando alguém entra no app e termina quando sai.
class TelemetryProvider extends ChangeNotifier {
  TelemetryProvider() {
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen(_onAuthStateChanged);
  }

  /// Sem amostra nova há mais que isso → dispositivo considerado offline.
  /// O firmware envia a cada 1 s.
  static const offlineAfter = Duration(seconds: 10);
  static const _onlineCheckInterval = Duration(seconds: 2);
  static const _retryDelay = Duration(seconds: 5);

  final _repository = TelemetryRepository();

  late final StreamSubscription<User?> _authSubscription;
  StreamSubscription<VehicleSnapshotModel?>? _currentSubscription;
  Timer? _onlineTimer;
  Timer? _retryTimer;

  VehicleSnapshotModel? _current;
  bool _hasLoadError = false;
  bool _isDeviceOnline = false;
  bool _receivedInitialValue = false;
  DateTime? _lastUpdateReceivedAt;

  VehicleSnapshotModel? get current => _current;
  bool get hasLoadError => _hasLoadError;

  /// O valor em /telemetria/atual continua lá mesmo com o ESP32 desligado,
  /// então só conta como online se a amostra for recente.
  bool get isDeviceOnline => _isDeviceOnline;

  Future<DailySummaryModel> dailySummary(DateTime day) => _repository.getDailySummary(day);

  void _onAuthStateChanged(User? user) {
    if (user != null) {
      _startListening();
    } else {
      _stopListening();
      _current = null;
      _hasLoadError = false;
      _updateOnlineStatus();
      notifyListeners();
    }
  }

  void _startListening() {
    _stopListening();
    _receivedInitialValue = false;
    _lastUpdateReceivedAt = null;

    _currentSubscription = _repository.watchCurrent().listen(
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
        debugPrint('Erro ao ler /telemetria/atual: $error');
        _hasLoadError = true;
        notifyListeners();
        // Um erro encerra a escuta do Firebase. Tenta de novo enquanto
        // houver alguém logado (ex: o login ainda estava sendo propagado).
        _retryTimer?.cancel();
        _retryTimer = Timer(_retryDelay, () {
          if (FirebaseAuth.instance.currentUser != null) _startListening();
        });
      },
    );

    // Sem isso, nada avisaria a tela quando o ESP32 parasse de enviar.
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
    _authSubscription.cancel();
    _stopListening();
    super.dispose();
  }
}
