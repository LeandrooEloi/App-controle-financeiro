import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/categoria.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../viewmodels/estado_ui.dart';
import 'categoria_form_view.dart';

import '../shared/app_icones_categoria.dart';

class CategoriaView extends StatefulWidget {
  const CategoriaView({super.key});

  @override
  State<CategoriaView> createState() => _CategoriaViewState();
}

class _CategoriaViewState extends State<CategoriaView> {
  // Stitch palette
  static const primary = Color(0xFF11B4D4);
  static const bgLight = Color(0xFFF6F8F8);
  static const bgDark = Color(0xFF101F22);

  int _filtroIndex = 0; // 0=tudo, 1=despesas, 2=receitas

  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<CategoriaViewModel>().carregar());
  }

  Future<void> _abrirNova(CategoriaViewModel vm) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CategoriaFormView()),
    );
    if (!mounted) return;
    if (ok == true) await vm.carregar();
  }

  Future<void> _abrirEditar(CategoriaViewModel vm, Categoria c) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => CategoriaFormView(categoriaEditar: c)),
    );
    if (!mounted) return;
    if (ok == true) await vm.carregar();
  }

  Future<void> _excluir(CategoriaViewModel vm, Categoria c) async {
    if (c.id == null) return;

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir categoria?'),
        content: const Text(
          'Ao excluir, as transações relacionadas serão removidas (cascade).',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (ok == true) {
      await vm.remover(c.id!);
    }
  }

  List<Categoria> _filtrar(List<Categoria> categorias) {
    if (_filtroIndex == 0) return categorias;

    if (_filtroIndex == 1) {
      // Despesas: despesa e ambos [file:2]
      return categorias.where((c) {
        final t = c.tipoPermitido.trim().toLowerCase();
        return t == 'despesa' || t == 'ambos' || t.contains('despesa') || t.contains('ambos');
      }).toList();
    }

    // Receitas: receita e ambos [file:2]
    return categorias.where((c) {
      final t = c.tipoPermitido.trim().toLowerCase();
      return t == 'receita' || t == 'ambos' || t.contains('receita') || t.contains('ambos');
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<CategoriaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final scaffoldBg = isDark ? bgDark : bgLight;
    final surface = isDark ? const Color(0xFF0F1F22) : Colors.white;
    final border = isDark ? const Color(0xFF1A2D31) : const Color(0xFFE5E7EB);
    final text = isDark ? Colors.white : const Color(0xFF111718);
    final muted = isDark ? Colors.white60 : const Color(0xFF618389);

    return Scaffold(
      backgroundColor: scaffoldBg,
      floatingActionButton: FloatingActionButton(
        onPressed: () => _abrirNova(vm),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        elevation: 10,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(999)),
        child: const Icon(Icons.add, size: 32),
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Top app bar com blur (igual HTML)
            ClipRect(
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                  decoration: BoxDecoration(
                    color: scaffoldBg.withOpacity(0.80),
                    border: Border(bottom: BorderSide(color: border)),
                  ),
                  child: Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.pop(context),
                        borderRadius: BorderRadius.circular(999),
                        child: SizedBox(
                          height: 44,
                          width: 44,
                          child: Icon(Icons.arrow_back_ios_new, color: text, size: 20),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Categorias',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w900,
                            color: text,
                          ),
                        ),
                      ),
                      /*SizedBox(
                        height: 44,
                        width: 44,
                        child: IconButton(
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('Busca: em breve')),
                            );
                          },
                          icon: Icon(Icons.search, color: text),
                          tooltip: 'Buscar',
                        ),
                      ),*/
                    ],
                  ),
                ),
              ),
            ),

            // Chips Tudo / Despesas / Receitas (igual HTML)
            SizedBox(
              height: 62,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
                scrollDirection: Axis.horizontal,
                children: [
                  _ChipFiltro(
                    label: 'Tudo',
                    selected: _filtroIndex == 0,
                    primary: primary,
                    isDark: isDark,
                    onTap: () => setState(() => _filtroIndex = 0),
                  ),
                  const SizedBox(width: 10),
                  _ChipFiltro(
                    label: 'Despesas',
                    selected: _filtroIndex == 1,
                    primary: primary,
                    isDark: isDark,
                    onTap: () => setState(() => _filtroIndex = 1),
                  ),
                  const SizedBox(width: 10),
                  _ChipFiltro(
                    label: 'Receitas',
                    selected: _filtroIndex == 2,
                    primary: primary,
                    isDark: isDark,
                    onTap: () => setState(() => _filtroIndex = 2),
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
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: Center(
                        child: Text(vm.erro ?? 'Erro', style: TextStyle(color: text)),
                      ),
                    );
                  }

                  if (vm.estado == EstadoUi.vazio) {
                    return Center(
                      child: Text(
                        'Nenhuma categoria. Crie a primeira.',
                        style: TextStyle(color: muted),
                      ),
                    );
                  }

                  final lista = _filtrar(vm.categorias);

                  if (lista.isEmpty) {
                    return Center(
                      child: Text('Nenhuma categoria aqui.', style: TextStyle(color: muted)),
                    );
                  }

                  return ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 110),
                    itemCount: lista.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final c = lista[i];
                      return _CategoriaCardStitch(
                        categoria: c,
                        surface: surface,
                        border: border,
                        text: text,
                        muted: muted,
                        primary: primary,
                        onTap: () => _abrirEditar(vm, c),
                        onLongPress: () => _excluir(vm, c),
                      );
                    },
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

class _ChipFiltro extends StatelessWidget {
  final String label;
  final bool selected;
  final Color primary;
  final bool isDark;
  final VoidCallback onTap;

  const _ChipFiltro({
    required this.label,
    required this.selected,
    required this.primary,
    required this.isDark,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final bg = selected ? primary : (isDark ? const Color(0xFF1A2D31) : Colors.white);
    final fg = selected ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF6B7280));
    final border = isDark ? const Color(0xFF223B40) : const Color(0xFFF1F5F9);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: selected ? null : Border.all(color: border),
        ),
        child: Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: fg),
        ),
      ),
    );
  }
}

class _CategoriaCardStitch extends StatelessWidget {
  final Categoria categoria;

  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final Color primary;

  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const _CategoriaCardStitch({
    required this.categoria,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.primary,
    required this.onTap,
    required this.onLongPress,
  });

  String _labelTipo(String tipo) {
    final t = tipo.trim().toLowerCase();
    if (t.contains('receita')) return 'Receita';
    if (t.contains('despesa')) return 'Despesa';
    return 'Ambos';
  }

  @override
  Widget build(BuildContext context) {
    final cor = Color(categoria.cor);
    final tipoLabel = _labelTipo(categoria.tipoPermitido);

    final badgeText = categoria.ehFixa ? 'Fixa' : 'Variável';
    final badgeBg = categoria.ehFixa
        ? primary.withOpacity(0.10)
        : const Color(0xFFA78BFA).withOpacity(0.12);
    final badgeFg = categoria.ehFixa ? primary : const Color(0xFFA78BFA);

    // Ícone REAL persistido em Categoria.icone (TEXT) [file:2]
    final iconData = AppIconesCategoria.fromKey(categoria.icone);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        onLongPress: onLongPress,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(
                  Theme.of(context).brightness == Brightness.dark ? 0.18 : 0.05,
                ),
                blurRadius: 18,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: cor.withOpacity(0.12),
                  shape: BoxShape.circle,
                ),
                alignment: Alignment.center,
                child: Icon(iconData, color: cor, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      categoria.nome,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w900,
                        color: text,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Text(
                          tipoLabel,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: muted,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          width: 4,
                          height: 4,
                          decoration: BoxDecoration(
                            color: muted.withOpacity(0.5),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: badgeBg,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            badgeText.toUpperCase(),
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 1.0,
                              color: badgeFg,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, color: muted.withOpacity(0.6)),
            ],
          ),
        ),
      ),
    );
  }
}
