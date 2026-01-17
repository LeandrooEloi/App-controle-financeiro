import 'package:intl/intl.dart';

class FormatacaoServico {
  static String data(DateTime d) => DateFormat('dd/MM/yyyy').format(d);

  static String dataHora(DateTime d) => DateFormat('dd/MM/yyyy HH:mm').format(d);

  static String moeda(double v) =>
      NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(v);
}
