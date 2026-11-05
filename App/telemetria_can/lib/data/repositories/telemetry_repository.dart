import 'dart:convert';

import 'package:firebase_database/firebase_database.dart';
import 'package:intl/intl.dart';
import 'package:sqflite/sqflite.dart';

import '../../core/utils/device_time.dart';
import '../database/database_helper.dart';
import '../models/daily_summary_model.dart';
import '../models/vehicle_snapshot_model.dart';

/// Lê a telemetria que o ESP32 grava no Firebase Realtime Database.
class TelemetryRepository {
  final _firebase = FirebaseDatabase.instance;
  final _dbHelper = DatabaseHelper.instance;

  /// Amostra atual, atualizada a cada gravação do ESP32. Emite null se
  /// /telemetria/atual não existir.
  Stream<VehicleSnapshotModel?> watchCurrent() {
    return _firebase.ref('telemetria/atual').onValue.map((event) {
      final value = event.snapshot.value;
      return value is Map ? VehicleSnapshotModel.fromJson(value) : null;
    });
  }

  /// Resumo de um dia (em Brasília). Dias que já acabaram não mudam mais, então
  /// ficam guardados no celular e só são baixados uma vez.
  Future<DailySummaryModel> getDailySummary(DateTime day) async {
    final dayKey = DateFormat('yyyy-MM-dd').format(day);
    final isPastDay = DateTime.utc(day.year, day.month, day.day).isBefore(deviceToday());

    if (isPastDay) {
      final cached = await _readCachedSummary(dayKey);
      if (cached != null) return cached;
    }

    final summary = DailySummaryModel.fromSamples(await _fetchSamples(day));

    // Dia vazio não é guardado: é rápido consultar de novo.
    if (isPastDay && !summary.isEmpty) {
      await _cacheSummary(dayKey, summary);
    }
    return summary;
  }

  /// Baixa só as amostras do dia. Nunca baixar /telemetria/historico inteiro:
  /// são cerca de 86 mil amostras por dia de carro ligado.
  Future<List<TimedSample>> _fetchSamples(DateTime day) async {
    final start = deviceDayStartUtc(day);
    final end = start.add(const Duration(days: 1));

    final snapshot = await _firebase
        .ref('telemetria/historico')
        .orderByKey()
        .startAt(pushKeyPrefix(start))
        .endBefore(pushKeyPrefix(end))
        .get();

    final children = snapshot.children.toList()
      ..sort((a, b) => a.key!.compareTo(b.key!));

    final samples = <TimedSample>[];
    for (final child in children) {
      final value = child.value;
      if (value is! Map) continue;

      final data = VehicleSnapshotModel.fromJson(value);
      // Sem relógio sincronizado o ESP32 manda horário inválido; a hora da
      // chave continua certa.
      final time = data.timestamp ?? pushKeyTime(child.key!);
      if (time != null) samples.add(TimedSample(time: time, data: data));
    }
    return samples;
  }

  Future<DailySummaryModel?> _readCachedSummary(String dayKey) async {
    final db = await _dbHelper.database;
    final rows = await db.query(
      'daily_summaries',
      where: 'day = ?',
      whereArgs: [dayKey],
    );
    if (rows.isEmpty) return null;
    return DailySummaryModel.fromJson(
      jsonDecode(rows.first['summary'] as String) as Map<String, dynamic>,
    );
  }

  Future<void> _cacheSummary(String dayKey, DailySummaryModel summary) async {
    final db = await _dbHelper.database;
    await db.insert(
      'daily_summaries',
      {'day': dayKey, 'summary': jsonEncode(summary.toJson())},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
