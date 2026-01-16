import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/orcamento_viewmodel.dart';
import 'orcamento_config_view.dart';

class OrcamentoView extends StatefulWidget {
  const OrcamentoView({super.key});

  @override
  State<OrcamentoView> createState() => _OrcamentoViewState();
}

class _OrcamentoViewState extends State<OrcamentoView> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<OrcamentoViewModel>().carregar());
  }

  Future<void> _selecionarMesAno() async {
    final vm = context.read<OrcamentoViewModel>();
    final now = DateTime.now();

    final mesCtrl = ValueNotifier<int>(vm.mes);
    final anoCtrl = ValueNotifier<int>(vm.ano);

    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Selecionar período'),
        content: Row(
          children: [
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: mesCtrl,
                builder: (_, m, __) => DropdownButtonFormField<int>(
                  value: m,
                  items: List.generate(12, (i) => i + 1)
                      .map(
                        (x) => DropdownMenuItem(
                      value: x,
                      child: Text(x.toString().padLeft(2, '0')),
                    ),
                  )
                      .toList(),
                  onChanged: (v) => mesCtrl.value = v ?? vm.mes,
                  decoration: const InputDecoration(labelText: 'Mês'),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ValueListenableBuilder<int>(
                valueListenable: anoCtrl,
                builder: (_, a, __) => DropdownButtonFormField<int>(
                  value: a,
                  items: List.generate(7, (i) => now.year - 3 + i)
                      .map((x) => DropdownMenuItem(value: x, child: Text('$x')))
                      .toList(),
                  onChanged: (v) => anoCtrl.value = v ?? vm.ano,
                  decoration: const InputDecoration(labelText: 'Ano'),
                ),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('OK'),
          ),
        ],
      ),
    );

    if (ok == true && mounted) {
      await vm.setMesAno(mesCtrl.value, anoCtrl.value);
    }
  }

  Future<void> _abrirConfig({
    required int categoriaId,
    required String categoriaNome,
    required double limiteAtual,
  }) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => OrcamentoConfigView(
          categoriaId: categoriaId,
          categoriaNome: categoriaNome,
          limiteAtual: limiteAtual,
        ),
      ),
    );

    if (!mounted) return;
    await context.read<OrcamentoViewModel>().carregar();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrcamentoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Orçamentos'),
        actions: [
          IconButton(
            onPressed: _selecionarMesAno,
            icon: const Icon(Icons.calendar_month_outlined),
            tooltip: 'Mês/Ano',
          ),
          IconButton(
            onPressed: vm.carregar,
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
                      onPressed: vm.carregar,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              ),
            );
          }

          if (vm.estado == EstadoUi.vazio) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(16),
                child: Text('Nenhuma categoria variável de despesa ativa.'),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            itemCount: vm.itens.length,
            separatorBuilder: (_, __) => const SizedBox(height: 12),
            itemBuilder: (_, i) {
              final item = vm.itens[i];

              final limite = item.limite;
              final gasto = item.gasto;

              final pct = item.percentual; // esperado 0..∞
              final cor = vm.corAlerta(pct);

              final progresso =
              limite <= 0 ? 0.0 : (gasto / limite).clamp(0.0, 1.0);

              final String subtitulo;
              if (limite <= 0) {
                subtitulo = 'Toque para definir um limite';
              } else {
                subtitulo = '${pct.toStringAsFixed(0)}% do limite';
              }

              return Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _abrirConfig(
                    categoriaId: item.categoriaId,
                    categoriaNome: item.categoriaNome,
                    limiteAtual: item.limite,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              color: Color(item.categoriaCor),
                              shape: BoxShape.circle,
                            ),
                          ),
                          title: Text(
                            item.categoriaNome,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                          trailing: Icon(
                            Icons.chevron_right,
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 6),

                        Row(
                          children: [
                            Expanded(
                              child: _InfoLine(
                                label: 'Gasto',
                                value: FormatacaoServico.moeda(gasto),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _InfoLine(
                                label: 'Limite',
                                value: limite > 0
                                    ? FormatacaoServico.moeda(limite)
                                    : 'Não definido',
                                valueEmphasis: limite > 0,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 12),

                        LinearProgressIndicator(
                          value: limite > 0 ? progresso : null,
                          minHeight: 10,
                          color: cor,
                          backgroundColor: Theme.of(context)
                              .colorScheme
                              .surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(999),
                        ),

                        const SizedBox(height: 8),

                        Text(
                          subtitulo,
                          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: Theme.of(context)
                                .colorScheme
                                .onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

class _InfoLine extends StatelessWidget {
  final String label;
  final String value;
  final bool valueEmphasis;

  const _InfoLine({
    required this.label,
    required this.value,
    this.valueEmphasis = false,
  });

  @override
  Widget build(BuildContext context) {
    final labelStyle = Theme.of(context).textTheme.bodySmall?.copyWith(
      color: Theme.of(context).colorScheme.onSurfaceVariant,
    );
    final valueStyle = (valueEmphasis
        ? Theme.of(context).textTheme.titleSmall
        : Theme.of(context).textTheme.bodyMedium)
        ?.copyWith(
      color: Theme.of(context).colorScheme.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: labelStyle),
        const SizedBox(height: 2),
        Text(value, style: valueStyle),
      ],
    );
  }
}
