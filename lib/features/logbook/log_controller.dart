import 'package:flutter/material.dart';
import '../../../services/mongo_service.dart';
import 'models/log_model.dart';

class LogController {
  final ValueNotifier<List<LogModel>> logsNotifier = ValueNotifier([]);

  final MongoService _mongoService = MongoService();

  LogController();

  // 🔌 INIT DATABASE
  Future<List<LogModel>> init() async {
    await _mongoService.connect();
    return await loadFromCloud();
  }

  // 📥 LOAD DATA FROM ATLAS
  Future<List<LogModel>> loadFromCloud() async {
    final logs = await _mongoService.getAllLogs();
    logsNotifier.value = logs;
    return logs;
  }

  // ➕ ADD LOG
  Future<List<LogModel>> addLog(
    String title,
    String desc, {
    String category = 'Pribadi',
  }) async {
    final newLog = LogModel(
      title: title,
      description: desc,
      date: DateTime.now().toString(),
      category: category,
    );

    await _mongoService.insertLog(newLog);
    return await loadFromCloud();
  }

  // ✏ UPDATE LOG
  Future<List<LogModel>> updateLog(
    int index,
    String title,
    String desc, {
    String category = 'Pribadi',
  }) async {
    final currentLogs = logsNotifier.value;

    final oldLog = currentLogs[index];

    final updatedLog = LogModel(
      id: oldLog.id,
      title: title,
      description: desc,
      date: DateTime.now().toString(),
      category: category,
    );

    // delete lama → insert baru (simple approach)
    if (oldLog.id != null) {
      await _mongoService.deleteLog(oldLog.id!);
    }

    await _mongoService.insertLog(updatedLog);
    return await loadFromCloud();
  }

  // 🗑 DELETE LOG
  Future<List<LogModel>> removeLog(int index) async {
    final log = logsNotifier.value[index];

    if (log.id != null) {
      await _mongoService.deleteLog(log.id!);
    }

    return await loadFromCloud();
  }
}
