import 'dart:convert';

import 'package:efp_core/efp_core.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// One queued penalty saved on the phone.
class PendingPenalty {
  const PendingPenalty({
    required this.draft,
    required this.createdAt,
    this.lastError,
    this.attempts = 0,
  });

  final PenaltyDraft draft;
  final DateTime createdAt;
  final String? lastError;
  final int attempts;

  Map<String, Object?> toRow() => {
        'id': draft.id,
        'payload': jsonEncode(draft.toJson()),
        'created_at': createdAt.toIso8601String(),
        'last_error': lastError,
        'attempts': attempts,
      };

  factory PendingPenalty.fromRow(Map<String, Object?> row) {
    final decoded = jsonDecode((row['payload'] as String?) ?? '{}');
    return PendingPenalty(
      draft: PenaltyDraft.fromJson(asMap(decoded)),
      createdAt: DateTime.tryParse((row['created_at'] as String?) ?? '') ?? DateTime.now(),
      lastError: row['last_error'] as String?,
      attempts: (row['attempts'] as int?) ?? 0,
    );
  }
}

/// SQLite-backed offline queue. The primary key is the draft UUID, which is
/// also the idempotency key sent to the server, so a retry can never create a
/// second penalty.
class PendingPenaltyStore {
  Database? _db;

  Future<Database> _open() async {
    if (_db != null) return _db!;
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'efp_police.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE pending_penalties (
            id TEXT PRIMARY KEY,
            payload TEXT NOT NULL,
            created_at TEXT NOT NULL,
            last_error TEXT,
            attempts INTEGER NOT NULL DEFAULT 0
          )
        ''');
      },
    );
    return _db!;
  }

  Future<List<PendingPenalty>> list() async {
    final db = await _open();
    final rows = await db.query('pending_penalties', orderBy: 'created_at ASC');
    return rows.map(PendingPenalty.fromRow).toList();
  }

  Future<void> add(PendingPenalty pending) async {
    final db = await _open();
    await db.insert(
      'pending_penalties',
      pending.toRow(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> remove(String id) async {
    final db = await _open();
    await db.delete('pending_penalties', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> markFailure(String id, String errorCode, int attempts) async {
    final db = await _open();
    await db.update(
      'pending_penalties',
      {'last_error': errorCode, 'attempts': attempts},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
