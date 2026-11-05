import '../database/database_helper.dart';
import '../models/vehicle_model.dart';

class VehicleRepository {
  final _dbHelper = DatabaseHelper.instance;

  Future<int> insertVehicle(VehicleModel vehicle) async {
    final db = await _dbHelper.database;
    return await db.insert('vehicles', vehicle.toMap());
  }

  Future<List<VehicleModel>> getAllVehicles() async {
    final db = await _dbHelper.database;
    final maps = await db.query('vehicles');
    return maps.map((m) => VehicleModel.fromMap(m)).toList();
  }

  Future<int> updateVehicle(VehicleModel vehicle) async {
    final db = await _dbHelper.database;
    return await db.update(
      'vehicles',
      vehicle.toMap(),
      where: 'id = ?',
      whereArgs: [vehicle.id],
    );
  }
}
