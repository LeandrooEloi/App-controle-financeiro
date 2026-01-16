import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../models/despesa_por_categoria.dart';
import '../../models/ponto_saldo_diario.dart'; // ajuste o path se necessário
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/relatorio_viewmodel.dart';

class RelatorioView extends StatefulWidget {
  const RelatorioView({super.key});

  @override
  State<RelatorioView> createState() => _RelatorioViewState();
}

class _RelatorioViewState extends State<RelatorioView> {
  int? _touchedIndex;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RelatorioViewModel>().carregar());
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RelatorioViewModel>();

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Relatórios'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Pizza'),
              Tab(text: 'Linha'),
              Tab(text: 'Resumo'),
            ],
          ),
          actions: [
            IconButton(
              onPressed: vm.carregar,
              icon: const Icon(Icons.refresh),
              tooltip: 'Atualizar',
            ),
          ],
        ),
        body: Column(
          children: [
            _FiltroMesAno(
              mes: vm.mes,
              ano: vm.ano,
              onMesAnoChanged: vm.setMesAno,
            ),

            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'despesa', label: Text('Despesas')),
                  ButtonSegment(value: 'receita', label: Text('Receitas')),
                ],
                selected: {vm.tipoCategoria},
                onSelectionChanged: (set) {
                  if (set.isEmpty) return;
                  vm.setTipoCategoria(set.first);
                  setState(() => _touchedIndex = null);
                },
              ),
            ),

            const SizedBox(height: 8),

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
                    return const Center(child: Text('Sem dados no período.'));
                  }

                  return TabBarView(
                    children: [
                      _AbaPizza(
                        titulo: vm.tituloPorCategoria,
                        dados: vm.porCategoria,
                        touchedIndex: _touchedIndex,
                        onTouched: (i) => setState(() => _touchedIndex = i),
                      ),
                      _AbaLinhaSaldo(pontos: vm.linhaSaldo),
                      _AbaResumo(
                        titulo: vm.tituloPorCategoria,
                        dados: vm.porCategoria,
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _FiltroMesAno extends StatelessWidget {
  final int mes;
  final int ano;
  final void Function(int mes, int ano) onMesAnoChanged;

  const _FiltroMesAno({
    required this.mes,
    required this.ano,
    required this.onMesAnoChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12),
      child: Wrap(
        spacing: 12,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          DropdownButton<int>(
            value: mes,
            items: List.generate(12, (i) => i + 1)
                .map((m) => DropdownMenuItem(
              value: m,
              child: Text('Mês ${m.toString().padLeft(2, '0')}'),
            ))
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
        ],
      ),
    );
  }
}

class _AbaPizza extends StatelessWidget {
  final String titulo;
  final List<DespesaPorCategoria> dados;
  final int? touchedIndex;
  final void Function(int? index) onTouched;

  const _AbaPizza({
    required this.titulo,
    required this.dados,
    required this.touchedIndex,
    required this.onTouched,
  });

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) return Center(child: Text('Sem dados para $titulo.'));

    final total = dados.fold<double>(0, (acc, e) => acc + e.total);
    final colors = _resolveColors(dados);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 260,
            child: PieChart(
              PieChartData(
                sectionsSpace: 2,
                centerSpaceRadius: 50,
                pieTouchData: PieTouchData(
                  touchCallback: (event, response) {
                    final idx = response?.touchedSection?.touchedSectionIndex;
                    onTouched(idx);
                  },
                ),
                sections: List.generate(dados.length, (i) {
                  final d = dados[i];
                  final isTouched = i == touchedIndex;
                  final percent = total == 0 ? 0 : (d.total / total) * 100;

                  return PieChartSectionData(
                    value: d.total,
                    color: colors[i],
                    radius: isTouched ? 70 : 60,
                    title: '${percent.toStringAsFixed(0)}%',
                    titleStyle: const TextStyle(fontSize: 12, color: Colors.white),
                  );
                }),
              ),
            ),
          ),
          const SizedBox(height: 12),
          if (touchedIndex != null && touchedIndex! >= 0 && touchedIndex! < dados.length)
            Card(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Builder(
                  builder: (_) {
                    final d = dados[touchedIndex!];
                    return Row(
                      children: [
                        CircleAvatar(backgroundColor: colors[touchedIndex!]),
                        const SizedBox(width: 12),
                        Expanded(child: Text(d.categoriaNome)),
                        Text(FormatacaoServico.moeda(d.total)),
                      ],
                    );
                  },
                ),
              ),
            ),
          const SizedBox(height: 8),
          Expanded(
            child: ListView.separated(
              itemCount: dados.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (_, i) {
                final d = dados[i];
                return ListTile(
                  leading: CircleAvatar(backgroundColor: colors[i]),
                  title: Text(d.categoriaNome),
                  trailing: Text(FormatacaoServico.moeda(d.total)),
                  onTap: () => onTouched(i),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AbaLinhaSaldo extends StatelessWidget {
  final List<PontoSaldoDiario> pontos;

  const _AbaLinhaSaldo({required this.pontos});

  @override
  Widget build(BuildContext context) {
    if (pontos.isEmpty) {
      return const Center(child: Text('Sem dados para saldo no período.'));
    }

    final spots = pontos.map((p) => FlSpot(p.dia.day.toDouble(), p.saldoAcumulado)).toList();

    double minY = spots.first.y;
    double maxY = spots.first.y;
    for (final s in spots) {
      if (s.y < minY) minY = s.y;
      if (s.y > maxY) maxY = s.y;
    }

    final range = (maxY - minY).abs();
    final pad = range == 0 ? 10.0 : range * 0.10;

    final maxDia = pontos.map((p) => p.dia.day).fold<int>(1, (a, b) => a > b ? a : b);

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Evolução do saldo (receitas - despesas)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: LineChart(
              LineChartData(
                minX: 1,
                maxX: maxDia.toDouble(),
                minY: minY - pad,
                maxY: maxY + pad,
                gridData: const FlGridData(show: true),
                borderData: FlBorderData(show: true),
                titlesData: FlTitlesData(
                  rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      interval: 7,
                      reservedSize: 28,
                      getTitlesWidget: (value, meta) {
                        final dia = value.toInt();
                        if (dia < 1 || dia > maxDia) return const SizedBox.shrink();
                        return Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: Text('$dia', style: const TextStyle(fontSize: 11)),
                        );
                      },
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 48,
                      getTitlesWidget: (value, meta) {
                        return Text(_compactNumber(value), style: const TextStyle(fontSize: 11));
                      },
                    ),
                  ),
                ),
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchTooltipData: LineTouchTooltipData(
                    tooltipRoundedRadius: 12,
                    getTooltipItems: (touchedSpots) {
                      return touchedSpots.map((ts) {
                        final dia = ts.x.toInt();
                        final saldo = ts.y;
                        return LineTooltipItem(
                          'Dia $dia\n${FormatacaoServico.moeda(saldo)}',
                          const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                        );
                      }).toList();
                    },
                  ),
                ),
                lineBarsData: [
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    barWidth: 3,
                    dotData: const FlDotData(show: false),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  String _compactNumber(double v) {
    final abs = v.abs();
    if (abs >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

class _AbaResumo extends StatelessWidget {
  final String titulo;
  final List<DespesaPorCategoria> dados;

  const _AbaResumo({
    required this.titulo,
    required this.dados,
  });

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) return Center(child: Text('Sem dados para $titulo.'));

    final total = dados.fold<double>(0, (acc, e) => acc + e.total);
    final colors = _resolveColors(dados);

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              titulo,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
        ),
        Expanded(
          child: ListView.separated(
            padding: const EdgeInsets.all(12),
            itemCount: dados.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (_, i) {
              final d = dados[i];
              final perc = total == 0 ? 0 : (d.total / total) * 100;

              return ListTile(
                leading: CircleAvatar(backgroundColor: colors[i]),
                title: Text(d.categoriaNome),
                subtitle: Text('${perc.toStringAsFixed(1)}% do total'),
                trailing: Text(FormatacaoServico.moeda(d.total)),
              );
            },
          ),
        ),
      ],
    );
  }
}

// ===============================
// Helpers de cor (polimento)
// ===============================

Color _shadeColor(Color base, double lightnessDelta) {
  final hsl = HSLColor.fromColor(base);
  final newLightness = (hsl.lightness + lightnessDelta).clamp(0.15, 0.85);
  return hsl.withLightness(newLightness).toColor();
}

/// Gera uma lista de cores “resolvidas” para cada item, evitando repetição.
/// Regra: mesma cor base -> cria variações de luminosidade.
/// Não altera a cor salva da categoria (apenas UI).
List<Color> _resolveColors(List<DespesaPorCategoria> dados) {
  final countByBase = <int, int>{};
  final out = <Color>[];

  for (final d in dados) {
    final baseValue = d.categoriaCor;
    final base = Color(baseValue);

    final used = countByBase.update(baseValue, (v) => v + 1, ifAbsent: () => 0);

    if (used == 0) {
      out.add(base);
      continue;
    }

    // 1 => +0.12, 2 => -0.12, 3 => +0.24, 4 => -0.24, ...
    final step = ((used + 1) / 2).floor(); // 1,1,2,2,3,3...
    final sign = (used % 2 == 1) ? 1.0 : -1.0;
    final delta = 0.12 * step * sign;

    out.add(_shadeColor(base, delta));
  }

  return out;
}
