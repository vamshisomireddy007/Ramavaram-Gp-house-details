import 'dart:async';
import 'dart:convert';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'local_db.dart';

class SyncService {
  SyncService._();
  static final instance = SyncService._();
  StreamSubscription? _subscription;
  bool _running = false;

  Future<void> start() async {
    _subscription ??= Connectivity().onConnectivityChanged.listen((states) {
      if (states.any((s) => s != ConnectivityResult.none)) syncNow();
    });
    await syncNow();
  }

  Future<void> syncNow() async {
    if (_running || Supabase.instance.client.auth.currentSession == null) return;
    _running = true;
    try {
      final db = await LocalDb.instance.database;
      final pending = await db.query('sync_queue', orderBy: 'id ASC', limit: 100);
      for (final item in pending) {
        try {
          final payload = jsonDecode(item['payload'] as String) as Map<String, dynamic>;
          await Supabase.instance.client.from(item['table_name'] as String)
              .upsert(payload);
          await db.delete('sync_queue', where: 'id = ?', whereArgs: [item['id']]);
        } catch (e) {
          await db.update('sync_queue',
            {'attempts': (item['attempts'] as int) + 1, 'last_error': e.toString()},
            where: 'id = ?', whereArgs: [item['id']]);
        }
      }
    } finally { _running = false; }
  }

  Future<void> dispose() async => _subscription?.cancel();
}
