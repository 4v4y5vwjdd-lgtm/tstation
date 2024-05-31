import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Local database for viewing history, currently not implemented.
class ViewHistory {
  final int userId;
  final String? dealId;
  final String? tags;
  final String? countries;
  final String? provinces;
  final String? cities;
  final String? areas;
  final String? streets;
  final DateTime createdAt;
  final DateTime updatedAt;

  ViewHistory({
    required this.userId,
    this.dealId,
    this.tags,
    this.countries,
    this.provinces,
    this.cities,
    this.areas,
    this.streets,
    required this.createdAt,
    required this.updatedAt,
  });

  static Database? database;

  static Future<Database> initDatabase() async {
    database = await openDatabase(
      join(await getDatabasesPath(), 'user_history.db'),
      onCreate: (db, version) {
        return db.execute(
          '''CREATE TABLE user_history (
              user_id bigint NOT NULL,
              deal_id json DEFAULT NULL,
              tags json DEFAULT NULL,
              countries json DEFAULT NULL,
              provinces json DEFAULT NULL,
              cities json DEFAULT NULL,
              areas json DEFAULT NULL,
              streets json DEFAULT NULL,
              created_at timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
              updated_at timestamp NULL DEFAULT NULL ON UPDATE CURRENT_TIMESTAMP,
            )''',
        );
      },
      version: 1,
    );
    return database!;
  }

  static Future<Database> getDBConnect() async {
    if (database != null) {
      return database!;
    }
    return await initDatabase();
  }
}
