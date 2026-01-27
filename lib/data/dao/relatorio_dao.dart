import '../../models/despesa_por_categoria.dart';
import '../../models/ponto_saldo_diario.dart';
import '../db/banco_local.dart';
import '../db/schema.dart';

class RelatorioDao {
  final BancoLocal _banco;
  RelatorioDao(this._banco);

  String _mesAno(int mes, int ano) =>
      '${ano.toString().padLeft(4, '0')}-${mes.toString().padLeft(2, '0')}';

  int _parseCor(dynamic corRaw) {
    // Seu app em outras partes salva cor como String (ex: "4283215696" ou "0xFF4CAF50")
    // e às vezes pode vir como int/num, então este parse é tolerante. [file:2]
    return switch (corRaw) {
      int v => v,
      num v => v.toInt(),
      String s => int.tryParse(s) ?? int.tryParse(s.replaceFirst('0x', ''), radix: 16) ?? 0xFF9E9E9E,
      _ => 0xFF9E9E9E,
    };
  }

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
  COALESCE(SUM(t.valor), 0) AS total
FROM ${Schema.tabelaTransacoes} t
JOIN ${Schema.tabelaCategorias} c ON c.id = t.categoriaId
WHERE t.tipo = ? AND strftime('%Y-%m', t.data) = ?
GROUP BY c.id, c.nome, c.cor
ORDER BY total DESC
''', [tipo, mesAno]);

    return rows.map((m) {
      final cor = _parseCor(m['categoriaCor']);
      return DespesaPorCategoria(
        categoriaId: (m['categoriaId'] as int),
        categoriaNome: (m['categoriaNome'] as String),
        categoriaCor: cor,
        total: ((m['total'] as num?) ?? 0).toDouble(),
      );
    }).toList();
  }

  /// Saldo acumulado por dia (receitas - despesas) no mês.
  /// (Útil para um gráfico de "saldo", mas NÃO serve para alternar entre "despesa/receita".) [file:2]
  Future<List<PontoSaldoDiario>> saldoDiarioAcumulado({
    required int mes,
    required int ano,
  }) async {
    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT
  strftime('%Y-%m-%d', data) AS dia,
  COALESCE(
    SUM(CASE WHEN tipo = 'receita' THEN valor ELSE 0 END) -
    SUM(CASE WHEN tipo = 'despesa' THEN valor ELSE 0 END),
  0) AS delta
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

  /// NOVO: Série diária por tipo ('despesa' ou 'receita').
  /// Use este método para a aba "Linha" alternar corretamente entre Despesas e Receitas. [file:2]
  ///
  /// Observação: eu retorno "acumulado" (soma cumulativa no mês), porque no seu print
  /// o gráfico parece ser de evolução acumulada no mês. Se você quiser "valor do dia",
  /// troque acumulado += totalDia por acumulado = totalDia. [file:2]
  Future<List<PontoSaldoDiario>> serieDiariaPorTipoAcumulada({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  }) async {
    final t = tipo.trim().toLowerCase();
    if (t != 'despesa' && t != 'receita') {
      throw ArgumentError("tipo inválido: $tipo (use 'despesa' ou 'receita')");
    }

    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT
  strftime('%Y-%m-%d', data) AS dia,
  COALESCE(SUM(valor), 0) AS total
FROM ${Schema.tabelaTransacoes}
WHERE tipo = ? AND strftime('%Y-%m', data) = ?
GROUP BY strftime('%Y-%m-%d', data)
ORDER BY dia ASC
''', [t, mesAno]);

    double acumulado = 0;
    final pontos = <PontoSaldoDiario>[];

    for (final r in rows) {
      final diaStr = r['dia'] as String?;
      if (diaStr == null) continue;

      final dia = DateTime.parse(diaStr);
      final totalDia = ((r['total'] as num?) ?? 0).toDouble();

      acumulado += totalDia;
      pontos.add(PontoSaldoDiario(dia: dia, saldoAcumulado: acumulado));
    }

    return pontos;
  }

  /// Opcional: mesma série, mas NÃO acumulada (valor de cada dia).
  /// Se você preferir linha “Dia a dia” ao invés de “acumulado”. [file:2]
  Future<List<PontoSaldoDiario>> serieDiariaPorTipo({
    required int mes,
    required int ano,
    required String tipo, // 'despesa' | 'receita'
  }) async {
    final t = tipo.trim().toLowerCase();
    if (t != 'despesa' && t != 'receita') {
      throw ArgumentError("tipo inválido: $tipo (use 'despesa' ou 'receita')");
    }

    final db = await _banco.database;
    final mesAno = _mesAno(mes, ano);

    final rows = await db.rawQuery('''
SELECT
  strftime('%Y-%m-%d', data) AS dia,
  COALESCE(SUM(valor), 0) AS total
FROM ${Schema.tabelaTransacoes}
WHERE tipo = ? AND strftime('%Y-%m', data) = ?
GROUP BY strftime('%Y-%m-%d', data)
ORDER BY dia ASC
''', [t, mesAno]);

    final pontos = <PontoSaldoDiario>[];

    for (final r in rows) {
      final diaStr = r['dia'] as String?;
      if (diaStr == null) continue;

      final dia = DateTime.parse(diaStr);
      final totalDia = ((r['total'] as num?) ?? 0).toDouble();

      pontos.add(PontoSaldoDiario(dia: dia, saldoAcumulado: totalDia));
    }

    return pontos;
  }
}
