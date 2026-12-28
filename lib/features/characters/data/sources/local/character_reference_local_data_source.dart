import 'package:sqflite/sqflite.dart';

import 'package:mycharacterlist/core/database/app_database.dart';
import 'package:mycharacterlist/features/characters/domain/entities/grade_definition.dart';
import 'package:mycharacterlist/features/characters/data/models/grade_definition_model.dart';

class CharacterReferenceLocalDataSource {
  const CharacterReferenceLocalDataSource({required AppDatabase appDatabase})
    : _appDatabase = appDatabase;

  final AppDatabase _appDatabase;

  Future<List<String>> getAnimeTitles() => _getNames('anime_titles');

  Future<Map<String, int>> getAnimeCharacterCounts() async {
    final database = await _appDatabase.database;
    final rows = await database.rawQuery(
      'SELECT source_title, COUNT(*) AS count FROM characters '
      'GROUP BY source_title',
    );

    return {
      for (final row in rows)
        row['source_title']! as String: row['count']! as int,
    };
  }

  Future<List<String>> getArchetypes() => _getNames('archetypes');

  Future<List<GradeDefinition>> getGradeDefinitions() async {
    final database = await _appDatabase.database;
    final rows = await database.query(
      'grade_definitions',
      orderBy: 'position ASC',
    );

    return rows.map(GradeDefinitionModel.fromDatabase).toList();
  }

  Future<bool> containsArchetype(String name) =>
      _containsName('archetypes', name);

  Future<String> ensureAnimeTitle(String name) async {
    final normalizedName = name.trim();
    final existingTitle = await _findNameRow('anime_titles', normalizedName);
    if (existingTitle != null) {
      final existingName = existingTitle['name']! as String;
      if (existingName != normalizedName) {
        await _renameAnimeTitleCasing(
          id: existingTitle['id']! as String,
          oldName: existingName,
          newName: normalizedName,
        );
        return normalizedName;
      }

      return existingName;
    }

    await _addName('anime_titles', normalizedName);
    return normalizedName;
  }

  Future<String?> findAnimeTitle(String name) {
    return _findName('anime_titles', name);
  }

  Future<void> deleteUnusedAnimeTitles() async {
    final database = await _appDatabase.database;
    await database.rawDelete('''
      DELETE FROM anime_titles
      WHERE NOT EXISTS (
        SELECT 1
        FROM characters
        WHERE characters.source_title = anime_titles.name COLLATE NOCASE
      )
    ''');
  }

  Future<void> addArchetype(String name) => _addName('archetypes', name);

  Future<void> addGradeDefinition({
    required String name,
    required int maxValue,
  }) async {
    final database = await _appDatabase.database;
    final positionResult = await database.rawQuery(
      'SELECT COALESCE(MAX(position), 0) + 1 AS next_position '
      'FROM grade_definitions',
    );
    final nextPosition = positionResult.first['next_position']! as int;

    try {
      await database.insert('grade_definitions', {
        'id': 'grade_${DateTime.now().microsecondsSinceEpoch}',
        'name': name.trim(),
        'max_value': maxValue,
        'position': nextPosition,
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw StateError('${name.trim()} already exists.');
      }
      rethrow;
    }
  }

  Future<List<String>> _getNames(String table) async {
    final database = await _appDatabase.database;
    final rows = await database.query(
      table,
      columns: ['name'],
      orderBy: 'name COLLATE NOCASE ASC',
    );
    final names = rows.map((row) => row['name']! as String).toList();
    names.sort((a, b) => _normalizedSortKey(a).compareTo(_normalizedSortKey(b)));
    return names;
  }

  String _normalizedSortKey(String value) {
    return value.toLowerCase().replaceAll('ё', 'е');
  }

  Future<void> _addName(String table, String name) async {
    final database = await _appDatabase.database;
    final normalizedName = name.trim();

    try {
      await database.insert(table, {
        'id': '${table}_${DateTime.now().microsecondsSinceEpoch}',
        'name': normalizedName,
        'created_at': DateTime.now().toIso8601String(),
      });
    } on DatabaseException catch (error) {
      if (error.isUniqueConstraintError()) {
        throw StateError('$normalizedName already exists.');
      }
      rethrow;
    }
  }

  Future<bool> _containsName(String table, String name) async {
    return await _findName(table, name) != null;
  }

  Future<String?> _findName(String table, String name) async {
    final row = await _findNameRow(table, name);
    return row == null ? null : row['name']! as String;
  }

  Future<Map<String, Object?>?> _findNameRow(String table, String name) async {
    final database = await _appDatabase.database;
    final rows = await database.query(
      table,
      columns: ['id', 'name'],
      where: 'name = ? COLLATE NOCASE',
      whereArgs: [name.trim()],
      limit: 1,
    );
    return rows.isEmpty ? null : rows.first;
  }

  Future<void> _renameAnimeTitleCasing({
    required String id,
    required String oldName,
    required String newName,
  }) async {
    final database = await _appDatabase.database;

    await database.transaction((transaction) async {
      await transaction.update(
        'anime_titles',
        {'name': newName},
        where: 'id = ?',
        whereArgs: [id],
      );

      await transaction.update(
        'characters',
        {
          'source_title': newName,
          'updated_at': DateTime.now().toIso8601String(),
        },
        where: 'source_title = ? COLLATE NOCASE',
        whereArgs: [oldName],
      );
    });
  }
}
