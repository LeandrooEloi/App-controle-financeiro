import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/formatacao_servico.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/meta_viewmodel.dart';

import '../categorias/categoria_view.dart';
import '../exportacao/exportacao_view.dart';
import '../metas/meta_view.dart';
import '../ orcamento/orcamento_view.dart';
import '../recorrencias/recorrencia_view.dart';
import '../relatorios/relatorio_view.dart';
import '../transacoes/transacao_lista_view.dart';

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

    // Ao abrir o app: recarrega (gera pendentes e atualiza resumo).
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

    // Preview de metas (opcional)
    await context.read<MetaViewModel>().carregar();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;

    if (state == AppLifecycleState.resumed) {
      Future.microtask(_atualizarAoAbrirOuRetomar);
    }
  }

  Future<void> _abrir(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );
    if (!mounted) return;
    await _atualizarAoAbrirOuRetomar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final metaVm = context.watch<MetaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            onPressed: _atualizarAoAbrirOuRetomar,
            icon: const Icon(Icons.refresh),
            tooltip: 'Atualizar',
          ),
          PopupMenuButton<String>(
            onSelected: (v) async {
              if (v == 'exportar') {
                await _abrir(const ExportacaoView());
              }
            },
            itemBuilder: (_) => const [
              PopupMenuItem(
                value: 'exportar',
                child: Text('Exportar'),
              ),
            ],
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

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        'Mês atual: ${vm.mes.toString().padLeft(2, '0')}/${vm.ano}',
                      ),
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
                      onPressed: () => _abrir(const TransacaoListaView()),
                      icon: const Icon(Icons.list),
                      label: const Text('Transações'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _abrir(const CategoriaView()),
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
                      onPressed: () => _abrir(const RelatorioView()),
                      icon: const Icon(Icons.pie_chart_outline),
                      label: const Text('Relatórios'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _abrir(const RecorrenciaView()),
                      icon: const Icon(Icons.repeat),
                      label: const Text('Recorrências'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _abrir(const OrcamentoView()),
                      icon: const Icon(Icons.account_balance_wallet_outlined),
                      label: const Text('Orçamentos'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonalIcon(
                      onPressed: () => _abrir(const MetaView()),
                      icon: const Icon(Icons.flag_outlined),
                      label: const Text('Metas'),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 12),

              SizedBox(
                width: double.infinity,
                child: FilledButton.tonalIcon(
                  onPressed: () => _abrir(const ExportacaoView()),
                  icon: const Icon(Icons.share_outlined),
                  label: const Text('Exportar (CSV/PDF)'),
                ),
              ),

              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text('Metas ativas'),
                      const SizedBox(height: 12),
                      if (metaVm.estado == EstadoUi.carregando)
                        const Center(
                          child: Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      else if (metaVm.estado == EstadoUi.erro)
                        Text(metaVm.erro ?? 'Erro ao carregar metas.')
                      else if (metaVm.metas.isEmpty)
                          const Text('Nenhuma meta ativa.')
                        else
                          ...metaVm.metas.take(3).map((m) {
                            final pct = (m.progresso * 100).round();
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    m.nome,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 6),
                                  LinearProgressIndicator(value: m.progresso),
                                  const SizedBox(height: 6),
                                  Text(
                                    '${FormatacaoServico.moeda(m.valorAtual)} / ${FormatacaoServico.moeda(m.valorAlvo)} • $pct%',
                                  ),
                                ],
                              ),
                            );
                          }),
                      const SizedBox(height: 4),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () => _abrir(const MetaView()),
                          child: const Text('Ver todas'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
