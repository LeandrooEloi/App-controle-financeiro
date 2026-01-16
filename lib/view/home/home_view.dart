import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/home_viewmodel.dart';

import '../categorias/categoria_view.dart';
import '../transacoes/transacao_lista_view.dart';
import '../relatorios/relatorio_view.dart';
import '../recorrencias/recorrencia_view.dart';

// MVP4
import '../ orcamento/orcamento_view.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Ao abrir o app: recarrega (o VM gera pendentes e atualiza resumo).
    Future.microtask(_atualizarAoAbrirOuRetomar);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _atualizarAoAbrirOuRetomar() async {
    if (!mounted) return;
    await context.read<HomeViewModel>().carregar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    if (state == AppLifecycleState.resumed) {
      Future.microtask(_atualizarAoAbrirOuRetomar);
    }
  }

  Future<void> _abrirTransacoes() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const TransacaoListaView()),
    );
    if (!mounted) return;
    await context.read<HomeViewModel>().carregar();
  }

  Future<void> _abrirCategorias() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoriaView()),
    );
    if (!mounted) return;
    await context.read<HomeViewModel>().carregar();
  }

  Future<void> _abrirRelatorios() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RelatorioView()),
    );
    if (!mounted) return;
    await context.read<HomeViewModel>().carregar();
  }

  Future<void> _abrirRecorrencias() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const RecorrenciaView()),
    );
    if (!mounted) return;

    // Ao voltar, recarrega (isso também gera pendentes).
    await context.read<HomeViewModel>().carregar();
  }

  // MVP4
  Future<void> _abrirOrcamentos() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const OrcamentoView()),
    );
    if (!mounted) return;
    await context.read<HomeViewModel>().carregar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: _atualizarAoAbrirOuRetomar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
        ],
      ),
      body: Builder(
        builder: (_) {
          if (vm.estado == EstadoUi.carregando) {
            return const Center(child: CircularProgressIndicator());
          }

          if (vm.estado == EstadoUi.erro) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(vm.erro ?? 'Erro ao carregar.'),
                    const SizedBox(height: 12),
                    FilledButton(
                      onPressed: _atualizarAoAbrirOuRetomar,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          final r = vm.resumo;

          return Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Mês atual: ${vm.mes.toString().padLeft(2, '0')}/${vm.ano}'),
                        const SizedBox(height: 12),
                        Text('Receitas: ${FormatacaoServico.moeda(r.receitas)}'),
                        Text('Despesas: ${FormatacaoServico.moeda(r.despesas)}'),
                        const Divider(),
                        Text('Saldo: ${FormatacaoServico.moeda(r.saldo)}'),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        onPressed: _abrirTransacoes,
                        icon: const Icon(Icons.list),
                        label: const Text('Transações'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _abrirCategorias,
                        icon: const Icon(Icons.category),
                        label: const Text('Categorias'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _abrirRelatorios,
                        icon: const Icon(Icons.pie_chart_outline),
                        label: const Text('Relatórios'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _abrirRecorrencias,
                        icon: const Icon(Icons.repeat),
                        label: const Text('Recorrências'),
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 12),

                // MVP4
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.tonalIcon(
                        onPressed: _abrirOrcamentos,
                        icon: const Icon(Icons.account_balance_wallet_outlined),
                        label: const Text('Orçamentos'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
