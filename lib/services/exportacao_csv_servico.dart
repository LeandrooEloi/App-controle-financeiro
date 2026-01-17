import 'package:csv/csv.dart';

import '../models/transacao.dart';
import 'formatacao_servico.dart';

class ExportacaoCsvServico {
  /// Gera CSV compatível com Excel (pt-BR):
  /// - BOM UTF-8 no início (evita caracteres quebrados)
  /// - Separador ';' (evita conflito com decimal ',')
  String gerarCsv(List<TransacaoComCategoria> transacoes) {
    final rows = <List<String>>[
      ['Data', 'Descrição', 'Categoria', 'Tipo', 'Valor'],
    ];

    for (final t in transacoes) {
      rows.add([
        FormatacaoServico.data(t.data),
        (t.descricao ?? '').trim(),
        (t.nomeCategoria ?? 'Sem categoria').trim(),
        t.tipo == 'receita' ? 'Receita' : 'Despesa',
        // Deixa com vírgula no decimal (pt-BR)
        t.valor.toStringAsFixed(2).replaceAll('.', ','),
      ]);
    }

    final csv = const ListToCsvConverter(
      fieldDelimiter: ';',
      textDelimiter: '"',
      eol: '\r\n',
    ).convert(rows);

    // BOM UTF-8 para o Excel reconhecer UTF-8 (acentos etc.)
    return '\uFEFF$csv';
  }
}
