import '../../models/despesa_por_categoria.dart';
import '../../models/ponto_saldo_diario.dart';
import '../db/banco_local.dart';
import '../db/schema.dart';

class RelatorioDao {
  final BancoLocal _banco;
  RelatorioDao(this._banco);

  String _mesAno(int mes, int ano) =>
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}';

  /// Soma por categoria para o mês/ano filtrando por tipo ('despesa' | 'receita').
  Future<List<DespesaPorCategoria>> porCategoria({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT 
  c.id AS categoriaId,
  c.nome AS categoriaNome,
  c.cor AS categoriaCor,
  SUM(t.valor) AS total
FROM ${Schema.tabelaTransacoes} t
JOIN ${Schema.tabelaCategorias} c ON c.id = t.categoriaId
WHERE t.tipo = ? AND strftime('%Y-%m', t.data) = ?
GROUP BY c.id, c.nome, c.cor
ORDER BY total DESC
''', [tipo, mesAno]);

    return rows.map((m) {
      final corRaw = m['categoriaCor'];

      // Se você salva cor como String (ex: "0xFF4CAF50") ou como int,
      // este parse deixa robusto para os 2 casos.
      final int cor = switch (corRaw) {
        int v => v,
        String s => int.tryParse(s) ?? int.parse(s.replaceFirst('0x', ''), radix: 16),
        _ => 0xFF9E9E9E, // fallback cinza
      };

      return DespesaPorCategoria(
        categoriaId: (m['categoriaId'] as int),
        categoriaNome: (m['categoriaNome'] as String),
        categoriaCor: cor,
        total: ((m['total'] as num?) ?? 0).toDouble(),
      );
    }).toList();
  }

  /// Saldo acumulado por dia (receitas - despesas) no mês.
  Future<List<PontoSaldoDiario>> saldoDiarioAcumulado({
    required int mes,
    required int ano,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT
  strftime('%Y-%m-%d', data) AS dia,
  SUM(CASE WHEN tipo = 'receita' THEN valor ELSE 0 END) -
  SUM(CASE WHEN tipo = 'despesa' THEN valor ELSE 0 END) AS delta
FROM ${Schema.tabelaTransacoes}
WHERE strftime('%Y-%m', data) = ?
GROUP BY strftime('%Y-%m-%d', data)
ORDER BY dia ASC
''', [mesAno]);

    double acumulado = 0;
    final pontos = <PontoSaldoDiario>[];

    for (final r in rows) {
      final diaStr = r['dia'] as String?;
      if (diaStr == null) continue;

      final dia = DateTime.parse(diaStr);
      final delta = ((r['delta'] as num?) ?? 0).toDouble();

      acumulado += delta;
      pontos.add(PontoSaldoDiario(dia: dia, saldoAcumulado: acumulado));
    }

    return pontos;
  }
}
