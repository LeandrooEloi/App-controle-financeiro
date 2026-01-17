import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../models/transacao.dart';
import '../repositories/transacao_repositorio.dart';
import '../services/exportacao_csv_servico.dart';
import '../services/exportacao_pdf_servico.dart';

enum EstadoExportacao { inicial, carregando, sucesso, erro }

class ExportacaoViewModel extends ChangeNotifier {
  final TransacaoRepositorio transacaoRepositorio;
  final ExportacaoCsvServico csvServico;
  final ExportacaoPdfServico pdfServico;

  EstadoExportacao estado = EstadoExportacao.inicial;
  String? erro;

  DateTime inicio = DateTime(DateTime.now().year, DateTime.now().month, 1);
  DateTime fim = DateTime.now();

  ExportacaoViewModel({
    required this.transacaoRepositorio,
    required this.csvServico,
    required this.pdfServico,
  });

  void setInicio(DateTime d) {
    inicio = d;
    notifyListeners();
  }

  void setFim(DateTime d) {
    fim = d;
    notifyListeners();
  }

  Future<void> exportarCsv() async {
    await _executarExportacaoCsvPdf(tipo: 'csv');
  }

  Future<void> exportarPdf() async {
    await _executarExportacaoCsvPdf(tipo: 'pdf');
  }

  Future<void> _executarExportacaoCsvPdf({required String tipo}) async {
    try {
      if (fim.isBefore(inicio)) {
        throw ArgumentError('Data final não pode ser anterior à data inicial.');
      }

      estado = EstadoExportacao.carregando;
      erro = null;
      notifyListeners();

      final transacoes = await transacaoRepositorio.listarPorPeriodo(
        inicio: inicio,
        fim: fim,
      );

      final dir = await getApplicationDocumentsDirectory();
      final ts = DateTime.now().millisecondsSinceEpoch;

      if (tipo == 'csv') {
        final csv = csvServico.gerarCsv(transacoes);
        final path = '${dir.path}/relatorio_financeiro_$ts.csv';
        final file = File(path);
        await file.writeAsString(csv, flush: true);

        await Share.shareXFiles(
          [XFile(path, mimeType: 'text/csv')],
          text: 'Relatório financeiro (CSV)',
        );
      } else {
        final bytes = await pdfServico.gerarPdf(
          nomeUsuario: 'Usuário',
          inicio: inicio,
          fim: fim,
          transacoes: transacoes,
        );

        final path = '${dir.path}/relatorio_financeiro_$ts.pdf';
        final file = File(path);
        await file.writeAsBytes(bytes, flush: true);

        await Share.shareXFiles(
          [XFile(path, mimeType: 'application/pdf')],
          text: 'Relatório financeiro (PDF)',
        );
      }

      estado = EstadoExportacao.sucesso;
      notifyListeners();
    } catch (e) {
      estado = EstadoExportacao.erro;
      erro = e.toString();
      notifyListeners();
    }
  }

  void reset() {
    estado = EstadoExportacao.inicial;
    erro = null;
    notifyListeners();
  }
}
