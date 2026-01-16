import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../viewmodels/estado_ui.dart';
import 'categoria_form_view.dart';

class CategoriaView extends StatefulWidget {
  const CategoriaView({super.key});

  @override
  State<CategoriaView> createState() => _CategoriaViewState();
}

class _CategoriaViewState extends State<CategoriaView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CategoriaViewModel>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoriaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Categorias'),
        actions: [IconButton(onPressed: vm.carregar, icon: const Icon(Icons.refresh))],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(context, MaterialPageRoute(builder: (_) => const CategoriaFormView()));
          vm.carregar();
        },
        child: const Icon(Icons.add),
      ),
      body: Builder(
        builder: (_) {
          if (vm.estado == EstadoUi.carregando) return const Center(child: CircularProgressIndicator());
          if (vm.estado == EstadoUi.erro) return Center(child: Text(vm.erro ?? 'Erro'));
          if (vm.estado == EstadoUi.vazio) return const Center(child: Text('Nenhuma categoria. Crie a primeira.'));

          return ListView.separated(
            itemCount: vm.categorias.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final c = vm.categorias[i];
              return ListTile(
                leading: CircleAvatar(backgroundColor: Color(c.cor), child: Text(c.nome[0].toUpperCase())),
                title: Text(c.nome),
                subtitle: Text('Tipo: ${c.tipoPermitido}'),
                onTap: () async {
                  await Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => CategoriaFormView(categoriaEditar: c)),
                  );
                  vm.carregar();
                },
                onLongPress: () async {
                  if (c.id == null) return;
                  final ok = await showDialog<bool>(
                    context: context,
                    builder: (_) => AlertDialog(
                      title: const Text('Excluir categoria?'),
                      content: const Text('Ao excluir, as transações relacionadas serão removidas (cascade).'),
                      actions: [
                        TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
                        FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Excluir')),
                      ],
                    ),
                  );
                  if (ok == true) await vm.remover(c.id!);
                },
              );
            },
          );
        },
      ),
    );
  }
}
