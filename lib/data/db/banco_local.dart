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
      onConfigure: (db) async {
        // FK/CASCADE
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        // v1 (MVP1)
        await db.execute(Schema.createCategorias);
        await db.execute(Schema.createTransacoes);
        await db.execute(Schema.idxTransacaoData);
        await db.execute(Schema.idxTransacaoCategoria);
        await db.execute(Schema.idxTransacaoTipo);

        // v2 (MVP3)
        await db.execute(Schema.createRecorrencias);
        await db.execute(Schema.idxRecorrenciaProxima);

        // v3 (MVP4)
        await db.execute(Schema.createOrcamentos);
        await db.execute(Schema.idxOrcamentoMesAno);

        // v5 (MVP4.2 - Metas)
        await db.execute(Schema.createMetas);
        await db.execute(Schema.idxMetaAtivaData);

        // Obs: ehFixa já entra no CREATE TABLE de categorias (Schema.createCategorias).
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        // Rodar upgrades de forma incremental e segura.
        // Dica: envolver em transaction melhora consistência. [file:57]
        await db.transaction((txn) async {
          // v1 -> v2 (MVP3)
          if (oldVersion < 2) {
            await txn.execute(Schema.createRecorrencias);
            await txn.execute(Schema.idxRecorrenciaProxima);
          }

          // v2 -> v3 (MVP4)
          if (oldVersion < 3) {
            await txn.execute(Schema.createOrcamentos);
            await txn.execute(Schema.idxOrcamentoMesAno);
          }

          // v3 -> v4 (MVP4.1: categorias.ehFixa)
          if (oldVersion < 4) {
            await txn.execute(Schema.alterAddEhFixa());
          }

          // v4 -> v5 (MVP4.2: metas)
          if (oldVersion < 5) {
            await txn.execute(Schema.createMetas);
            await txn.execute(Schema.idxMetaAtivaData);
          }

          // Reforço: índices com IF NOT EXISTS (não falha se já existir).
          await txn.execute(Schema.idxTransacaoData);
          await txn.execute(Schema.idxTransacaoCategoria);
          await txn.execute(Schema.idxTransacaoTipo);
          await txn.execute(Schema.idxRecorrenciaProxima);
          await txn.execute(Schema.idxOrcamentoMesAno);
          await txn.execute(Schema.idxMetaAtivaData);
        });
      },
    );
  }

  Future<void> close() async {
    await _db?.close();
    _db = null;
  }

  Future<void> apagarBanco() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, Schema.dbName);
    await close();
    await deleteDatabase(path);
  }
}
