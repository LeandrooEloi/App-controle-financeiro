import 'package:sqflite/sqflite.dart';

import '../data/dao/recorrencia_dao.dart';
import '../data/db/banco_local.dart';
import '../data/db/schema.dart';
import '../models/recorrencia.dart';
import '../models/transacao.dart';

class RecorrenciaServico {
  final BancoLocal _banco;
  final RecorrenciaDao _recorrenciaDao;

  RecorrenciaServico(this._banco, this._recorrenciaDao);

  /// Gera transações para recorrências vencidas e atualiza a próxima execução.
  ///
  /// Importante: tudo que for acesso ao banco dentro de `transaction` deve usar
  /// o `txn` (inclusive SELECT), para evitar "database has been locked". [file:1]
  Future<void> gerarTransacoesPendentes() async {
    final db = await _banco.database;

    final hoje = _normalizarData(DateTime.now());

    await db.transaction((txn) async {
      // SELECT via txn (evita lock)
      final vencidas = await _recorrenciaDao.vencidasAteNaTransacao(txn, hoje);

      for (final r in vencidas) {
        var proxima = _normalizarData(r.proximaExecucao);

        // Pode gerar várias transações se o app ficou tempo sem abrir.
        while (!proxima.isAfter(hoje)) {
          // Respeita dataFim (se tiver)
          if (r.dataFim != null) {
            final fim = _normalizarData(r.dataFim!);
            if (proxima.isAfter(fim)) break;
          }

          final t = Transacao(
            id: null,
            tipo: r.tipo,
            valor: r.valor,
            data: proxima,
            categoriaId: r.categoriaId,
            descricao: r.descricao,
            formaPagamento: null,
            observacoes: null,
            dataCriacao: DateTime.now(),
          );

          await txn.insert(
            Schema.tabelaTransacoes,
            t.toMap()..remove('id'),
            conflictAlgorithm: ConflictAlgorithm.abort,
          );

          proxima = _calcularProximaData(
            atual: proxima,
            regra: r.regra,
            diasIntervalo: r.diasIntervalo,
          );
        }

        // Atualiza recorrência e opcionalmente desativa se passou do fim
        final Recorrencia atualizada;

        if (r.dataFim != null) {
          final fim = _normalizarData(r.dataFim!);
          if (proxima.isAfter(fim)) {
            atualizada = r.copyWith(
              ativa: false,
              proximaExecucao: proxima,
            );
          } else {
            atualizada = r.copyWith(proximaExecucao: proxima);
          }
        } else {
          atualizada = r.copyWith(proximaExecucao: proxima);
        }

        await _recorrenciaDao.atualizarNaTransacao(txn, atualizada);
      }
    });
  }

  DateTime _normalizarData(DateTime d) => DateTime(d.year, d.month, d.day);

  DateTime _calcularProximaData({
    required DateTime atual,
    required String regra,
    required int? diasIntervalo,
  }) {
    switch (regra) {
      case 'semanal':
        return atual.add(const Duration(days: 7));

      case 'quinzenal':
        return atual.add(const Duration(days: 15));

      case 'personalizado':
        final dias = diasIntervalo ?? 0;
        return atual.add(Duration(days: dias <= 0 ? 1 : dias));

      case 'mensal':
      default:
      // Mantém o mesmo "dia do mês" (o construtor do DateTime faz overflow
      // automaticamente se o dia não existir no mês destino).
        return DateTime(atual.year, atual.month + 1, atual.day);
    }
  }
}
