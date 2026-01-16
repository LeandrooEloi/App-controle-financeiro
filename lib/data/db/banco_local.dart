import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import 'schema.dart';

class BancoLocal {
  BancoLocal._();
  static final BancoLocal instance = BancoLocal._();

  Database? _db;

  Future<Database> get database async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, Schema.dbName);

    return openDatabase(
      path,
      version: Schema.dbVersion,

      // MUITO IMPORTANTE: habilita FK/CASCADE no SQLite.
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },

      onCreate: (db, version) async {
        // MVP1
        await db.execute(Schema.createCategorias);
        await db.execute(Schema.createTransacoes);
        await db.execute(Schema.idxTransacaoData);
        await db.execute(Schema.idxTransacaoCategoria);
        await db.execute(Schema.idxTransacaoTipo);

        // MVP3
        await db.execute(Schema.createRecorrencias);
        await db.execute(Schema.idxRecorrenciaProxima);

        // MVP4
        await db.execute(Schema.createOrcamentos);
        await db.execute(Schema.idxOrcamentoMesAno);
      },

      onUpgrade: (db, oldVersion, newVersion) async {
        // v1 -> v2 (MVP3)
        if (oldVersion < 2) {
          await db.execute(Schema.createRecorrencias);
          await db.execute(Schema.idxRecorrenciaProxima);
        }

        // v2 -> v3 (MVP4)
        if (oldVersion < 3) {
          await db.execute(Schema.createOrcamentos);
          await db.execute(Schema.idxOrcamentoMesAno);
        }

        // v3 -> v4 (MVP4.1: categorias.ehFixa)
        if (oldVersion < 4) {
          await db.execute('''
ALTER TABLE ${Schema.tabelaCategorias}
ADD COLUMN ${Schema.colCategoriaEhFixa} INTEGER NOT NULL DEFAULT 0;
''');
        }
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  /// Útil para debug quando mudar schema/migração.
  Future<void> apagarBanco() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, Schema.dbName);
    await close();
    await deleteDatabase(path);
  }
}
