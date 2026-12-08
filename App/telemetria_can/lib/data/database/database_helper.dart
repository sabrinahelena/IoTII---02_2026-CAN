import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';

/// Banco SQLite local do app. Tabelas:
/// - users: NÃO É MAIS USADA — login/cadastro agora são pelo Firebase Auth.
///   A tabela continua sendo criada só pra não precisar de migração.
/// - vehicles: NÃO É MAIS USADA — o veículo agora fica no Firebase, na conta
///   de cada usuário (/usuarios/{uid}/veiculo).
/// - telemetry_readings, ignition_events: NÃO SÃO MAIS USADAS — a telemetria
///   agora vem do Firebase. Continuam só pra não precisar apagar tabelas.
/// - daily_summaries: resumo de dias passados, pra não baixar de novo do Firebase
/// - app_settings: chave-valor simples (ex: limite de velocidade)
class DatabaseHelper {
  DatabaseHelper._internal();
  static final DatabaseHelper instance = DatabaseHelper._internal();

  static const _dbFileName = 'telemetria_can.db';

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final documentsDir = await getApplicationDocumentsDirectory();
    final path = join(documentsDir.path, _dbFileName);

    return await openDatabase(
      path,
      version: 3,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await _createUsersTable(db);
    await _createDailySummariesTable(db);

    await db.execute('''
      CREATE TABLE vehicles (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        brand TEXT NOT NULL,
        model TEXT NOT NULL,
        year INTEGER NOT NULL,
        plate TEXT NOT NULL,
        can_device_id TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE telemetry_readings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        signal_name TEXT NOT NULL,
        value REAL NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
      )
    ''');
    await db.execute(
        'CREATE INDEX idx_readings_signal_time ON telemetry_readings (signal_name, timestamp)');

    await db.execute('''
      CREATE TABLE ignition_events (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        vehicle_id INTEGER NOT NULL,
        type TEXT NOT NULL,
        timestamp TEXT NOT NULL,
        FOREIGN KEY (vehicle_id) REFERENCES vehicles (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE app_settings (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');
  }

  /// Roda quando alguém já tinha o app instalado numa versão anterior do
  /// banco (version 1, sem tabela de usuários) e agora abre essa versão
  /// nova — cria só o que faltava, sem apagar os dados que já existiam
  /// (veículo cadastrado, leituras, etc).
  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await _createUsersTable(db);
    }
    if (oldVersion < 3) {
      await _createDailySummariesTable(db);
    }
  }

  Future<void> _createUsersTable(Database db) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password_hash TEXT NOT NULL
      )
    ''');
  }

  Future<void> _createDailySummariesTable(Database db) async {
    await db.execute('''
      CREATE TABLE daily_summaries (
        day TEXT PRIMARY KEY,
        summary TEXT NOT NULL
      )
    ''');
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}
