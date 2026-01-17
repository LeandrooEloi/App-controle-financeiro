import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/meta_viewmodel.dart';
import 'meta_form_view.dart';

class MetaView extends StatefulWidget {
  const MetaView({super.key});

  @override
  State<MetaView> createState() => _MetaViewState();
}

class _MetaViewState extends State<MetaView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MetaViewModel>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Metas'),
        actions: [
          IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh)),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          final ok = await Navigator.push<bool>(
            context,
            MaterialPageRoute(builder: (_) => const MetaFormView()),
          );
          if (ok == true && mounted) await vm.carregar();
        },
        child: const Icon(Icons.add),
      ),
      body: Builder(
        builder: (_) {
          if (vm.estado == EstadoUi.carregando) {
            return const Center(child: CircularProgressIndicator());
          }
          if (vm.estado == EstadoUi.erro) {
            return Center(child: Text(vm.erro ?? 'Erro'));
          }
          if (vm.estado == EstadoUi.vazio) {
            return const Center(child: Text('Nenhuma meta ativa.'));
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: vm.metas.length,
            separatorBuilder: (_, __) => const Divider(height: 16),
            itemBuilder: (_, i) {
              final m = vm.metas[i];
              final pct = (m.progresso * 100).round();

              return ListTile(
                title: Text(m.nome),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: m.progresso),
                    const SizedBox(height: 6),
                    Text(
                      '${FormatacaoServico.moeda(m.valorAtual)} / ${FormatacaoServico.moeda(m.valorAlvo)} -  $pct% -  até ${FormatacaoServico.dataCurta(m.dataAlvo)}',
                    ),
                  ],
                ),
                onTap: () async {
                  final ok = await Navigator.push<bool>(
                    context,
                    MaterialPageRoute(builder: (_) => MetaFormView(metaEditar: m)),
                  );
                  if (ok == true && mounted) await vm.carregar();
                },
                onLongPress: () async {
                  final acao = await showModalBottomSheet<String>(
                    context: context,
                    builder: (_) => SafeArea(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.check),
                            title: const Text('Marcar como concluída'),
                            onTap: () => Navigator.pop(context, 'concluir'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.delete),
                            title: const Text('Excluir'),
                            onTap: () => Navigator.pop(context, 'excluir'),
                          ),
                        ],
                      ),
                    ),
                  );

                  if (!mounted) return;

                  if (acao == 'concluir' && m.id != null) {
                    await vm.concluir(m.id!);
                  } else if (acao == 'excluir' && m.id != null) {
                    await vm.remover(m.id!);
                  }
                },
              );
            },
          );
        },
      ),
    );
  }
}
