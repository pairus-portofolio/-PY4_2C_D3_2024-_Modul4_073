import 'package:mongo_dart/mongo_dart.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:logbook_app_073/features/logbook/models/log_model.dart';

class MongoService {
  Db? _db;
  DbCollection? _collection;

  Future<void> connect() async {
    final uri = dotenv.env['MONGODB_URI'];

    if (uri == null || uri.isEmpty) {
      throw Exception("MONGODB_URI tidak ditemukan");
    }

    _db = await Db.create(uri);
    await _db!.open();

    _collection = _db!.collection('logs');
  }

  Future<void> close() async {
    await _db?.close();
  }

  // ✅ INSERT
  Future<void> insertLog(LogModel log) async {
    if (_collection == null) {
      throw Exception("Database belum terkoneksi");
    }

    await _collection!.insertOne(log.toMap());
  }

  // ✅ GET ALL
  Future<List<LogModel>> getAllLogs() async {
    if (_collection == null) {
      throw Exception("Database belum terkoneksi");
    }

    final data = await _collection!.find().toList();

    return data.map((e) => LogModel.fromMap(e)).toList();
  }

  // ✅ DELETE
  Future<void> deleteLog(ObjectId id) async {
    if (_collection == null) {
      throw Exception("Database belum terkoneksi");
    }

    await _collection!.deleteOne(where.id(id));
  }
}
