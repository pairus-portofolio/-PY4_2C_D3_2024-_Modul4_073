import 'package:mongo_dart/mongo_dart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logbook_app_073/features/logbook/models/log_model.dart';
import '../helper/log_helper.dart';

class MongoService {
  Db? _db;
  DbCollection? _collection;

  Future<void> connect() async {
    // 🛡️ Guard against accidental multiple connections
    if (_db != null) {
      if (_db!.state == State.open) return;
      if (_db!.state == State.opening) {
        // Tunggu sebentar sampai statusnya berubah jika sedang opening
        while (_db!.state == State.opening) {
          await Future.delayed(const Duration(milliseconds: 100));
        }
        return;
      }
    }

    final uri = dotenv.env['MONGODB_URI'];

    if (uri == null || uri.isEmpty) {
      await LogHelper.writeLog(
        "MONGODB_URI tidak ditemukan",
        source: 'MongoService',
        level: 1,
      );
      throw Exception("MONGODB_URI tidak ditemukan");
    }

    _db = await Db.create(uri);
    await _db!.open();

    _collection = _db!.collection('logs');
    await LogHelper.writeLog(
      "Berhasil terkoneksi ke MongoDB",
      source: 'MongoService',
      level: 2,
    );
  }

  Future<void> close() async {
    await _db?.close();
  }

  // ✅ INSERT
  Future<void> insertLog(LogModel log) async {
    if (_collection == null) {
      await LogHelper.writeLog(
        "Database belum terkoneksi (insertLog)",
        source: 'MongoService',
        level: 1,
      );
      throw Exception("Database belum terkoneksi");
    }

    await _collection!.insertOne(log.toMap());
    await LogHelper.writeLog(
      "Catatan baru ditambahkan: ${log.title}",
      source: 'MongoService',
      level: 3,
    );
  }

  // ✅ GET ALL
  Future<List<LogModel>> getAllLogs() async {
    if (_collection == null) {
      await LogHelper.writeLog(
        "Database belum terkoneksi (getAllLogs)",
        source: 'MongoService',
        level: 1,
      );
      throw Exception("Database belum terkoneksi");
    }

    final data = await _collection!.find().toList();
    await LogHelper.writeLog(
      "Mengambil ${data.length} catatan dari Atlas",
      source: 'MongoService',
      level: 3,
    );

    return data.map((e) => LogModel.fromMap(e)).toList();
  }

  // ✅ DELETE
  Future<void> deleteLog(ObjectId id) async {
    if (_collection == null) {
      await LogHelper.writeLog(
        "Database belum terkoneksi (deleteLog)",
        source: 'MongoService',
        level: 1,
      );
      throw Exception("Database belum terkoneksi");
    }

    await _collection!.deleteOne(where.id(id));
    await LogHelper.writeLog(
      "Catatan dengan ID $id berhasil dihapus",
      source: 'MongoService',
      level: 2,
    );
  }
}
