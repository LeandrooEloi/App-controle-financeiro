import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/formatacao_servico.dart';
import '../../viewmodels/exportacao_viewmodel.dart';

class ExportacaoView extends StatelessWidget {
  const ExportacaoView({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ExportacaoViewModel>(
      builder: (context, vm, _) {
        return Scaffold(
          appBar: AppBar(title: const Text('Exportar')),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        title: const Text('Data inicial'),
                        subtitle: Text(FormatacaoServico.data(vm.inicio)),
                        trailing: const Icon(Icons.date_range),
                        onTap: () => _pickDate(
                          context,
                          initial: vm.inicio,
                          onPicked: vm.setInicio,
                        ),
                      ),
                      const Divider(height: 0),
                      ListTile(
                        title: const Text('Data final'),
                        subtitle: Text(FormatacaoServico.data(vm.fim)),
                        trailing: const Icon(Icons.date_range),
                        onTap: () => _pickDate(
                          context,
                          initial: vm.fim,
                          onPicked: vm.setFim,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                if (vm.estado == EstadoExportacao.carregando)
                  const Padding(
                    padding: EdgeInsets.all(16),
                    child: CircularProgressIndicator(),
                  ),

                if (vm.estado == EstadoExportacao.erro)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.red.shade50,
                      border: Border.all(color: Colors.red.shade200),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      vm.erro ?? 'Erro desconhecido',
                      style: const TextStyle(color: Colors.red),
                    ),
                  ),

                if (vm.estado == EstadoExportacao.sucesso)
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.green.shade50,
                      border: Border.all(color: Colors.green.shade200),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Text(
                      'Arquivo gerado e pronto para compartilhar.',
                      style: TextStyle(color: Colors.green),
                    ),
                  ),

                const Spacer(),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: vm.estado == EstadoExportacao.carregando
                        ? null
                        : vm.exportarCsv,
                    icon: const Icon(Icons.table_view),
                    label: const Text('Exportar CSV'),
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: vm.estado == EstadoExportacao.carregando
                        ? null
                        : vm.exportarPdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Exportar PDF'),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _pickDate(
      BuildContext context, {
        required DateTime initial,
        required void Function(DateTime) onPicked,
      }) async {
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) onPicked(d);
  }
}
