import 'dart:ui';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../models/despesa_por_categoria.dart';
import '../../models/ponto_saldo_diario.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/relatorio_viewmodel.dart';
import '../exportacao/exportacao_view.dart';

class RelatorioView extends StatefulWidget {
  const RelatorioView({super.key});

  @override
  State<RelatorioView> createState() => _RelatorioViewState();
}

class _RelatorioViewState extends State<RelatorioView> {
  int? touchedIndex;

  static const _primary = Color(0xFF11B4D4);
  static const _secondary = Color(0xFFA855F7);

  static const _bgLight = Color(0xFFF6F8F8);
  static const _bgDark = Color(0xFF101F22);
  static const _textLight = Color(0xFF111718);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RelatorioViewModel>().carregar());
  }

  Future<void> _abrirExportacao() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const ExportacaoView()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RelatorioViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? _bgDark : _bgLight;
    final surface = isDark ? const Color(0xFF0F1618) : Colors.white;
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEDF2F2);
    final muted = isDark ? const Color(0xFFA199B0) : const Color(0xFF618389);
    final textColor = isDark ? Colors.white : _textLight;

    // Com o ViewModel corrigido, isso já representa a série acumulada do tipo selecionado. [file:2]
    final pontosLinha = vm.linhaSaldo;

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: bg,
        body: SafeArea(
          child: Column(
            children: [
              _TopBarRelatorios(
                title: 'Relatórios e Insights',
                mes: vm.mes,
                ano: vm.ano,
                primary: _primary,
                onBack: () => Navigator.pop(context),
                onShare: _abrirExportacao,
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: _SegmentedTipo(
                  value: vm.tipoCategoria,
                  border: border,
                  onChanged: (v) async {
                    setState(() => touchedIndex = null);
                    await vm.setTipoCategoria(v);
                  },
                ),
              ),
              _TabsHeader(primary: _primary, border: border, isDark: isDark),
              Expanded(
                child: Builder(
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
                              Text(
                                vm.erro ?? 'Erro ao carregar.',
                                style: TextStyle(color: textColor),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: 12),
                              FilledButton.icon(
                                onPressed: vm.carregar,
                                icon: const Icon(Icons.refresh),
                                label: const Text('Tentar novamente'),
                              ),
                            ],
                          ),
                        ),
                      );
                    }

                    if (vm.estado == EstadoUi.vazio) {
                      return Center(
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Text(
                            'Sem dados no período.',
                            style: TextStyle(color: textColor),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }

                    return TabBarView(
                      children: [
                        _AbaPizzaStitch(
                          titulo: vm.tituloPorCategoria,
                          dados: vm.porCategoria,
                          touchedIndex: touchedIndex,
                          onTouched: (i) => setState(() => touchedIndex = i),
                          primary: _primary,
                          secondary: _secondary,
                          border: border,
                          surface: surface,
                          textColor: textColor,
                          mutedColor: muted,
                        ),
                        _AbaLinhaSerieStitch(
                          tipo: vm.tipoCategoria, // 'despesa' | 'receita'
                          pontos: pontosLinha,
                          border: border,
                          surface: surface,
                          primary: _primary,
                          textColor: textColor,
                          mutedColor: muted,
                        ),
                        _AbaResumoStitch(
                          tipo: vm.tipoCategoria,
                          titulo: vm.tituloPorCategoria,
                          dados: vm.porCategoria,
                          primary: _primary,
                          border: border,
                          surface: surface,
                          textColor: textColor,
                          mutedColor: muted,
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* -------------------- TOP BAR -------------------- */

class _TopBarRelatorios extends StatelessWidget {
  final String title;
  final int mes;
  final int ano;
  final Color primary;
  final VoidCallback onBack;
  final VoidCallback onShare;

  const _TopBarRelatorios({
    required this.title,
    required this.mes,
    required this.ano,
    required this.primary,
    required this.onBack,
    required this.onShare,
  });

  String _mesNome(int m) {
    const nomes = [
      'Janeiro',
      'Fevereiro',
      'Março',
      'Abril',
      'Maio',
      'Junho',
      'Julho',
      'Agosto',
      'Setembro',
      'Outubro',
      'Novembro',
      'Dezembro',
    ];
    return nomes[(m - 1).clamp(0, 11)];
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = (isDark ? const Color(0xFF101F22) : const Color(0xFFF6F8F8)).withOpacity(0.85);
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFDFE7E7);

    final periodo = '${_mesNome(mes)} $ano';

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(12, 12, 12, 10),
          decoration: BoxDecoration(
            color: bg,
            border: Border(bottom: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_ios_new, size: 18, color: primary),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : const Color(0xFF111718),
                      ),
                    ),
                    const SizedBox(height: 8),
                    _PeriodoChip(periodo: periodo, primary: primary),
                  ],
                ),
              ),
              IconButton(
                onPressed: onShare,
                tooltip: 'Exportar',
                icon: Icon(Icons.ios_share, size: 20, color: primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PeriodoChip extends StatelessWidget {
  final String periodo;
  final Color primary;

  const _PeriodoChip({required this.periodo, required this.primary});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF16272B) : Colors.white;
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEDF2F2);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
            blurRadius: 10,
            offset: const Offset(0, 4),
          )
        ],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.calendar_month, size: 16, color: primary),
          const SizedBox(width: 8),
          Text(periodo, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w900)),
        ],
      ),
    );
  }
}

/* -------------------- SEGMENTED TIPO -------------------- */

class _SegmentedTipo extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;
  final Color border;

  const _SegmentedTipo({
    required this.value,
    required this.onChanged,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? const Color(0xFF16272B) : const Color(0xFFF1F5F5);

    Widget item(String key, String label) {
      final selected = value == key;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onChanged(key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 44,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? (isDark ? const Color(0xFF1E353A) : Colors.white) : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.25 : 0.08),
                  blurRadius: 14,
                  offset: const Offset(0, 5),
                )
              ]
                  : null,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontWeight: FontWeight.w900,
                fontSize: 13,
                color: selected
                    ? (isDark ? Colors.white : const Color(0xFF111718))
                    : (isDark ? Colors.grey[400] : const Color(0xFF618389)),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border.withOpacity(0.0)),
      ),
      child: Row(
        children: [
          item('despesa', 'Despesas'),
          const SizedBox(width: 8),
          item('receita', 'Receitas'),
        ],
      ),
    );
  }
}

/* -------------------- TABS HEADER -------------------- */

class _TabsHeader extends StatelessWidget {
  final Color primary;
  final Color border;
  final bool isDark;

  const _TabsHeader({required this.primary, required this.border, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? const Color(0xFF101F22) : Colors.white;

    return Container(
      decoration: BoxDecoration(color: bg, border: Border(bottom: BorderSide(color: border))),
      child: TabBar(
        indicatorColor: primary,
        indicatorWeight: 3,
        labelStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 13),
        labelColor: isDark ? Colors.white : const Color(0xFF111718),
        unselectedLabelColor: isDark ? Colors.grey[400] : const Color(0xFF618389),
        tabs: const [
          Tab(text: 'Pizza'),
          Tab(text: 'Linha'),
          Tab(text: 'Resumo'),
        ],
      ),
    );
  }
}

/* -------------------- ABA PIZZA -------------------- */

class _AbaPizzaStitch extends StatelessWidget {
  final String titulo;
  final List<DespesaPorCategoria> dados;
  final int? touchedIndex;
  final void Function(int? index) onTouched;

  final Color primary;
  final Color secondary;
  final Color border;
  final Color surface;
  final Color textColor;
  final Color mutedColor;

  const _AbaPizzaStitch({
    required this.titulo,
    required this.dados,
    required this.touchedIndex,
    required this.onTouched,
    required this.primary,
    required this.secondary,
    required this.border,
    required this.surface,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) {
      return Center(
        child: Text(
          'Sem dados para $titulo.',
          style: TextStyle(color: textColor),
        ),
      );
    }

    final total = dados.fold<double>(0, (acc, e) => acc + e.total);
    final colors = resolveColors(dados, primary: primary, secondary: secondary);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
      child: Column(
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              titulo,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor),
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            height: 260,
            child: Stack(
              alignment: Alignment.center,
              children: [
                PieChart(
                  PieChartData(
                    sectionsSpace: 2,
                    centerSpaceRadius: 62,
                    pieTouchData: PieTouchData(
                      touchCallback: (event, response) {
                        final idx = response?.touchedSection?.touchedSectionIndex;
                        onTouched(idx);
                      },
                    ),
                    sections: List.generate(dados.length, (i) {
                      final d = dados[i];
                      final isTouched = i == touchedIndex;
                      return PieChartSectionData(
                        value: d.total,
                        color: colors[i],
                        radius: isTouched ? 78 : 68,
                        title: '',
                      );
                    }),
                  ),
                ),
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'TOTAL',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 0.8,
                        color: mutedColor,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      FormatacaoServico.moeda(total),
                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: textColor),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          if (touchedIndex != null && touchedIndex! >= 0 && touchedIndex! < dados.length) ...[
            Builder(builder: (_) {
              final d = dados[touchedIndex!];
              final perc = total <= 0 ? 0 : (d.total / total) * 100;

              return Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: border),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.06),
                      blurRadius: 12,
                      offset: const Offset(0, 5),
                    )
                  ],
                ),
                child: Row(
                  children: [
                    CircleAvatar(backgroundColor: colors[touchedIndex!], radius: 8),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        d.categoriaNome,
                        style: TextStyle(fontWeight: FontWeight.w900, color: textColor),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Text(
                      '${perc.toStringAsFixed(0)}%',
                      style: TextStyle(fontWeight: FontWeight.w900, color: colors[touchedIndex!]),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      FormatacaoServico.moeda(d.total),
                      style: TextStyle(fontWeight: FontWeight.w900, color: textColor),
                    ),
                  ],
                ),
              );
            }),
            const SizedBox(height: 12),
          ],
          Expanded(
            child: ListView.separated(
              itemCount: dados.length,
              separatorBuilder: (_, __) => const SizedBox(height: 10),
              itemBuilder: (_, i) {
                final d = dados[i];
                final perc = total <= 0 ? 0 : (d.total / total) * 100;

                return InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => onTouched(i),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: border),
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(color: colors[i], shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            d.categoriaNome,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: textColor),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              FormatacaoServico.moeda(d.total),
                              style: TextStyle(fontWeight: FontWeight.w900, color: textColor),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${perc.toStringAsFixed(0)}%',
                              style: TextStyle(fontWeight: FontWeight.w900, color: colors[i]),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/* -------------------- ABA LINHA -------------------- */

class _AbaLinhaSerieStitch extends StatelessWidget {
  final String tipo; // despesa | receita
  final List<PontoSaldoDiario> pontos;
  final Color border;
  final Color surface;
  final Color primary;
  final Color textColor;
  final Color mutedColor;

  const _AbaLinhaSerieStitch({
    required this.tipo,
    required this.pontos,
    required this.border,
    required this.surface,
    required this.primary,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    if (pontos.isEmpty) {
      return Center(
        child: Text('Sem dados no período.', style: TextStyle(color: textColor)),
      );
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
    final ultimo = pontos.last.saldoAcumulado;

    final titulo = (tipo == 'receita') ? 'Receitas no mês' : 'Despesas no mês';
    final subtitulo = (tipo == 'receita')
        ? 'Evolução do total de receitas (acumulado)'
        : 'Evolução do total de despesas (acumulado)';

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text(titulo, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
        const SizedBox(height: 6),
        Text(subtitulo, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: mutedColor)),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.06),
                blurRadius: 12,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Total'.toUpperCase(),
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8, color: mutedColor),
              ),
              const SizedBox(height: 6),
              Text(
                FormatacaoServico.moeda(ultimo),
                style: TextStyle(fontSize: 28, fontWeight: FontWeight.w900, color: textColor),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 240,
                child: LineChart(
                  LineChartData(
                    minX: 1,
                    maxX: maxDia.toDouble(),
                    minY: (minY - pad),
                    maxY: (maxY + pad),
                    gridData: FlGridData(
                      show: true,
                      drawVerticalLine: false,
                      getDrawingHorizontalLine: (_) => FlLine(
                        color: border.withOpacity(0.9),
                        strokeWidth: 1,
                        dashArray: const [4, 4],
                      ),
                    ),
                    borderData: FlBorderData(show: true, border: Border.all(color: border)),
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
                            // Mostra só valores “intermediários” pra não poluir.
                            if (dia == 1 || dia == maxDia) return const SizedBox.shrink();
                            return Padding(
                              padding: const EdgeInsets.only(top: 6),
                              child: Text(
                                'Dia $dia',
                                style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: mutedColor),
                              ),
                            );
                          },
                        ),
                      ),
                      leftTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 56,
                          getTitlesWidget: (value, meta) {
                            return Text(
                              _compactNumber(value),
                              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: mutedColor),
                            );
                          },
                        ),
                      ),
                    ),
                    lineTouchData: LineTouchData(
                      enabled: true,
                      touchTooltipData: LineTouchTooltipData(
                        tooltipRoundedRadius: 12,
                        fitInsideHorizontally: true,
                        fitInsideVertically: true,
                        tooltipBgColor: const Color(0xFF111718),
                        getTooltipItems: (touchedSpots) {
                          return touchedSpots.map((ts) {
                            final dia = ts.x.toInt();
                            final v = ts.y;
                            return LineTooltipItem(
                              'Dia $dia\n${FormatacaoServico.moeda(v)}',
                              const TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: Colors.white),
                            );
                          }).toList();
                        },
                      ),
                    ),
                    lineBarsData: [
                      LineChartBarData(
                        spots: spots,
                        isCurved: true,
                        barWidth: 4,
                        color: primary,
                        dotData: const FlDotData(show: false),
                        belowBarData: BarAreaData(show: true, color: primary.withOpacity(0.12)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  String _compactNumber(double v) {
    final abs = v.abs();
    if (abs >= 1000000) return '${(v / 1000000).toStringAsFixed(1)}M';
    if (abs >= 1000) return '${(v / 1000).toStringAsFixed(1)}K';
    return v.toStringAsFixed(0);
  }
}

/* -------------------- ABA RESUMO -------------------- */

class _AbaResumoStitch extends StatelessWidget {
  final String tipo;
  final String titulo;
  final List<DespesaPorCategoria> dados;
  final Color primary;
  final Color border;
  final Color surface;
  final Color textColor;
  final Color mutedColor;

  const _AbaResumoStitch({
    required this.tipo,
    required this.titulo,
    required this.dados,
    required this.primary,
    required this.border,
    required this.surface,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    if (dados.isEmpty) {
      return Center(
        child: Text('Sem dados para $titulo.', style: TextStyle(color: textColor)),
      );
    }

    final total = dados.fold<double>(0, (acc, e) => acc + e.total);

    // Se quiser fazer certinho por mês, você pode passar a quantidade de dias do mês via VM.
    final mediaDiaria = total / 31;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      children: [
        Text('Resumo do Período', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _MiniStatCard(
                icon: Icons.payments_outlined,
                title: 'Média diária',
                value: FormatacaoServico.moeda(mediaDiaria.isFinite ? mediaDiaria : 0),
                accent: primary,
                surface: surface,
                border: border,
                textColor: textColor,
                mutedColor: mutedColor,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _MiniStatCard(
                icon: Icons.insights_outlined,
                title: (tipo == 'receita') ? 'Crescimento' : 'Economia',
                value: '--',
                accent: const Color(0xFF22C55E),
                surface: surface,
                border: border,
                textColor: textColor,
                mutedColor: mutedColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        ...List.generate(dados.length, (i) {
          final d = dados[i];
          final perc = total <= 0 ? 0 : (d.total / total) * 100;
          final color = _shadeColor(Color(d.categoriaCor), i);

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: surface,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(color: color.withOpacity(0.18), shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          d.categoriaNome,
                          style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: textColor),
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          '${perc.toStringAsFixed(1)}% do total',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: mutedColor),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    FormatacaoServico.moeda(d.total),
                    style: TextStyle(fontWeight: FontWeight.w900, color: textColor),
                  ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: primary,
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(color: primary.withOpacity(0.25), blurRadius: 18, offset: const Offset(0, 10)),
            ],
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total'.toUpperCase(),
                      style: TextStyle(color: Colors.white.withOpacity(0.85), fontWeight: FontWeight.w900, fontSize: 12),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      FormatacaoServico.moeda(total),
                      style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900, fontSize: 28),
                    ),
                  ],
                ),
              ),
              Icon(Icons.insights, color: Colors.white.withOpacity(0.90)),
            ],
          ),
        ),
      ],
    );
  }

  Color _shadeColor(Color base, int i) {
    final hsl = HSLColor.fromColor(base);
    final delta = (i % 2 == 0 ? 0.08 : -0.08) * ((i ~/ 2) + 1).clamp(1, 4);
    final newLight = (hsl.lightness + delta).clamp(0.15, 0.85);
    return hsl.withLightness(newLight).toColor();
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String value;
  final Color accent;
  final Color surface;
  final Color border;
  final Color textColor;
  final Color mutedColor;

  const _MiniStatCard({
    required this.icon,
    required this.title,
    required this.value,
    required this.accent,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.mutedColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 12, offset: const Offset(0, 6)),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: accent.withOpacity(0.12), borderRadius: BorderRadius.circular(12)),
                child: Icon(icon, color: accent, size: 22),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            title.toUpperCase(),
            style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8, color: mutedColor),
          ),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor)),
        ],
      ),
    );
  }
}

/* -------------------- COLORS -------------------- */

List<Color> resolveColors(
    List<DespesaPorCategoria> dados, {
      required Color primary,
      required Color secondary,
    }) {
  final out = <Color>[];
  final countByBase = <int, int>{};

  for (final d in dados) {
    final baseValue = d.categoriaCor;
    final base = Color(baseValue);

    final used = countByBase.update(baseValue, (v) => v + 1, ifAbsent: () => 0);
    if (used == 0) {
      out.add(base);
      continue;
    }

    final hsl = HSLColor.fromColor(base);
    final step = ((used + 1) / 2).floor().clamp(1, 4);
    final sign = used.isOdd ? 1.0 : -1.0;
    final delta = 0.10 * step * sign;
    final newLight = (hsl.lightness + delta).clamp(0.15, 0.85);
    out.add(hsl.withLightness(newLight).toColor());
  }

  if (out.isEmpty) return [primary, secondary];
  return out;
}
