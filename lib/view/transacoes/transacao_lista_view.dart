import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../models/categoria.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/transacao_viewmodel.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import 'transacao_form_view.dart';

class TransacaoListaView extends StatefulWidget {
  const TransacaoListaView({super.key});

  @override
  State<TransacaoListaView> createState() => _TransacaoListaViewState();
}

class _TransacaoListaViewState extends State<TransacaoListaView> {
  @override
  void initState() {
    super.initState();

    // Carrega uma vez ao abrir a tela.
    Future.microtask(() async {
      if (!mounted) return;
      await context.read<CategoriaViewModel>().carregar();
      if (!mounted) return;
      await context.read<TransacaoViewModel>().carregar();
    });
  }

  Future<void> _abrirFormNova() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TransacaoFormView()),
    );

    // Recarrega ao voltar somente se salvou (ou se você preferir, sempre).
    if (ok == true && mounted) {
      await context.read<TransacaoViewModel>().carregar();
    }
  }

  Future<void> _abrirFormEditar(TransacaoViewModel vm, dynamic t) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TransacaoFormView(transacaoEditar: t)),
    );

    if (ok == true && mounted) {
      await vm.carregar();
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransacaoViewModel>();
    final catVm = context.watch<CategoriaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Transações'),
        actions: [
          IconButton(
            onPressed: vm.carregar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormNova,
        child: const Icon(Icons.add),
      ),
      body: Column(
        children: [
          _Filtros(
            mes: vm.mes,
            ano: vm.ano,
            tipo: vm.filtroTipo,
            categoriaId: vm.filtroCategoriaId,
            categorias: catVm.categorias,
            onMesAnoChanged: (m, a) async => vm.setMesAno(m, a),
            onTipoChanged: (t) async => vm.setFiltroTipo(t),
            onCategoriaChanged: (c) async => vm.setFiltroCategoria(c),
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
                  return const Center(child: Text('Nenhuma transação no período.'));
                }

                return ListView.separated(
                  itemCount: vm.itens.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (_, i) {
                    final item = vm.itens[i];
                    final t = item.transacao;
                    final isDespesa = t.tipo == 'despesa';

                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor: Color(item.corCategoria),
                        child: Text(
                          item.nomeCategoria.isNotEmpty
                              ? item.nomeCategoria[0].toUpperCase()
                              : '?',
                        ),
                      ),
                      title: Text(
                        t.descricao?.trim().isNotEmpty == true
                            ? t.descricao!
                            : item.nomeCategoria,
                      ),
                      subtitle: Text(
                        '${FormatacaoServico.dataCurta(t.data)} • ${item.nomeCategoria}',
                      ),
                      trailing: Text(
                        '${isDespesa ? '- ' : '+ '}${FormatacaoServico.moeda(t.valor)}',
                        style: TextStyle(
                          color: isDespesa ? Colors.red : Colors.green,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      onTap: () => _abrirFormEditar(vm, t),
                      onLongPress: () async {
                        final ok = await showDialog<bool>(
                          context: context,
                          builder: (_) => AlertDialog(
                            title: const Text('Excluir?'),
                            content: const Text('Deseja excluir esta transação?'),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancelar'),
                              ),
                              FilledButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text('Excluir'),
                              ),
                            ],
                          ),
                        );

                        if (ok == true && t.id != null) {
                          await vm.remover(t.id!);
                        }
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

class _Filtros extends StatelessWidget {
  final int mes;
  final int ano;
  final String? tipo;
  final int? categoriaId;
  final List<Categoria> categorias;

  final Future<void> Function(int mes, int ano) onMesAnoChanged;
  final Future<void> Function(String? tipo) onTipoChanged;
  final Future<void> Function(int? categoriaId) onCategoriaChanged;

  const _Filtros({
    required this.mes,
    required this.ano,
    required this.tipo,
    required this.categoriaId,
    required this.categorias,
    required this.onMesAnoChanged,
    required this.onTipoChanged,
    required this.onCategoriaChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        runSpacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DropdownButton<int>(
            value: mes,
            items: List.generate(12, (i) => i + 1)
                .map(
                  (m) => DropdownMenuItem(
                value: m,
                child: Text('Mês ${m.toString().padLeft(2, '0')}'),
              ),
            )
                .toList(),
            onChanged: (m) => m == null ? null : onMesAnoChanged(m, ano),
          ),
          DropdownButton<int>(
            value: ano,
            items: List.generate(5, (i) => DateTime.now().year - 2 + i)
                .map((y) => DropdownMenuItem(value: y, child: Text('$y')))
                .toList(),
            onChanged: (y) => y == null ? null : onMesAnoChanged(mes, y),
          ),
          DropdownButton<String?>(
            value: tipo,
            items: const [
              DropdownMenuItem(value: null, child: Text('Todos')),
              DropdownMenuItem(value: 'receita', child: Text('Receita')),
              DropdownMenuItem(value: 'despesa', child: Text('Despesa')),
            ],
            onChanged: (v) => onTipoChanged(v),
          ),
          DropdownButton<int?>(
            value: categoriaId,
            items: [
              const DropdownMenuItem(value: null, child: Text('Todas')),
              ...categorias.map(
                    (c) => DropdownMenuItem<int?>(
                  value: c.id,
                  child: Text(c.nome),
                ),
              ),
            ],
            onChanged: (v) => onCategoriaChanged(v),
          ),
        ],
      ),
    );
  }
}
