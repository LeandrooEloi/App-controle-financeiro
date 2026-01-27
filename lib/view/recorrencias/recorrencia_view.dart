import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../models/recorrencia.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/recorrencia_viewmodel.dart';
import 'recorrencia_form_view.dart';

class RecorrenciaView extends StatefulWidget {
  const RecorrenciaView({super.key});

  @override
  State<RecorrenciaView> createState() => _RecorrenciaViewState();
}

class _RecorrenciaViewState extends State<RecorrenciaView> {
  static const _primary = Color(0xFF11B4D4);

  /// null = Todos, 'despesa' = só despesas, 'receita' = só receitas
  String? _filtroTipo;

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<RecorrenciaViewModel>().carregar()); // [file:2]
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<RecorrenciaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const bgLight = Color(0xFFF6F8F8);
    const bgDark = Color(0xFF101F22);
    final bg = isDark ? bgDark : bgLight;

    final listaFiltrada = _aplicarFiltroTipo(vm.recorrencias, _filtroTipo); // [file:2]

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBarGlass(
                  title: 'Transações Recorrentes',
                  onBack: () => Navigator.pop(context),
                ),

                // Chips (agora Despesas/Receitas funcionam)
                SizedBox(
                  height: 62,
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
                    scrollDirection: Axis.horizontal,
                    children: [
                      _ChipHtml(
                        text: 'Todos',
                        selected: _filtroTipo == null,
                        primary: _primary,
                        isDark: isDark,
                        onTap: () => setState(() => _filtroTipo = null),
                      ),
                      const SizedBox(width: 12),
                      _ChipHtml(
                        text: 'Despesas',
                        selected: _filtroTipo == 'despesa',
                        primary: _primary,
                        isDark: isDark,
                        onTap: () => setState(() => _filtroTipo = 'despesa'),
                      ),
                      const SizedBox(width: 12),
                      _ChipHtml(
                        text: 'Receitas',
                        selected: _filtroTipo == 'receita',
                        primary: _primary,
                        isDark: isDark,
                        onTap: () => setState(() => _filtroTipo = 'receita'),
                      ),
                      const SizedBox(width: 12),

                      // Filtro real do ViewModel (ativas/inativas)
                      _ChipHtml(
                        text: 'Ativos',
                        selected: vm.filtroAtivas == true,
                        primary: _primary,
                        isDark: isDark,
                        onTap: () => vm.setFiltroAtivas(true), // [file:2]
                      ),
                      const SizedBox(width: 12),
                      _ChipHtml(
                        text: 'Inativos',
                        selected: vm.filtroAtivas == false,
                        primary: _primary,
                        isDark: isDark,
                        onTap: () => vm.setFiltroAtivas(false), // [file:2]
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Builder(
                    builder: (_) {
                      if (vm.estado == EstadoUi.carregando) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (vm.estado == EstadoUi.erro) {
                        return Center(child: Text(vm.erro ?? 'Erro')); // [file:2]
                      }

                      // vazio considerando seu filtro de chips (Todos/Despesas/Receitas)
                      if (vm.estado == EstadoUi.vazio || listaFiltrada.isEmpty) {
                        return const Center(child: Text('Nenhuma recorrência.'));
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 110),
                        itemCount: listaFiltrada.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (_, i) {
                          final r = listaFiltrada[i];

                          final meta = _CardMeta.fromRecorrencia(r, isDark);
                          final proxima = FormatacaoServico.dataCurta(r.proximaExecucao); // [file:2]

                          return _RecorrenciaCardHtml(
                            isDark: isDark,
                            primary: _primary,
                            meta: meta,
                            tipoLabel: r.tipo.toLowerCase(), // no model é obrigatório [file:2]
                            titulo: r.descricao ?? '(Sem descrição)',
                            regraLabel: _regraLabel(r.regra),
                            proximaLabel: r.ativa ? 'Próximo: $proxima' : 'Pausado',
                            valor: r.valor,
                            ativa: r.ativa,
                            onToggleAtiva: (v) => vm.toggleAtiva(r, v), // [file:2]
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => RecorrenciaFormView(edicao: r)),
                              );
                            },
                            onExcluir: () => vm.excluir(r.id!), // [file:2]
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),

            // FAB
            Positioned(
              right: 16,
              bottom: 20,
              child: SizedBox(
                width: 56,
                height: 56,
                child: Material(
                  color: _primary,
                  borderRadius: BorderRadius.circular(16),
                  elevation: 8,
                  child: InkWell(
                    borderRadius: BorderRadius.circular(16),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const RecorrenciaFormView()),
                      );
                      if (!mounted) return;
                      await context.read<RecorrenciaViewModel>().carregar(); // [file:2]
                    },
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

  static List<Recorrencia> _aplicarFiltroTipo(List<Recorrencia> lista, String? filtroTipo) {
    if (filtroTipo == null) return lista;
    final f = filtroTipo.trim().toLowerCase();
    return lista.where((r) => r.tipo.trim().toLowerCase() == f).toList(); // [file:2]
  }

  static String _regraLabel(String? regra) {
    final r = (regra ?? '').toLowerCase();
    if (r.isEmpty) return '-';
    if (r == 'mensal') return 'Mensal';
    if (r == 'semanal') return 'Semanal';
    if (r == 'quinzenal') return 'Quinzenal';
    if (r == 'personalizado') return 'A cada X dias';
    return regra!;
  }
}

/* ---------------------------- TopBar ---------------------------- */

class _TopBarGlass extends StatelessWidget {
  final String title;
  final VoidCallback onBack;

  const _TopBarGlass({required this.title, required this.onBack});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const bgLight = Color(0xFFF6F8F8);
    const bgDark = Color(0xFF101F22);

    final bg = (isDark ? bgDark : bgLight).withOpacity(0.85);
    final border = isDark ? const Color(0xFF2D4348) : const Color(0xFFE2E8F0);

    final text = isDark ? Colors.white : const Color(0xFF111718);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(10, 10, 10, 8),
          decoration: BoxDecoration(
            color: bg,
            border: Border(bottom: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_ios_new, size: 18, color: text),
                style: IconButton.styleFrom(shape: const CircleBorder()),
              ),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: text),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              const SizedBox(width: 8), // removido o ícone de busca
            ],
          ),
        ),
      ),
    );
  }
}

/* ----------------------------- Chips ---------------------------- */

class _ChipHtml extends StatelessWidget {
  final String text;
  final bool selected;
  final VoidCallback onTap;
  final Color primary;
  final bool isDark;

  const _ChipHtml({
    required this.text,
    required this.selected,
    required this.onTap,
    required this.primary,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final bgSelected = primary;
    final fgSelected = Colors.white;

    final bgUnselected = isDark ? const Color(0xFF1A2D31) : Colors.white;
    final fgUnselected = isDark ? Colors.grey[400] : const Color(0xFF618389);
    final border = isDark ? Colors.white.withOpacity(0.10) : Colors.black.withOpacity(0.05);

    final bg = selected ? bgSelected : bgUnselected;
    final fg = selected ? fgSelected : fgUnselected;

    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: selected ? null : Border.all(color: border),
          ),
          child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: fg)),
        ),
      ),
    );
  }
}

/* ----------------------------- Card ----------------------------- */

class _CardMeta {
  final Color iconBg;
  final Color iconFg;
  final IconData icon;

  const _CardMeta({required this.iconBg, required this.iconFg, required this.icon});

  factory _CardMeta.fromRecorrencia(Recorrencia r, bool isDark) {
    final regra = (r.regra).toLowerCase(); // obrigatório no model [file:2]
    final tipo = (r.tipo).toLowerCase(); // obrigatório no model [file:2]

    final isReceita = tipo == 'receita';

    if (isReceita) {
      return _CardMeta(
        iconBg: isDark ? const Color(0x3311B4D4) : const Color(0x1A11B4D4),
        iconFg: const Color(0xFF11B4D4),
        icon: Icons.payments,
      );
    }

    if (regra.contains('mensal')) {
      return _CardMeta(
        iconBg: isDark ? const Color(0x33A78BFA) : const Color(0x1AA78BFA),
        iconFg: const Color(0xFFA78BFA),
        icon: Icons.home,
      );
    }

    if (regra.contains('seman')) {
      return _CardMeta(
        iconBg: isDark ? const Color(0x3311B4D4) : const Color(0x1A11B4D4),
        iconFg: const Color(0xFF11B4D4),
        icon: Icons.fitness_center,
      );
    }

    return _CardMeta(
      iconBg: isDark ? const Color(0x3311B4D4) : const Color(0x1A11B4D4),
      iconFg: const Color(0xFF11B4D4),
      icon: Icons.sync,
    );
  }
}

class _RecorrenciaCardHtml extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final _CardMeta meta;

  final String tipoLabel;
  final String regraLabel;
  final String titulo;
  final String proximaLabel;

  final double valor;
  final bool ativa;

  final ValueChanged<bool> onToggleAtiva;
  final VoidCallback onTap;
  final VoidCallback onExcluir;

  const _RecorrenciaCardHtml({
    required this.isDark,
    required this.primary,
    required this.meta,
    required this.tipoLabel,
    required this.regraLabel,
    required this.titulo,
    required this.proximaLabel,
    required this.valor,
    required this.ativa,
    required this.onToggleAtiva,
    required this.onTap,
    required this.onExcluir,
  });

  @override
  Widget build(BuildContext context) {
    final surface = isDark ? const Color(0xFF1A2D31) : Colors.white;
    final border = isDark ? Colors.white.withOpacity(0.05) : Colors.black.withOpacity(0.05);
    final shadow = Colors.black.withOpacity(isDark ? 0.10 : 0.03);

    final text = isDark ? Colors.white : const Color(0xFF111718);
    final muted = isDark ? Colors.grey[400] : const Color(0xFF618389);

    final isReceita = tipoLabel == 'receita';
    final tipoCor = isReceita ? primary : const Color(0xFFF87171);
    final tipoTxt = isReceita ? 'Receita' : 'Despesa';

    final valorPrefix = isReceita ? '+ ' : '- ';
    final valorCor = isReceita ? primary : text;

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(color: shadow, blurRadius: 20, offset: const Offset(0, 4)),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: meta.iconBg,
                  shape: BoxShape.circle,
                ),
                child: Icon(meta.icon, color: meta.iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          tipoTxt.toUpperCase(),
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w900,
                            letterSpacing: 0.8,
                            color: tipoCor,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(color: Colors.grey[300], shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 10),
                        Text(regraLabel, style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: muted)),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      titulo,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: text),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 3),
                    Text(proximaLabel, style: TextStyle(fontSize: 13, color: muted)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${valorPrefix}R\$ ${valor.toStringAsFixed(2).replaceAll('.', ',')}',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: valorCor),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Switch(
                        value: ativa,
                        onChanged: onToggleAtiva,
                        activeTrackColor: primary,
                        activeColor: Colors.white,
                      ),
                      IconButton(
                        onPressed: onExcluir,
                        tooltip: 'Excluir',
                        icon: Icon(Icons.delete_outline, color: muted),
                        visualDensity: VisualDensity.compact,
                      ),
                    ],
                  )
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
