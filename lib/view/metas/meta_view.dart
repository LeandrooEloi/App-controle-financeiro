import 'dart:ui';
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
  static const _primary = Color(0xFF11B4D4);
  static const _purple = Color(0xFF9333EA);

  static const _bgLight = Color(0xFFF6F8F8);
  static const _bgDark = Color(0xFF101F22);
  static const _textLight = Color(0xFF111718);

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<MetaViewModel>().carregar());
  }

  Future<void> _novaMeta(BuildContext context) async {
    final vm = context.read<MetaViewModel>();
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const MetaFormView()),
    );
    if (ok == true && mounted) await vm.carregar();
  }

  Future<void> _editarMeta(BuildContext context, meta) async {
    final vm = context.read<MetaViewModel>();
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => MetaFormView(metaEditar: meta)),
    );
    if (ok == true && mounted) await vm.carregar();
  }

  Future<void> _acoesLongPress(BuildContext context, MetaViewModel vm, meta) async {
    final acao = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.check_circle_outline),
              title: const Text('Marcar como concluída'),
              onTap: () => Navigator.pop(context, 'concluir'),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline),
              title: const Text('Excluir'),
              onTap: () => Navigator.pop(context, 'excluir'),
            ),
            const SizedBox(height: 10),
          ],
        ),
      ),
    );

    if (!mounted) return;

    if (acao == 'concluir' && meta.id != null) {
      await vm.concluir(meta.id!);
    } else if (acao == 'excluir' && meta.id != null) {
      await vm.remover(meta.id!);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<MetaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? _bgDark : _bgLight;
    final surface = isDark ? const Color(0xFF1A2D30) : Colors.white; // igual HTML
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEEF2F2);
    final muted = isDark ? Colors.grey[400]! : const Color(0xFF618389);
    final textColor = isDark ? Colors.white : _textLight;

    // Total acumulado no header
    final totalAcumulado = vm.metas.fold<double>(0, (acc, m) => acc + (m.valorAtual));

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _HeaderMetas(
                  title: 'Minhas Metas',
                  subtitle: 'Total acumulado: ${FormatacaoServico.moeda(totalAcumulado)}',
                  primary: _primary,
                  onBack: () => Navigator.pop(context),
                  onRefresh: vm.carregar,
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
                                Text(vm.erro ?? 'Erro ao carregar.', style: TextStyle(color: textColor)),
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
                        return Center(child: Text('Nenhuma meta ativa.', style: TextStyle(color: textColor)));
                      }

                      // Estatísticas “Desempenho Geral”
                      final metasAtivas = vm.metas.length;
                      final mediaMensal = _mediaMensalAprox(vm.metas);

                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
                        children: [
                          ...vm.metas.map((m) {
                            final pct = (m.progresso * 100).round().clamp(0, 999);
                            final concluida = m.progresso >= 1.0;

                            final accent = concluida ? const Color(0xFF22C55E) : _accentForMeta(m.nome);
                            final icon = concluida ? Icons.check_circle : _iconForMeta(m.nome);

                            final desc = (m.descricao?.trim().isNotEmpty ?? false)
                                ? m.descricao!.trim()
                                : _fallbackDescricao(m.nome);

                            return _GoalCard(
                              title: m.nome,
                              subtitle: desc,
                              progressPct: pct,
                              current: m.valorAtual,
                              target: m.valorAlvo,
                              dueLabel: _mesAnoLabel(m.dataAlvo),
                              icon: icon,
                              accent: accent,
                              surface: surface,
                              border: border,
                              muted: muted,
                              textColor: textColor,
                              isDark: isDark,
                              onTap: () => _editarMeta(context, m),
                              onLongPress: () => _acoesLongPress(context, vm, m),
                            );
                          }),

                          const SizedBox(height: 6),

                          Text(
                            'Desempenho Geral',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: textColor),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: _StatCard(
                                  title: 'MÉDIA MENSAL',
                                  value: FormatacaoServico.moeda(mediaMensal),
                                  accent: _primary,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _StatCard(
                                  title: 'METAS ATIVAS',
                                  value: metasAtivas.toString().padLeft(2, '0'),
                                  accent: _purple,
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),

            // FAB
            Positioned(
              right: 16,
              bottom: 18,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Material(
                  color: _primary,
                  shape: const CircleBorder(),
                  elevation: 10,
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: () => _novaMeta(context),
                    child: const Icon(Icons.add, color: Colors.white, size: 30),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Aproximação (não temos aporte mensal no modelo): usa total atual / quantidade de metas ativas.
  double _mediaMensalAprox(List metas) {
    if (metas.isEmpty) return 0;
    final total = metas.fold<double>(0, (acc, m) => acc + (m.valorAtual as double));
    return total / metas.length;
  }

  Color _accentForMeta(String name) {
    final n = name.toLowerCase();
    if (n.contains('viagem') || n.contains('europa')) return _primary;
    if (n.contains('carro') || n.contains('veículo') || n.contains('veiculo')) return _purple;
    if (n.contains('reserva') || n.contains('emerg')) return const Color(0xFFF97316); // orange
    return _primary;
  }

  IconData _iconForMeta(String name) {
    final n = name.toLowerCase();
    if (n.contains('viagem') || n.contains('europa')) return Icons.flight_takeoff;
    if (n.contains('carro') || n.contains('veículo') || n.contains('veiculo')) return Icons.directions_car;
    if (n.contains('reserva') || n.contains('emerg')) return Icons.home;
    if (n.contains('iphone') || n.contains('phone') || n.contains('celular')) return Icons.smartphone;
    return Icons.flag;
  }

  String _fallbackDescricao(String name) {
    final n = name.toLowerCase();
    if (n.contains('viagem') || n.contains('europa')) return 'Férias de verão';
    if (n.contains('carro') || n.contains('veículo') || n.contains('veiculo')) return 'Entrada do veículo';
    if (n.contains('reserva') || n.contains('emerg')) return 'Segurança financeira';
    return 'Objetivo financeiro';
  }

  String _mesAnoLabel(DateTime d) {
    const nomes = [
      'Jan', 'Fev', 'Mar', 'Abr', 'Mai', 'Jun',
      'Jul', 'Ago', 'Set', 'Out', 'Nov', 'Dez',
    ];
    final m = nomes[(d.month - 1).clamp(0, 11)];
    return '$m ${d.year}';
  }
}

/* ---------------- HEADER ---------------- */

class _HeaderMetas extends StatelessWidget {
  final String title;
  final String subtitle;
  final Color primary;
  final VoidCallback onBack;
  final VoidCallback onRefresh;

  const _HeaderMetas({
    required this.title,
    required this.subtitle,
    required this.primary,
    required this.onBack,
    required this.onRefresh,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = (isDark ? const Color(0xFF101F22) : const Color(0xFFF6F8F8)).withOpacity(0.85);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 14),
          color: bg,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: onBack,
                    icon: Icon(Icons.arrow_back_ios, size: 18, color: isDark ? Colors.white : const Color(0xFF111718)),
                  ),
                  const Spacer(),


                ],
              ),
              Text(
                title,
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                  color: isDark ? Colors.white : const Color(0xFF111718),
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: isDark ? Colors.grey[400] : const Color(0xFF618389)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* ---------------- GOAL CARD ---------------- */

class _GoalCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final int progressPct;
  final double current;
  final double target;
  final String dueLabel;
  final IconData icon;

  final Color accent;
  final Color surface;
  final Color border;
  final Color muted;
  final Color textColor;
  final bool isDark;

  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _GoalCard({
    required this.title,
    required this.subtitle,
    required this.progressPct,
    required this.current,
    required this.target,
    required this.dueLabel,
    required this.icon,
    required this.accent,
    required this.surface,
    required this.border,
    required this.muted,
    required this.textColor,
    required this.isDark,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final pct = (progressPct / 100).clamp(0.0, 1.0);

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          onLongPress: onLongPress,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.22 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 48,
                      height: 48,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: accent, size: 26),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontWeight: FontWeight.w900, fontSize: 18, color: textColor),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            subtitle,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: muted),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        '$progressPct%',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w900,
                          color: accent,
                          letterSpacing: 0.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Text(
                      '${FormatacaoServico.moeda(current)} ',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: textColor),
                    ),
                    Text(
                      '/ ${FormatacaoServico.moeda(target)}',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: muted),
                    ),
                    const Spacer(),
                    Row(
                      children: [
                        Icon(Icons.calendar_month, size: 16, color: muted),
                        const SizedBox(width: 4),
                        Text(dueLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: muted)),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: Stack(
                    children: [
                      Container(
                        height: 10,
                        color: isDark ? const Color(0xFF2C3B3E) : const Color(0xFFDBE4E6),
                      ),
                      LayoutBuilder(
                        builder: (context, c) {
                          return Container(
                            height: 10,
                            width: c.maxWidth * pct,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(999),
                              boxShadow: [
                                BoxShadow(
                                  color: accent.withOpacity(0.45),
                                  blurRadius: 10,
                                  offset: const Offset(0, 0),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ---------------- STATS ---------------- */

class _StatCard extends StatelessWidget {
  final String title;
  final String value;
  final Color accent;
  final bool isDark;

  const _StatCard({
    required this.title,
    required this.value,
    required this.accent,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bg = accent.withOpacity(isDark ? 0.16 : 0.08);
    final bd = accent.withOpacity(0.22);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: bd),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w900,
              letterSpacing: 0.8,
              color: isDark ? Colors.grey[300] : const Color(0xFF618389),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w900,
              color: accent,
            ),
          ),
        ],
      ),
    );
  }
}
