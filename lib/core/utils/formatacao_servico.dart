import 'package:intl/intl.dart';

class FormatacaoServico {
  static final _moeda = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  static String moeda(num valor) => _moeda.format(valor);

  static String dataCurta(DateTime data) => DateFormat('dd/MM/yyyy').format(data);

  static String mesAno(DateTime data) => DateFormat('yyyy-MM').format(data);

  static DateTime parseIso(String iso) => DateTime.parse(iso);
}
