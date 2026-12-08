import 'vehicle_snapshot_model.dart';

/// Resumo de um dia de telemetria, calculado no celular a partir das amostras
/// do histórico do ESP32. É o que as telas de Relatório e Histórico usam.
class DailySummaryModel {
  final int sampleCount;
  final SignalStats rpm;
  final SignalStats speed;
  final SignalStats coolantTemp;

  /// Do mais antigo para o mais recente.
  final List<IgnitionEvent> ignitionEvents;

  DailySummaryModel({
    required this.sampleCount,
    required this.rpm,
    required this.speed,
    required this.coolantTemp,
    required this.ignitionEvents,
  });

  bool get isEmpty => sampleCount == 0;

  /// [samples] precisa estar em ordem cronológica.
  factory DailySummaryModel.fromSamples(List<TimedSample> samples) {
    final rpm = _StatsBuilder();
    final speed = _StatsBuilder();
    final coolantTemp = _StatsBuilder();
    final events = <IgnitionEvent>[];

    var count = 0;
    bool? previousIgnition;
    for (final sample in samples) {
      final data = sample.data;
      if (!data.hasCanData) continue;
      count++;

      // Os eventos têm valores instantâneos, gravados fora do intervalo de
      // 30 s; misturá-los às médias distorceria a média do dia.
      if (data.type != SampleType.evento) {
        // Com o motor desligado o firmware manda RPM e velocidade zerados, o
        // que distorceria mínimo e média.
        if (data.rpm > 0) {
          rpm.add(data.rpm);
          speed.add(data.velocidadeKmh);
        }

        // A temperatura continua com o último valor depois de desligar.
        if (data.ignicao && data.tempArrefC > 0) {
          coolantTemp.add(data.tempArrefC);
        }
      }

      final changed = previousIgnition != null && previousIgnition != data.ignicao;
      // O ESP32 liga junto com o carro: a primeira amostra do dia pode já ser
      // o evento de partida.
      final firstStart =
          previousIgnition == null && data.ignicao && data.type == SampleType.evento;
      if (changed || firstStart) {
        events.add(IgnitionEvent(turnedOn: data.ignicao, time: sample.time));
      }
      previousIgnition = data.ignicao;
    }

    return DailySummaryModel(
      sampleCount: count,
      rpm: rpm.build(),
      speed: speed.build(),
      coolantTemp: coolantTemp.build(),
      ignitionEvents: events,
    );
  }

  Map<String, dynamic> toJson() => {
        'sampleCount': sampleCount,
        'rpm': rpm.toJson(),
        'speed': speed.toJson(),
        'coolantTemp': coolantTemp.toJson(),
        'ignitionEvents': ignitionEvents.map((e) => e.toJson()).toList(),
      };

  factory DailySummaryModel.fromJson(Map<String, dynamic> json) {
    return DailySummaryModel(
      sampleCount: json['sampleCount'] as int,
      rpm: SignalStats.fromJson(json['rpm'] as Map<String, dynamic>),
      speed: SignalStats.fromJson(json['speed'] as Map<String, dynamic>),
      coolantTemp: SignalStats.fromJson(json['coolantTemp'] as Map<String, dynamic>),
      ignitionEvents: (json['ignitionEvents'] as List)
          .map((e) => IgnitionEvent.fromJson(e as Map<String, dynamic>))
          .toList(),
    );
  }
}

/// Uma amostra do histórico com o instante (UTC) em que aconteceu.
class TimedSample {
  final DateTime time;
  final VehicleSnapshotModel data;

  TimedSample({required this.time, required this.data});
}

/// Máximo, média e mínimo de um sinal. Todos null quando não há leituras.
class SignalStats {
  final double? max;
  final double? avg;
  final double? min;

  const SignalStats({this.max, this.avg, this.min});

  bool get isEmpty => max == null;

  Map<String, dynamic> toJson() => {'max': max, 'avg': avg, 'min': min};

  factory SignalStats.fromJson(Map<String, dynamic> json) {
    return SignalStats(
      max: (json['max'] as num?)?.toDouble(),
      avg: (json['avg'] as num?)?.toDouble(),
      min: (json['min'] as num?)?.toDouble(),
    );
  }
}

class IgnitionEvent {
  final bool turnedOn;
  final DateTime time;

  IgnitionEvent({required this.turnedOn, required this.time});

  Map<String, dynamic> toJson() => {'turnedOn': turnedOn, 'time': time.toIso8601String()};

  factory IgnitionEvent.fromJson(Map<String, dynamic> json) {
    return IgnitionEvent(
      turnedOn: json['turnedOn'] as bool,
      time: DateTime.parse(json['time'] as String),
    );
  }
}

class _StatsBuilder {
  int _count = 0;
  int _sum = 0;
  int? _max;
  int? _min;

  void add(int value) {
    _count++;
    _sum += value;
    if (_max == null || value > _max!) _max = value;
    if (_min == null || value < _min!) _min = value;
  }

  SignalStats build() {
    if (_count == 0) return const SignalStats();
    return SignalStats(
      max: _max!.toDouble(),
      avg: _sum / _count,
      min: _min!.toDouble(),
    );
  }
}
