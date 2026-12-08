import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:telemetria_can/core/utils/device_time.dart';
import 'package:telemetria_can/data/models/daily_summary_model.dart';
import 'package:telemetria_can/data/models/vehicle_snapshot_model.dart';

// Amostra real de /telemetria/historico: gravada às 11:56:50 (Brasília).
const _realKey = '-P5RkpjxUA1bie5IyFQC';

TimedSample _sample(
  int second, {
  bool ignicao = true,
  int rpm = 0,
  int speed = 0,
  int temp = 0,
}) {
  return TimedSample(
    time: DateTime.utc(2026, 11, 2, 15, 0, second),
    data: VehicleSnapshotModel(
      timestamp: DateTime.utc(2026, 11, 2, 15, 0, second),
      ignicao: ignicao,
      combustivelPct: 90,
      rpm: rpm,
      velocidadeKmh: speed,
      status: EngineStatus.emFuncionamento,
      tempArrefC: temp,
      freio: false,
      arCondicionado: false,
    ),
  );
}

void main() {
  group('horário', () {
    test('lê o timestamp do firmware como horário de Brasília', () {
      expect(
        VehicleSnapshotModel.parseDeviceTimestamp('02/11/2026 11:56:50'),
        DateTime.utc(2026, 11, 2, 14, 56, 50),
      );
    });

    test('rejeita relógio não sincronizado e texto inválido', () {
      expect(VehicleSnapshotModel.parseDeviceTimestamp('00/00/0000 00:00:00'), isNull);
      expect(VehicleSnapshotModel.parseDeviceTimestamp('ontem'), isNull);
      expect(VehicleSnapshotModel.parseDeviceTimestamp(null), isNull);
    });

    test('o dia em Brasília começa às 03:00 UTC', () {
      expect(deviceDayStartUtc(DateTime(2026, 11, 2)), DateTime.utc(2026, 11, 2, 3));
    });
  });

  group('chaves de push', () {
    test('a hora da chave real bate com o timestamp da amostra', () {
      final keyTime = pushKeyTime(_realKey)!;
      final timestamp = VehicleSnapshotModel.parseDeviceTimestamp('02/11/2026 11:56:50')!;
      expect(keyTime.difference(timestamp).inSeconds.abs(), lessThanOrEqualTo(2));
    });

    test('o prefixo gerado é o início da chave real', () {
      expect(_realKey.startsWith(pushKeyPrefix(pushKeyTime(_realKey)!)), isTrue);
    });

    test('a chave real fica dentro do intervalo do dia dela e fora dos vizinhos', () {
      final start = deviceDayStartUtc(DateTime(2026, 11, 2));
      final end = start.add(const Duration(days: 1));
      expect(_realKey.compareTo(pushKeyPrefix(start)), greaterThan(0));
      expect(_realKey.compareTo(pushKeyPrefix(end)), lessThan(0));

      final nextDay = deviceDayStartUtc(DateTime(2026, 11, 3));
      expect(_realKey.compareTo(pushKeyPrefix(nextDay)), lessThan(0));
    });

    test('chave em outro formato não tem horário', () {
      expect(pushKeyTime('abc'), isNull);
      expect(pushKeyTime('!!!!!!!!!!!!'), isNull);
    });
  });

  group('resumo do dia', () {
    test('RPM e velocidade ignoram o motor desligado', () {
      final summary = DailySummaryModel.fromSamples([
        _sample(0, rpm: 0, speed: 0),
        _sample(1, rpm: 800, speed: 0),
        _sample(2, rpm: 1200, speed: 20),
      ]);
      expect(summary.sampleCount, 3);
      expect(summary.rpm.min, 800);
      expect(summary.rpm.max, 1200);
      expect(summary.rpm.avg, 1000);
      expect(summary.speed.max, 20);
    });

    test('temperatura ignora ignição desligada e zero antes do primeiro pacote', () {
      final summary = DailySummaryModel.fromSamples([
        _sample(0, temp: 0),
        _sample(1, temp: 80),
        _sample(2, temp: 90),
        _sample(3, ignicao: false, temp: 200),
      ]);
      expect(summary.coolantTemp.min, 80);
      expect(summary.coolantTemp.max, 90);
    });

    test('evento de ignição só quando o estado muda', () {
      final summary = DailySummaryModel.fromSamples([
        _sample(0, ignicao: false),
        _sample(1, ignicao: false),
        _sample(2, ignicao: true),
        _sample(3, ignicao: true),
        _sample(4, ignicao: false),
      ]);
      expect(summary.ignitionEvents.map((e) => e.turnedOn), [true, false]);
      expect(summary.ignitionEvents.first.time, DateTime.utc(2026, 11, 2, 15, 0, 2));
    });

    test('dia sem amostras fica vazio', () {
      final summary = DailySummaryModel.fromSamples([]);
      expect(summary.isEmpty, isTrue);
      expect(summary.rpm.isEmpty, isTrue);
      expect(summary.ignitionEvents, isEmpty);
    });

    test('resumo guardado no celular volta igual', () {
      final original = DailySummaryModel.fromSamples([
        _sample(0, ignicao: false),
        _sample(1, rpm: 900, speed: 10, temp: 85),
      ]);
      final restored = DailySummaryModel.fromJson(
        jsonDecode(jsonEncode(original.toJson())) as Map<String, dynamic>,
      );
      expect(restored.sampleCount, 2);
      expect(restored.rpm.max, 900);
      expect(restored.ignitionEvents.single.turnedOn, isTrue);
      expect(restored.ignitionEvents.single.time, DateTime.utc(2026, 11, 2, 15, 0, 1));
    });
  });

  test('lê a amostra no formato real do Firebase', () {
    final data = VehicleSnapshotModel.fromJson({
      'timestamp': '02/11/2026 13:32:46',
      'painel': {'ignicao': false, 'combustivel_pct': 90},
      'motor': {
        'rpm': 0,
        'velocidade_kmh': 0,
        'status': 'desligado',
        'tempArref_c': 81,
        'freio': false,
        'arCondicionado': false,
      },
    });
    expect(data.timestamp, DateTime.utc(2026, 11, 2, 16, 32, 46));
    expect(data.combustivelPct, 90);
    expect(data.tempArrefC, 81);
    expect(data.status, EngineStatus.desligado);
    expect(data.ignicao, isFalse);
  });


  group('formato com média de 30 s (dez/2026)', () {
    // Registros reais de telemetria/<ID>/historico em 05/12/2026, na ordem.
    TimedSample real(
      String time,
      String tipo,
      bool ignicao,
      String status, {
      int rpm = 0,
      int temp = 0,
      int comb = 46,
      Object freio = 0,
    }) {
      final data = VehicleSnapshotModel.fromJson({
        'esp_id': 'ESP32_TESTE',
        'tipo': tipo,
        'timestamp': '05/12/2026 $time',
        'painel': {'ignicao': ignicao, 'combustivel_pct': comb},
        'motor': {
          'rpm': rpm,
          'velocidade_kmh': 0,
          'status': status,
          'tempArref_c': temp,
          'freio': freio,
          'arCondicionado': true,
        },
      });
      return TimedSample(time: data.timestamp!, data: data);
    }

    final day = [
      // Ao ligar, antes do primeiro pacote CAN: tudo zerado, alternando.
      real('13:41:27', 'evento_estado', false, 'partida', comb: 0),
      real('13:41:27', 'evento_estado', false, 'desligado', comb: 0),
      real('13:41:27', 'evento_estado', false, 'partida', comb: 0),
      real('13:41:31', 'evento_estado', true, 'em_funcionamento', rpm: 405, temp: 85),
      real('13:41:52', 'media_30s', true, 'em_funcionamento', rpm: 998, temp: 85),
      real('13:42:22', 'media_30s', true, 'em_funcionamento', rpm: 638, temp: 85),
      real('13:47:29', 'evento_estado', true, 'desligado', temp: 81),
      real('13:47:52', 'media_30s', false, 'desligado', rpm: 494, temp: 80),
      real('13:48:22', 'media_30s', false, 'desligado', temp: 78),
      real('13:50:14', 'evento_estado', true, 'partida', temp: 72),
      real('13:50:16', 'evento_estado', true, 'em_funcionamento', rpm: 775, temp: 77),
      real('13:50:22', 'media_30s', true, 'em_funcionamento', rpm: 756, temp: 80, freio: 17.79),
    ];

    test('lê tipo, evento e freio em número', () {
      final media = day.last.data;
      expect(media.type, SampleType.media);
      expect(media.freio, isTrue);
      expect(day[4].data.freio, isFalse);
      expect(day.first.data.type, SampleType.evento);
      expect(VehicleSnapshotModel.fromJson(const {}).type, SampleType.leitura);
    });

    test('ignora as amostras zeradas da inicialização', () {
      final summary = DailySummaryModel.fromSamples(day);
      expect(summary.sampleCount, day.length - 3);
    });

    test('estatísticas usam só as médias', () {
      final summary = DailySummaryModel.fromSamples(day);
      expect(summary.rpm.max, 998);
      expect(summary.rpm.min, 494);
      expect(summary.coolantTemp.min, 80);
    });

    test('eventos de ignição do dia, incluindo a primeira partida', () {
      final events = DailySummaryModel.fromSamples(day).ignitionEvents;
      expect(events.map((e) => e.turnedOn), [true, false, true]);
      expect(events.first.time, day[3].time);
      expect(events[1].time, day[7].time);
      expect(events[2].time, day[9].time);
    });
  });
}
