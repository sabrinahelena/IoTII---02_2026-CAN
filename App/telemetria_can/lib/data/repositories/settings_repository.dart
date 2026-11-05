import 'package:sqflite/sqflite.dart';

import '../database/database_helper.dart';

/// Guarda configurações simples do app em uma tabela chave-valor.
/// Hoje usado só para o limite de velocidade (tela Histórico), mas serve
/// para qualquer outra preferência futura.
class SettingsRepository {
  final _dbHelper = DatabaseHelper.instance;

  static const speedLimitKey = 'speed_limit_kmh';
  static const defaultSpeedLimit = 120;

  Future<int> getSpeedLimit() async {
    final db = await _dbHelper.database;
    final result = await db.query(
      'app_settings',
      where: 'key = ?',
      whereArgs: [speedLimitKey],
    );
    if (result.isEmpty) return defaultSpeedLimit;
    return int.tryParse(result.first['value'] as String) ?? defaultSpeedLimit;
  }

  Future<void> setSpeedLimit(int value) async {
    final db = await _dbHelper.database;
    await db.insert(
      'app_settings',
      {'key': speedLimitKey, 'value': '$value'},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }
}
