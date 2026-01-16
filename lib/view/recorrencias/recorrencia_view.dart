import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/recorrencia_viewmodel.dart';
import 'recorrencia_form_view.dart';

class RecorrenciaView extends StatefulWidget {
  const RecorrenciaView({super.key});

  @override
  State<RecorrenciaView> createState() => _RecorrenciaViewState();
}

class _RecorrenciaViewState extends State<RecorrenciaView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RecorrenciaViewModel>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecorrenciaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Recorrências'),
        actions: [
          IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const RecorrenciaFormView()),
          );
        },
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: const [
                ButtonSegment(value: true, label: Text('Ativas')),
                ButtonSegment(value: false, label: Text('Inativas')),
              ],
              selected: {vm.filtroAtivas},
              onSelectionChanged: (s) {
                if (s.isEmpty) return;
                vm.setFiltroAtivas(s.first);
              },
            ),
          ),
          Expanded(
            child: Builder(
              builder: (_) {
                if (vm.estado == EstadoUi.carregando) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (vm.estado == EstadoUi.erro) {
                  return Center(child: Text(vm.erro ?? 'Erro'));
                }
                if (vm.estado == EstadoUi.vazio) {
                  return const Center(child: Text('Nenhuma recorrência.'));
                }

                return ListView.separated(
                  itemCount: vm.recorrencias.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final r = vm.recorrencias[i];
                    return ListTile(
                      title: Text(r.descricao ?? '(Sem descrição)'),
                      subtitle: Text('${r.regra} • Próx: ${FormatacaoServico.dataCurta(r.proximaExecucao)}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Switch(
                            value: r.ativa,
                            onChanged: (v) => vm.toggleAtiva(r, v),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => vm.excluir(r.id!),
                          ),
                        ],
                      ),
                      onTap: () async {
                        await Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => RecorrenciaFormView(edicao: r)),
                        );
                      },
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
