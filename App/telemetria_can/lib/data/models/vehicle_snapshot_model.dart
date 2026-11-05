/// Uma amostra completa enviada pelo ESP32 ao Firebase, no mesmo formato
/// que o firmware grava em /telemetria/atual e /telemetria/historico:
///
/// {
///   "timestamp": "09/10/2026 14:00:00",
///   "painel": { "ignicao": true, "combustivel_pct": 75 },
///   "motor":  { "rpm": 850, "velocidade_kmh": 0, "status": "em_funcionamento",
///               "tempArref_c": 90, "freio": false, "arCondicionado": false }
/// }
class VehicleSnapshotModel {
  /// Horário da leitura, já convertido pra UTC. Null se o ESP32 não
  /// conseguiu sincronizar o relógio (ele manda "00/00/0000 00:00:00").
  final DateTime? timestamp;
  final bool ignicao;
  final int combustivelPct;
  final int rpm;
  final int velocidadeKmh;
  final EngineStatus status;
  final int tempArrefC;
  final bool freio;

  /// Enviado pelo firmware, mas ainda não testado no veículo.
  final bool arCondicionado;

  VehicleSnapshotModel({
    required this.timestamp,
    required this.ignicao,
    required this.combustivelPct,
    required this.rpm,
    required this.velocidadeKmh,
    required this.status,
    required this.tempArrefC,
    required this.freio,
    required this.arCondicionado,
  });

  factory VehicleSnapshotModel.fromJson(Map<dynamic, dynamic> json) {
    final painel = (json['painel'] as Map?) ?? const {};
    final motor = (json['motor'] as Map?) ?? const {};
    return VehicleSnapshotModel(
      timestamp: parseDeviceTimestamp(json['timestamp'] as String?),
      ignicao: painel['ignicao'] == true,
      combustivelPct: (painel['combustivel_pct'] as num?)?.toInt() ?? 0,
      rpm: (motor['rpm'] as num?)?.toInt() ?? 0,
      velocidadeKmh: (motor['velocidade_kmh'] as num?)?.toInt() ?? 0,
      status: EngineStatus.fromFirmware(motor['status'] as String?),
      tempArrefC: (motor['tempArref_c'] as num?)?.toInt() ?? 0,
      freio: motor['freio'] == true,
      arCondicionado: motor['arCondicionado'] == true,
    );
  }

  /// Converte o texto "DD/MM/AAAA HH:MM:SS" do firmware (horário de
  /// Brasília, UTC-3, sem fuso no texto) para um DateTime em UTC.
  /// Retorna null para formato inválido ou relógio não sincronizado.
  static DateTime? parseDeviceTimestamp(String? text) {
    if (text == null) return null;
    final match = RegExp(r'^(\d{2})/(\d{2})/(\d{4}) (\d{2}):(\d{2}):(\d{2})$').firstMatch(text.trim());
    if (match == null) return null;
    final p = [for (var i = 1; i <= 6; i++) int.parse(match.group(i)!)];
    final (day, month, year, hour, minute, second) = (p[0], p[1], p[2], p[3], p[4], p[5]);
    if (year == 0 || month == 0 || day == 0) return null;
    // +3h: de UTC-3 para UTC.
    return DateTime.utc(year, month, day, hour + 3, minute, second);
  }
}

enum EngineStatus {
  desligado('Desligado'),
  partida('Dando partida'),
  emFuncionamento('Em funcionamento'),
  desconhecido('Desconhecido');

  const EngineStatus(this.label);
  final String label;

  static EngineStatus fromFirmware(String? value) {
    switch (value) {
      case 'desligado':
        return EngineStatus.desligado;
      case 'partida':
        return EngineStatus.partida;
      case 'em_funcionamento':
        return EngineStatus.emFuncionamento;
      default:
        return EngineStatus.desconhecido;
    }
  }
}
