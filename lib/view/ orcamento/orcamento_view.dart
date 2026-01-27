import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../viewmodels/categoria_viewmodel.dart';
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
    Future.microtask(() async {
      // Carrega categorias para conseguir pegar os ícones reais (opção B).
      await context.read<CategoriaViewModel>().carregar(tipoFiltro: null);
      if (!mounted) return;
      await context.read<OrcamentoViewModel>().carregar();
    });
  }

  // Paleta do HTML
  static const _primary = Color(0xFF11B4D4);
  static const _accentPurple = Color(0xFF9D7FE3);
  static const _bgLight = Color(0xFFF6F8F8);
  static const _bgDark = Color(0xFF101F22);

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
                      .map((x) => DropdownMenuItem(value: x, child: Text(x.toString().padLeft(2, '0'))))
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
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('OK')),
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

  Future<void> _mesAnterior() async {
    final vm = context.read<OrcamentoViewModel>();
    var mes = vm.mes - 1;
    var ano = vm.ano;
    if (mes < 1) {
      mes = 12;
      ano -= 1;
    }
    await vm.setMesAno(mes, ano);
  }

  Future<void> _mesProximo() async {
    final vm = context.read<OrcamentoViewModel>();
    var mes = vm.mes + 1;
    var ano = vm.ano;
    if (mes > 12) {
      mes = 1;
      ano += 1;
    }
    await vm.setMesAno(mes, ano);
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrcamentoViewModel>();
    final catVm = context.watch<CategoriaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? _bgDark : _bgLight;
    final surface = isDark ? const Color(0xFF0F1618) : Colors.white;
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFF1F1F1);
    final muted = isDark ? const Color(0xFF8AA3A9) : const Color(0xFF618389);

    final tituloPeriodo = '${_mesNome(vm.mes)} ${vm.ano}';

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Column(
          children: [
            _TopHeaderOrcamento(
              tituloPeriodo: tituloPeriodo,
              onPrev: _mesAnterior,
              onNext: _mesProximo,
              muted: muted,
              isDark: isDark,
            ),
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
                            Text(vm.erro ?? 'Erro ao carregar.'),
                            const SizedBox(height: 12),
                            FilledButton(onPressed: vm.carregar, child: const Text('Tentar novamente')),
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

                  final totalLimite = vm.itens.fold<double>(0, (acc, x) => acc + x.limite);
                  final totalGasto = vm.itens.fold<double>(0, (acc, x) => acc + x.gasto);
                  final disponivel = (totalLimite - totalGasto);
                  final progresso = totalLimite <= 0 ? 0 : ((totalGasto / totalLimite) * 100).round().clamp(0, 999);

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                    children: [
                      const SizedBox(height: 10),

                      _SummaryCard(
                        primary: _primary,
                        accent: _accentPurple,
                        totalDisponivel: FormatacaoServico.moeda(disponivel),
                        gastoTotal: FormatacaoServico.moeda(totalGasto),
                        progressoPct: '$progresso%',
                      ),

                      const SizedBox(height: 18),

                      Row(
                        children: [
                          const Expanded(
                            child: Text('Categorias', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900)),
                          ),
                          TextButton.icon(
                            onPressed: _selecionarMesAno,
                            icon: const Icon(Icons.edit, size: 18),
                            label: const Text('Editar'),
                            style: TextButton.styleFrom(
                              foregroundColor: _primary,
                              textStyle: const TextStyle(fontWeight: FontWeight.w900),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),

                      ...vm.itens.map((item) {
                        final limite = item.limite;
                        final gasto = item.gasto;
                        final pct = item.percentual;

                        final progressValue = limite <= 0 ? 0.0 : (gasto / limite).clamp(0.0, 1.0);
                        final corBarra = vm.corAlerta(pct);

                        final status = _statusLabel(pct, limite);
                        final statusColor = _statusColor(status);


                        final cat = catVm.categorias.where((c) => c.id == item.categoriaId).cast<dynamic?>().isEmpty
                            ? null
                            : catVm.categorias.firstWhere((c) => c.id == item.categoriaId);

                        final iconData = CategoryIconMapper.fromString(cat?.icone);

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 14),
                          child: _BudgetCard(
                            surface: surface,
                            border: border,
                            title: item.categoriaNome,
                            tag: status,
                            tagColor: statusColor,
                            amountLine: limite > 0
                                ? '${FormatacaoServico.moeda(gasto)} / ${FormatacaoServico.moeda(limite)}'
                                : '${FormatacaoServico.moeda(gasto)} / Não definido',
                            icon: iconData,
                            iconBg: Color(item.categoriaCor).withOpacity(0.10),
                            iconColor: Color(item.categoriaCor),
                            progressValue: progressValue,
                            progressColor: corBarra,
                            progressBg: isDark ? const Color(0xFF1E2A2D) : const Color(0xFFF3F4F6),
                            onTap: () => _abrirConfig(
                              categoriaId: item.categoriaId,
                              categoriaNome: item.categoriaNome,
                              limiteAtual: item.limite,
                            ),
                          ),
                        );
                      }),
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

  String _mesNome(int mes) {
    const nomes = [
      'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
      'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
    ];
    return nomes[(mes - 1).clamp(0, 11)];
  }

  String _statusLabel(double pct, double limite) {
    if (limite <= 0) return 'Normal';
    if (pct >= 100) return 'Excedido';
    if (pct >= 85) return 'Atenção';
    return 'Safe';
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Excedido':
        return const Color(0xFFFF6B6B);
      case 'Atenção':
        return const Color(0xFFFFB347);
      case 'Safe':
        return _primary;
      default:
        return const Color(0xFF618389);
    }
  }
}

class _TopHeaderOrcamento extends StatelessWidget {
  final String tituloPeriodo;
  final VoidCallback onPrev;
  final VoidCallback onNext;
  final bool isDark;
  final Color muted;

  const _TopHeaderOrcamento({
    required this.tituloPeriodo,
    required this.onPrev,
    required this.onNext,
    required this.isDark,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    final bg = (isDark ? const Color(0xFF101F22) : const Color(0xFFF6F8F8)).withOpacity(0.80);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
        child: Container(
          color: bg,
          padding: const EdgeInsets.fromLTRB(12, 14, 12, 10),
          child: Row(
            children: [
              _NavCircleButton(icon: Icons.chevron_left, onTap: onPrev),
              Expanded(
                child: Column(
                  children: [
                    Text(
                      tituloPeriodo,
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w900, height: 1.0),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'ORÇAMENTO MENSAL',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.6,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),
              _NavCircleButton(icon: Icons.chevron_right, onTap: onNext),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavCircleButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _NavCircleButton({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Icon(icon, size: 30),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final Color primary;
  final Color accent;
  final String totalDisponivel;
  final String gastoTotal;
  final String progressoPct;

  const _SummaryCard({
    required this.primary,
    required this.accent,
    required this.totalDisponivel,
    required this.gastoTotal,
    required this.progressoPct,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 170,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary, accent],
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.22),
            blurRadius: 22,
            offset: const Offset(0, 14),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            top: -40,
            right: -40,
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.10),
                shape: BoxShape.circle,
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(18),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Total Disponível',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: Colors.white)),
                const SizedBox(height: 10),
                Text(
                  totalDisponivel,
                  style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: Colors.white, height: 1.0),
                ),
                const Spacer(),
                Row(
                  children: [
                    Expanded(child: _SummaryItem(label: 'Gasto total', value: gastoTotal)),
                    Container(width: 1, height: 40, color: Colors.white.withOpacity(0.30)),
                    Expanded(child: _SummaryItem(label: 'Progresso', value: progressoPct, alignEnd: true)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryItem extends StatelessWidget {
  final String label;
  final String value;
  final bool alignEnd;

  const _SummaryItem({required this.label, required this.value, this.alignEnd = false});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: alignEnd ? CrossAxisAlignment.end : CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w900,
            color: Colors.white.withOpacity(0.85),
            letterSpacing: 0.8,
          ),
        ),
        const SizedBox(height: 6),
        Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: Colors.white)),
      ],
    );
  }
}

class _BudgetCard extends StatelessWidget {
  final Color surface;
  final Color border;

  final String title;
  final String tag;
  final Color tagColor;
  final String amountLine;

  final Color iconBg;
  final Color iconColor;
  final IconData icon;

  final double progressValue;
  final Color progressColor;
  final Color progressBg;

  final VoidCallback onTap;

  const _BudgetCard({
    required this.surface,
    required this.border,
    required this.title,
    required this.tag,
    required this.tagColor,
    required this.amountLine,
    required this.iconBg,
    required this.iconColor,
    required this.icon,
    required this.progressValue,
    required this.progressColor,
    required this.progressBg,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.10 : 0.06),
                blurRadius: 16,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Icon(icon, color: iconColor, size: 30),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        Text(tag, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: tagColor)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      amountLine,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: Color(0xFF618389)),
                    ),
                    const SizedBox(height: 12),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(999),
                      child: LinearProgressIndicator(
                        value: progressValue.clamp(0.0, 1.0),
                        minHeight: 8,
                        color: progressColor,
                        backgroundColor: progressBg,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Mapper (Categoria.icone é String no SQLite). [file:2]
class CategoryIconMapper {
  static final Map<String, IconData> iconMap = {
    'shoppingcart': Icons.shopping_cart_outlined,
    'restaurant': Icons.restaurant_outlined,
    'directionscar': Icons.directions_car_outlined,
    'home': Icons.home_outlined,
    'payments': Icons.payments_outlined,
    'medicalservices': Icons.medical_services_outlined,
    'fitnesscenter': Icons.fitness_center_outlined,
    'flight': Icons.flight_outlined,
    'school': Icons.school_outlined,
    'morehoriz': Icons.more_horiz,
    'category': Icons.category_outlined,
  };

  static IconData fromString(String? key) {
    final k = (key ?? '').trim().toLowerCase();
    return iconMap[k] ?? Icons.category_outlined;
  }
}
