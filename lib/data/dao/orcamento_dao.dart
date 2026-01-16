import 'package:sqflite/sqflite.dart';

import '../../models/orcamento.dart';
import '../../models/orcamento_com_gasto.dart';
import '../db/banco_local.dart';
import '../db/schema.dart';

class OrcamentoDao {
  final BancoLocal _banco;
  OrcamentoDao(this._banco);

  String _mesAno(int mes, int ano) =>
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}';

  /// Upsert pelo UNIQUE(categoriaId, mesano).
  /// Se já existir, substitui.
  Future<int> upsert({
    required int categoriaId,
    required int mes,
    required int ano,
    required double valorLimite,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final o = Orcamento(
      id: null,
      categoriaId: categoriaId,
      mesAno: mesAno,
      valorLimite: valorLimite,
      dataCriacao: DateTime.now(),
    );

    return db.insert(
      Schema.tabelaOrcamentos,
      o.toMap()..remove('id'),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> deletarPorCategoriaEMes({
    required int categoriaId,
    required int mes,
    required int ano,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    return db.delete(
      Schema.tabelaOrcamentos,
      where: 'categoriaId = ? AND mesano = ?',
      whereArgs: [categoriaId, mesAno],
    );
  }

  Future<Orcamento?> buscarPorCategoriaEMes({
    required int categoriaId,
    required int mes,
    required int ano,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.query(
      Schema.tabelaOrcamentos,
      where: 'categoriaId = ? AND mesano = ?',
      whereArgs: [categoriaId, mesAno],
      limit: 1,
    );

    if (rows.isEmpty) return null;
    return Orcamento.fromMap(rows.first);
  }

  /// Lista orçamento vs gasto (despesas) do mês por categoria.
  ///
  /// Regras:
  /// - Só categorias ativas
  /// - Só categorias variáveis (ehFixa = 0)
  /// - Só categorias que permitem despesa (despesa/ambos)
  /// - `limite` vem do orçamento do mês (0 se não existir)
  /// - `gasto` é a soma de transações do mês com tipo='despesa'
  Future<List<OrcamentoComGasto>> listarComGasto({
    required int mes,
    required int ano,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT
  c.id AS categoriaId,
  c.nome AS categoriaNome,
  c.cor AS categoriaCor,
  COALESCE(o.valorlimite, 0) AS limite,
  COALESCE(SUM(t.valor), 0) AS gasto
FROM ${Schema.tabelaCategorias} c
LEFT JOIN ${Schema.tabelaOrcamentos} o
  ON o.categoriaId = c.id AND o.mesano = ?
LEFT JOIN ${Schema.tabelaTransacoes} t
  ON t.categoriaId = c.id
  AND t.tipo = 'despesa'
  AND strftime('%Y-%m', t.data) = ?
WHERE c.ativa = 1
  AND c.${Schema.colCategoriaEhFixa} = 0
  AND (c.tipoPermitido = 'despesa' OR c.tipoPermitido = 'ambos')
GROUP BY c.id, c.nome, c.cor, o.valorlimite
ORDER BY gasto DESC, c.nome ASC
''', [mesAno, mesAno]);

    return rows.map((m) {
      // No seu schema, "cor" é TEXT e você salva cor.toString().
      // Mesmo assim, este parse é tolerante se algum dia virar int.
      final corRaw = m['categoriaCor'];
      final int cor = switch (corRaw) {
        int v => v,
        num v => v.toInt(),
        String s => int.tryParse(s) ?? 0xFF9E9E9E,
        _ => 0xFF9E9E9E,
      };

      return OrcamentoComGasto(
        categoriaId: (m['categoriaId'] as int),
        categoriaNome: (m['categoriaNome'] as String),
        categoriaCor: cor,
        limite: ((m['limite'] as num?) ?? 0).toDouble(),
        gasto: ((m['gasto'] as num?) ?? 0).toDouble(),
      );
    }).toList();
  }
}
