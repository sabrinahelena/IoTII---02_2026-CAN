/// Uma amostra enviada pelo ESP32 ao Firebase, no formato que o firmware grava
/// em /telemetria/{id do ESP32}/atual e /telemetria/{id do ESP32}/historico:
///
/// {
///   "esp_id": "ESP32_A1B2C3D4E5F6",
///   "tipo": "media_30s",               // ou "evento_estado"
///   "evento": "partida",               // só nos eventos
///   "timestamp": "05/12/2026 14:00:00",
///   "painel": { "ignicao": true, "combustivel_pct": 46 },
///   "motor":  { "rpm": 650, "velocidade_kmh": 0, "status": "em_funcionamento",
///               "tempArref_c": 85, "freio": 0, "arCondicionado": true }
/// }
class VehicleSnapshotModel {
  /// Horário da leitura, já convertido pra UTC. Null se o ESP32 não
  /// conseguiu sincronizar o relógio (ele manda "00/00/0000 00:00:00").
  final DateTime? timestamp;
  final SampleType type;

  /// Só nos eventos: o novo estado do motor ("partida", "desligado"...).
  final String? event;
  final bool ignicao;
  final int combustivelPct;
  final int rpm;
  final int velocidadeKmh;
  final EngineStatus status;
  final int tempArrefC;

  /// Nas médias de 30 s o firmware manda um número (0 = não acionado no
  /// período); nas versões antigas mandava true/false.
  final bool freio;

  /// Enviado pelo firmware, mas ainda não testado no veículo.
  final bool arCondicionado;

  VehicleSnapshotModel({
    required this.timestamp,
    this.type = SampleType.leitura,
    this.event,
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
      type: SampleType.fromFirmware(json['tipo'] as String?),
      event: json['evento'] as String?,
      ignicao: _asBool(painel['ignicao']),
      combustivelPct: _asInt(painel['combustivel_pct']),
      rpm: _asInt(motor['rpm']),
      velocidadeKmh: _asInt(motor['velocidade_kmh']),
      status: EngineStatus.fromFirmware(motor['status'] as String?),
      tempArrefC: _asInt(motor['tempArref_c']),
      freio: _asBool(motor['freio']),
      arCondicionado: _asBool(motor['arCondicionado']),
    );
  }

  /// Logo depois de ligar, antes de chegar o primeiro pacote CAN, o ESP32
  /// grava amostras com tudo zerado (inclusive combustível) e alterna entre
  /// "partida" e "desligado". Elas não dizem nada sobre o carro.
  bool get hasCanData => ignicao || rpm > 0 || combustivelPct > 0 || tempArrefC > 0;

  static bool _asBool(Object? value) => value == true || (value is num && value > 0);

  static int _asInt(Object? value) => value is num ? value.round() : 0;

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

/// Por que o ESP32 gravou a amostra.
enum SampleType {
  /// Média dos últimos 30 s.
  media,

  /// Gravada na hora em que o estado do motor mudou (valores instantâneos).
  evento,

  /// Formato antigo, sem o campo "tipo".
  leitura;

  static SampleType fromFirmware(String? value) {
    if (value == null) return SampleType.leitura;
    if (value.startsWith('media')) return SampleType.media;
    if (value.startsWith('evento')) return SampleType.evento;
    return SampleType.leitura;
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
