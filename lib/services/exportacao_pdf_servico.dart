import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/transacao.dart';
import 'formatacao_servico.dart';

class ExportacaoPdfServico {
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
        margin: const pw.EdgeInsets.all(24),
        footer: (context) => pw.Align(
          alignment: pw.Alignment.centerRight,
          child: pw.Text(
            'Gerado em ${FormatacaoServico.dataHora(DateTime.now())}',
            style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
          ),
        ),
        build: (context) => [
          pw.Text(
            'Relatório Financeiro',
            style: pw.TextStyle(fontSize: 22, fontWeight: pw.FontWeight.bold),
          ),
          pw.SizedBox(height: 6),
          pw.Text('Usuário: $nomeUsuario', style: const pw.TextStyle(fontSize: 11)),
          pw.Text(
            'Período: ${FormatacaoServico.data(inicio)} até ${FormatacaoServico.data(fim)}',
            style: const pw.TextStyle(fontSize: 11),
          ),
          pw.SizedBox(height: 12),
          pw.Divider(),

          pw.SizedBox(height: 8),
          pw.Text('Resumo', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),

          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey300),
              borderRadius: pw.BorderRadius.circular(6),
            ),
            child: pw.Column(
              children: [
                _linhaResumo('Receitas', FormatacaoServico.moeda(receitas), PdfColors.green700),
                _linhaResumo('Despesas', FormatacaoServico.moeda(despesas), PdfColors.red700),
                pw.Divider(),
                _linhaResumo(
                  'Saldo',
                  FormatacaoServico.moeda(saldo),
                  saldo >= 0 ? PdfColors.green800 : PdfColors.red800,
                  bold: true,
                ),
              ],
            ),
          ),

          pw.SizedBox(height: 16),
          pw.Text('Transações', style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 8),

          pw.TableHelper.fromTextArray(
            headers: const ['Data', 'Descrição', 'Categoria', 'Tipo', 'Valor'],
            headerDecoration: const pw.BoxDecoration(color: PdfColors.grey800),
            headerStyle: const pw.TextStyle(color: PdfColors.white, fontSize: 10),
            cellStyle: const pw.TextStyle(fontSize: 9),
            cellPadding: const pw.EdgeInsets.symmetric(horizontal: 6, vertical: 4),
            border: pw.TableBorder.all(color: PdfColors.grey300, width: 0.5),
            data: transacoes.map((t) {
              return [
                FormatacaoServico.data(t.data),
                (t.descricao ?? '').trim(),
                (t.nomeCategoria ?? 'Sem categoria').trim(),
                t.tipo == 'receita' ? 'Receita' : 'Despesa',
                FormatacaoServico.moeda(t.valor),
              ];
            }).toList(),
          ),
        ],
      ),
    );

    return doc.save();
  }

  pw.Widget _linhaResumo(String label, String valor, PdfColor cor, {bool bold = false}) {
    return pw.Row(
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold)),
        pw.Text(
          valor,
          style: pw.TextStyle(
            color: cor,
            fontWeight: bold ? pw.FontWeight.bold : pw.FontWeight.normal,
          ),
        ),
      ],
    );
  }
}
