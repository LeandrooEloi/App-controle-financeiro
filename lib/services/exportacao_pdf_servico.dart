import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/transacao.dart';
import 'formatacao_servico.dart';

class ExportacaoPdfServico {
  // ✅ PdfColor aqui deve ser 0..1, então usamos fromInt (0xAARRGGBB)
  static const PdfColor corPrimaria = PdfColor.fromInt(0xFF2196F3); // #2196F3
  static const PdfColor corSucesso = PdfColor.fromInt(0xFF4CAF50); // #4CAF50
  static const PdfColor corErro = PdfColor.fromInt(0xFFF44336); // #F44336
  static const PdfColor corFundo = PdfColor.fromInt(0xFFF5F5F5); // #F5F5F5
  static const PdfColor corTexto = PdfColor.fromInt(0xFF212121); // #212121
  static const PdfColor corTextoSecundario = PdfColor.fromInt(0xFF757575); // #757575
  static const PdfColor corBorda = PdfColor.fromInt(0xFFE0E0E0); // #E0E0E0
  static const PdfColor corAviso = PdfColor.fromInt(0xFFFF9800); // #FF9800

  Future<Uint8List> gerarPdf({
    required String nomeUsuario,
    required DateTime inicio,
    required DateTime fim,
    required List<TransacaoComCategoria> transacoes,
  }) async {
    final receitas = transacoes
        .where((t) => t.tipo == 'receita')
        .fold<double>(0, (s, t) => s + t.valor);

    final despesas = transacoes
        .where((t) => t.tipo == 'despesa')
        .fold<double>(0, (s, t) => s + t.valor);

    final saldo = receitas - despesas;

    final doc = pw.Document();

    doc.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.fromLTRB(28, 32, 28, 28),
        footer: _construirRodape(),
        build: (context) => [
          _construirCabecalho(nomeUsuario, inicio, fim),
          pw.SizedBox(height: 24),
          _construirResumo(receitas, despesas, saldo),
          pw.SizedBox(height: 28),
          _construirTabelaTransacoes(transacoes),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _construirCabecalho(
      String nomeUsuario,
      DateTime inicio,
      DateTime fim,
      ) {
    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'RELATÓRIO FINANCEIRO',
                  style: pw.TextStyle(
                    fontSize: 24,
                    fontWeight: pw.FontWeight.bold,
                    color: corTexto,
                  ),
                ),
                pw.SizedBox(height: 4),
                pw.Container(height: 3, width: 64, color: corPrimaria),
              ],
            ),
            pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.end,
              children: [
                pw.Text(
                  'Período',
                  style: pw.TextStyle(fontSize: 9, color: corTextoSecundario),
                ),
                pw.SizedBox(height: 2),
                pw.Text(
                  '${FormatacaoServico.data(inicio)} a ${FormatacaoServico.data(fim)}',
                  style: pw.TextStyle(
                    fontSize: 11,
                    fontWeight: pw.FontWeight.bold,
                    color: corTexto,
                  ),
                ),
              ],
            ),
          ],
        ),
        pw.SizedBox(height: 14),
        pw.Row(
          children: [
            pw.Text(
              'Usuário: ',
              style: pw.TextStyle(fontSize: 10, color: corTextoSecundario),
            ),
            pw.Text(
              nomeUsuario,
              style: pw.TextStyle(
                fontSize: 10,
                fontWeight: pw.FontWeight.bold,
                color: corTexto,
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        pw.Container(height: 1, color: corBorda),
      ],
    );
  }

  pw.Widget _construirResumo(double receitas, double despesas, double saldo) {
    final double percentualDespesas =
    receitas > 0 ? (despesas / receitas) * 100.0 : 0.0;

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'RESUMO FINANCEIRO',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: corTexto,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.Row(
          children: [
            pw.Expanded(
              child: _construirCardResumo(
                titulo: 'Receitas',
                valor: FormatacaoServico.moeda(receitas),
                cor: corSucesso,
                icone: '+', // ✅ ASCII ok
              ),
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: _construirCardResumo(
                titulo: 'Despesas',
                valor: FormatacaoServico.moeda(despesas),
                cor: corErro,
                icone: '-', // ✅ trocado de “−” para "-"
              ),
            ),
            pw.SizedBox(width: 12),
            pw.Expanded(
              child: _construirCardResumo(
                titulo: 'Saldo',
                valor: FormatacaoServico.moeda(saldo),
                cor: saldo >= 0 ? corSucesso : corErro,
                icone: saldo >= 0 ? 'OK' : '!', // ✅ trocado de “✓” para "OK"
              ),
            ),
          ],
        ),
        pw.SizedBox(height: 12),
        _construirBarraTaxaDespesas(percentualDespesas),
      ],
    );
  }

  pw.Widget _construirCardResumo({
    required String titulo,
    required String valor,
    required PdfColor cor,
    required String icone,
  }) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: corBorda, width: 1),
        borderRadius: pw.BorderRadius.circular(8),
        color: PdfColors.white,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                titulo,
                style: pw.TextStyle(fontSize: 9, color: corTextoSecundario),
              ),
              pw.Container(
                width: 24,
                height: 24,
                decoration: pw.BoxDecoration(
                  color: cor,
                  borderRadius: pw.BorderRadius.circular(4),
                ),
                child: pw.Center(
                  child: pw.Text(
                    icone,
                    style: pw.TextStyle(
                      fontSize: 11,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 8),
          pw.Text(
            valor,
            style: pw.TextStyle(
              fontSize: 13,
              fontWeight: pw.FontWeight.bold,
              color: cor,
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _construirBarraTaxaDespesas(double percentualDespesas) {
    final PdfColor corBarra = percentualDespesas > 80
        ? corErro
        : percentualDespesas > 50
        ? corAviso
        : corSucesso;

    const double larguraBase = 250.0;
    final double p = percentualDespesas.clamp(0.0, 100.0).toDouble();
    final double larguraPreenchida = (p / 100.0) * larguraBase;

    return pw.Container(
      padding: const pw.EdgeInsets.all(12),
      decoration: pw.BoxDecoration(
        border: pw.Border.all(color: corBorda, width: 1),
        borderRadius: pw.BorderRadius.circular(6),
        color: corFundo,
      ),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Row(
            mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
            children: [
              pw.Text(
                'Taxa de despesa',
                style: pw.TextStyle(fontSize: 9, color: corTextoSecundario),
              ),
              pw.Text(
                '${percentualDespesas.toStringAsFixed(1)}%',
                style: pw.TextStyle(
                  fontSize: 9,
                  fontWeight: pw.FontWeight.bold,
                  color: corTexto,
                ),
              ),
            ],
          ),
          pw.SizedBox(height: 6),
          pw.Container(
            height: 8,
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: corBorda, width: 0.5),
              borderRadius: pw.BorderRadius.circular(4),
              color: PdfColors.white,
            ),
            child: pw.Stack(
              children: [
                pw.Container(
                  height: 8,
                  width: larguraPreenchida,
                  decoration: pw.BoxDecoration(
                    color: corBarra,
                    borderRadius: pw.BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  pw.Widget _construirTabelaTransacoes(List<TransacaoComCategoria> transacoes) {
    if (transacoes.isEmpty) {
      return pw.Container(
        padding: const pw.EdgeInsets.symmetric(vertical: 24),
        alignment: pw.Alignment.center,
        child: pw.Text(
          'Nenhuma transação encontrada neste período',
          style: pw.TextStyle(
            fontSize: 11,
            color: corTextoSecundario,
            fontStyle: pw.FontStyle.italic,
          ),
        ),
      );
    }

    final dados = transacoes.map((t) {
      final bool ehReceita = t.tipo == 'receita';
      final String prefixo = ehReceita ? '+' : '-'; // ✅ "-" ASCII

      final String descricao = (t.descricao ?? '').trim();
      final String categoria = (t.nomeCategoria ?? 'Sem categoria').trim();

      return [
        FormatacaoServico.data(t.data),
        descricao.isNotEmpty ? descricao : '—',
        categoria.isNotEmpty ? categoria : 'Sem categoria',
        ehReceita ? 'Receita' : 'Despesa',
        '$prefixo${FormatacaoServico.moeda(t.valor)}',
      ];
    }).toList();

    return pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        pw.Text(
          'TRANSAÇÕES',
          style: pw.TextStyle(
            fontSize: 13,
            fontWeight: pw.FontWeight.bold,
            color: corTexto,
          ),
        ),
        pw.SizedBox(height: 12),
        pw.TableHelper.fromTextArray(
          headers: const ['Data', 'Descrição', 'Categoria', 'Tipo', 'Valor'],
          data: dados,
          headerDecoration: pw.BoxDecoration(
            color: corPrimaria,
            borderRadius: pw.BorderRadius.circular(4),
          ),
          headerHeight: 32,
          headerStyle: pw.TextStyle(
            fontSize: 10,
            fontWeight: pw.FontWeight.bold,
            color: PdfColors.white,
          ),
          cellHeight: 28,
          cellStyle: pw.TextStyle(fontSize: 9, color: corTexto),
          cellPadding:
          const pw.EdgeInsets.symmetric(horizontal: 8, vertical: 6),

          // ✅ Linhas alternadas [web:49]
          oddRowDecoration: pw.BoxDecoration(color: corFundo),

          columnWidths: {
            0: const pw.FlexColumnWidth(1.0),
            1: const pw.FlexColumnWidth(2.1),
            2: const pw.FlexColumnWidth(1.4),
            3: const pw.FlexColumnWidth(1.0),
            4: const pw.FlexColumnWidth(1.2),
          },
          border: pw.TableBorder(
            top: pw.BorderSide(color: corBorda, width: 0.5),
            bottom: pw.BorderSide(color: corBorda, width: 0.5),
            left: pw.BorderSide(color: corBorda, width: 0.5),
            right: pw.BorderSide(color: corBorda, width: 0.5),
            horizontalInside: pw.BorderSide(color: corFundo, width: 0.6),
            verticalInside: pw.BorderSide(color: corFundo, width: 0.6),
          ),
        ),
      ],
    );
  }

  pw.Widget Function(pw.Context) _construirRodape() {
    return (pw.Context context) {
      return pw.Container(
        padding: const pw.EdgeInsets.only(top: 14),
        decoration: pw.BoxDecoration(
          border: pw.Border(
            top: pw.BorderSide(color: corBorda, width: 1),
          ),
        ),
        child: pw.Row(
          mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
          children: [
            pw.Text(
              'Relatório Financeiro - DindinUp',
              style: pw.TextStyle(fontSize: 8, color: corTextoSecundario),
            ),
            pw.Text(
              'Gerado em ${FormatacaoServico.dataHora(DateTime.now())} | Página ${context.pageNumber}',
              style: pw.TextStyle(fontSize: 8, color: corTextoSecundario),
            ),
          ],
        ),
      );
    };
  }
}
