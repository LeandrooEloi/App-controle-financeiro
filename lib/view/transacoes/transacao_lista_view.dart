import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/categoria.dart';
import '../../models/transacao.dart'; // TransacaoComCategoria [file:2]
import '../../services/formatacao_servico.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/transacao_viewmodel.dart';
import '../shared/app_icones_categoria.dart'; // use o mesmo helper do app

import 'transacao_form_view.dart';

class TransacaoListaView extends StatefulWidget {
  const TransacaoListaView({super.key});

  @override
  State<TransacaoListaView> createState() => _TransacaoListaViewState();
}

class _TransacaoListaViewState extends State<TransacaoListaView> {
  // Mantive seu primary antigo aqui (se quiser, dá para mudar para 0xFF11B4D4 igual Home).
  static const primary = Color(0xFF11B4D4);

  @override
  void initState() {
    super.initState();

    Future.microtask(() async {
      if (!mounted) return;
      await context.read<CategoriaViewModel>().carregar();
      if (!mounted) return;
      await context.read<TransacaoViewModel>().carregar();
    });
  }

  Future<void> _abrirFormNova() async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const TransacaoFormView()),
    );

    if (ok == true && mounted) {
      await context.read<TransacaoViewModel>().carregar();
    }
  }

  Future<void> _abrirFormEditar(TransacaoViewModel vm, Transacao t) async {
    final ok = await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => TransacaoFormView(transacaoEditar: t)),
    );

    if (ok == true && mounted) {
      await vm.carregar();
    }
  }

  Future<void> _confirmarExcluir(TransacaoViewModel vm, int id) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Excluir?'),
        content: const Text('Deseja excluir esta transação?'),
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
      await vm.remover(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<TransacaoViewModel>();
    final catVm = context.watch<CategoriaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Paleta (igual ao HTML)
    const bgLight = Color(0xFFF6F8F8);
    const bgDark = Color(0xFF101F22);
    final scaffoldBg = isDark ? bgDark : bgLight;
    final surface = isDark ? const Color(0xFF1A2D31) : Colors.white;
    final border = isDark ? const Color(0xFF2D4348) : const Color(0xFFE2E8F0);
    final muted = isDark ? const Color(0xFF94ADB2) : const Color(0xFF618389);
    final text = isDark ? Colors.white : const Color(0xFF111718);

    return Scaffold(
      backgroundColor: scaffoldBg,
      floatingActionButton: FloatingActionButton(
        onPressed: _abrirFormNova,
        backgroundColor: primary,
        foregroundColor: Colors.white,
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            _TopBarTransacoes(
              title: 'Transações',
              onSearch: () {
                // opcional: abrir busca
              },
              onTune: () async {
                // opcional: abrir modal de filtros avançados
              },
              text: text,
            ),

            // Chips (mês/categoria/tipo) – seu widget existente, só com padding/posição ajustados
            Padding(
              padding: const EdgeInsets.only(top: 6, bottom: 10),
              child: _FiltrosStitch(
                mes: vm.mes,
                ano: vm.ano,
                tipo: vm.filtroTipo,
                categoriaId: vm.filtroCategoriaId,
                categorias: catVm.categorias,
                onMesAnoChanged: (m, a) => vm.setMesAno(m, a),
                onTipoChanged: (t) => vm.setFiltroTipo(t),
                onCategoriaChanged: (c) => vm.setFiltroCategoria(c),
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
                      child: _EstadoVazioOuErro(
                        titulo: 'Erro ao carregar',
                        subtitulo: vm.erro ?? 'Tente novamente.',
                        onRetry: vm.carregar,
                      ),
                    );
                  }

                  if (vm.estado == EstadoUi.vazio || vm.itens.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(16),
                      child: _EstadoVazioOuErro(
                        titulo: 'Nenhuma transação',
                        subtitulo: 'Não há transações no período/filtro selecionado.',
                        onRetry: vm.carregar,
                      ),
                    );
                  }

                  final grupos = _agruparPorDia(vm.itens);

                  return ListView.builder(
                    padding: const EdgeInsets.fromLTRB(0, 6, 0, 110),
                    itemCount: grupos.length,
                    itemBuilder: (_, i) {
                      final g = grupos[i];
                      return _GrupoDia(
                        label: g.label,
                        itens: g.itens,
                        surface: surface,
                        border: border,
                        muted: muted,
                        text: text,
                        isDark: isDark,
                        onTapItem: (item) => _abrirFormEditar(vm, item.toTransacao()),
                        onLongPressItem: (item) => item.id == null ? null : () { _confirmarExcluir(vm, item.id!); },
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

/* ------------------------- TopBar (HTML) ------------------------- */

class _TopBarTransacoes extends StatelessWidget {
  final String title;
  final VoidCallback onSearch;
  final VoidCallback onTune;
  final Color text;

  const _TopBarTransacoes({
    required this.title,
    required this.onSearch,
    required this.onTune,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: (isDark ? const Color(0xFF101F22) : const Color(0xFFF6F8F8)).withOpacity(0.85),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
        child: Row(
          children: [
            /*IconButton(
              onPressed: onSearch,
              icon: Icon(Icons.search, color: text),
              tooltip: 'Buscar',
            ),*/
            Expanded(
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: text,
                  fontSize: 18,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            /*IconButton(
              onPressed: onTune,
              icon: Icon(Icons.tune, color: text),
              tooltip: 'Filtros',
            ),*/
          ],
        ),
      ),
    );
  }
}

/* --------------------- Agrupamento por dia --------------------- */

class _DiaGrupo {
  final String label;
  final List<TransacaoComCategoria> itens;
  const _DiaGrupo(this.label, this.itens);
}

List<_DiaGrupo> _agruparPorDia(List<TransacaoComCategoria> itens) {
  final out = <_DiaGrupo>[];

  final now = DateTime.now();
  final hoje0 = DateTime(now.year, now.month, now.day);

  DateTime? atualDia0;
  final buffer = <TransacaoComCategoria>[];

  void flush() {
    if (buffer.isEmpty || atualDia0 == null) return;
    out.add(_DiaGrupo(_labelDia(atualDia0!, hoje0), List.of(buffer)));
    buffer.clear();
  }

  for (final t in itens) {
    final d0 = DateTime(t.data.year, t.data.month, t.data.day);
    if (atualDia0 == null) {
      atualDia0 = d0;
      buffer.add(t);
      continue;
    }
    if (d0 != atualDia0) {
      flush();
      atualDia0 = d0;
      buffer.add(t);
    } else {
      buffer.add(t);
    }
  }

  flush();
  return out;
}

String _labelDia(DateTime dia0, DateTime hoje0) {
  final diff = hoje0.difference(dia0).inDays;

  if (diff == 0) return 'Hoje, ${_diaMesExtenso(dia0)}';
  if (diff == 1) return 'Ontem, ${_diaMesExtenso(dia0)}';

  // Ex: "Seg, 22 de Outubro"
  const semana = ['Seg', 'Ter', 'Qua', 'Qui', 'Sex', 'Sáb', 'Dom'];
  final wd = semana[(dia0.weekday - 1).clamp(0, 6)];
  return '$wd, ${_diaMesExtenso(dia0)}';
}

String _diaMesExtenso(DateTime d) {
  const meses = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  ];
  return '${d.day} de ${meses[(d.month - 1).clamp(0, 11)]}';
}

String _horaCurta(DateTime d) {
  final hh = d.hour.toString().padLeft(2, '0');
  final mm = d.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

class _GrupoDia extends StatelessWidget {
  final String label;
  final List<TransacaoComCategoria> itens;

  final Color surface;
  final Color border;
  final Color muted;
  final Color text;
  final bool isDark;

  final void Function(TransacaoComCategoria item) onTapItem;
  final VoidCallback? Function(TransacaoComCategoria item) onLongPressItem;

  const _GrupoDia({
    required this.label,
    required this.itens,
    required this.surface,
    required this.border,
    required this.muted,
    required this.text,
    required this.isDark,
    required this.onTapItem,
    required this.onLongPressItem,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // “sticky” fake (fica igual visualmente; sticky real exigiria CustomScrollView+Sliver)
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 6),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              label.toUpperCase(),
              style: TextStyle(
                color: muted,
                fontSize: 11,
                fontWeight: FontWeight.w900,
                letterSpacing: 1.3,
              ),
            ),
          ),
        ),

        for (final t in itens) ...[
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: _TransacaoCardHtml(
              item: t,
              surface: surface,
              border: border,
              text: text,
              muted: muted,
              isDark: isDark,
              onTap: () => onTapItem(t),
              onLongPress: onLongPressItem(t),
            ),
          ),
        ],
      ],
    );
  }
}

/* -------------------------- Card (HTML) -------------------------- */

class _TransacaoCardHtml extends StatelessWidget {
  final TransacaoComCategoria item;

  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final bool isDark;

  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  const _TransacaoCardHtml({
    required this.item,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.isDark,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    final tipo = item.tipo.trim().toLowerCase();
    final isDespesa = tipo == 'despesa';

    // Ícone e cor VINDOS DA CATEGORIA (JOIN: categoriaicone/categoriacor) [file:2]
    final icon = AppIconesCategoria.fromKey(item.iconeCategoria);
    final corCat = Color(item.corCategoria ?? 0xFF9E9E9E);

    final titulo = (item.descricao ?? '').trim().isNotEmpty
        ? item.descricao!.trim()
        : (item.nomeCategoria ?? 'Sem descrição');

    final nomeCat = item.nomeCategoria ?? 'Sem categoria';
    final subt = '$nomeCat • ${_horaCurta(item.data)}';

    final valorFmt = FormatacaoServico.moeda(item.valor);
    final valor = isDespesa ? '- $valorFmt' : '+ $valorFmt';

    final valorCor = isDespesa ? const Color(0xFFF44336) : const Color(0xFF4CAF50);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: Colors.transparent),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.12 : 0.06),
                blurRadius: 14,
                offset: const Offset(0, 6),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: corCat.withOpacity(0.10),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: corCat),
              ),
              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titulo,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontWeight: FontWeight.w900,
                        fontSize: 16,
                        color: text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subt,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: muted,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 12),
              Text(
                valor,
                style: TextStyle(
                  color: valorCor,
                  fontWeight: FontWeight.w900,
                  fontSize: 15,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/* --------------------- Seus filtros (mantidos) --------------------- */

class _FiltrosStitch extends StatelessWidget {
  static const primary = Color(0xFF11B4D4);

  final int mes;
  final int ano;
  final String? tipo; // null/todos, 'receita', 'despesa'
  final int? categoriaId;
  final List<Categoria> categorias;

  final Future<void> Function(int mes, int ano) onMesAnoChanged;
  final Future<void> Function(String? tipo) onTipoChanged;
  final Future<void> Function(int? categoriaId) onCategoriaChanged;

  const _FiltrosStitch({
    required this.mes,
    required this.ano,
    required this.tipo,
    required this.categoriaId,
    required this.categorias,
    required this.onMesAnoChanged,
    required this.onTipoChanged,
    required this.onCategoriaChanged,
  });

  static const _meses = <String>[
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro',
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final chipBg = isDark ? const Color(0xFF1A2D31) : Colors.white;
    final border = isDark ? const Color(0xFF2D4348) : const Color(0xFFE2E8F0);

    final anos = List.generate(5, (i) => DateTime.now().year - 2 + i);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Ano
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, i) {
              final y = anos[i];
              final selected = y == ano;

              return InkWell(
                onTap: () => onMesAnoChanged(mes, y),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 18),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? primary : chipBg,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: selected ? Colors.transparent : border),
                  ),
                  child: Text(
                    '$y',
                    style: TextStyle(
                      fontWeight: FontWeight.w800,
                      color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemCount: anos.length,
          ),
        ),

        const SizedBox(height: 10),

        // Mês
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemBuilder: (_, i) {
              final m = i + 1;
              final selected = m == mes;

              return InkWell(
                onTap: () => onMesAnoChanged(m, ano),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: selected ? primary : chipBg,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: selected ? Colors.transparent : border),
                  ),
                  child: Text(
                    _meses[i],
                    style: TextStyle(
                      fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                      color: selected ? Colors.white : Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                ),
              );
            },
            separatorBuilder: (_, __) => const SizedBox(width: 10),
            itemCount: 12,
          ),
        ),

        const SizedBox(height: 10),

        // Segmented
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _SegmentButton(
                    label: 'Todos',
                    selected: tipo == null,
                    selectedColor: primary,
                    onTap: () => onTipoChanged(null),
                  ),
                ),
                Expanded(
                  child: _SegmentButton(
                    label: 'Receita',
                    selected: tipo == 'receita',
                    selectedColor: const Color(0xFF4CAF50),
                    onTap: () => onTipoChanged('receita'),
                  ),
                ),
                Expanded(
                  child: _SegmentButton(
                    label: 'Despesa',
                    selected: tipo == 'despesa',
                    selectedColor: const Color(0xFFF44336),
                    onTap: () => onTipoChanged('despesa'),
                  ),
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 10),

        // Categoria
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Container(
            height: 52,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: chipBg,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: border),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int?>(
                value: categoriaId,
                isExpanded: true,
                icon: const Icon(Icons.expand_more),
                items: [
                  const DropdownMenuItem<int?>(
                    value: null,
                    child: Text('Todas as Categorias'),
                  ),
                  ...categorias.map(
                        (c) => DropdownMenuItem<int?>(
                      value: c.id,
                      child: Text(
                        c.nome,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: onCategoriaChanged,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SegmentButton extends StatelessWidget {
  final String label;
  final bool selected;
  final Color selectedColor;
  final VoidCallback onTap;

  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.selectedColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 40,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? (isDark ? Colors.white.withOpacity(0.08) : Colors.white) : null,
          borderRadius: BorderRadius.circular(10),
          boxShadow: selected
              ? [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.22 : 0.08),
              blurRadius: 10,
              offset: const Offset(0, 4),
            )
          ]
              : null,
        ),
        child: Text(
          label,
          style: TextStyle(
            fontWeight: FontWeight.w900,
            color: selected
                ? selectedColor
                : Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
          ),
        ),
      ),
    );
  }
}

/* ------------------- Estados vazio/erro ------------------- */

class _EstadoVazioOuErro extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final VoidCallback onRetry;

  const _EstadoVazioOuErro({
    required this.titulo,
    required this.subtitulo,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          titulo,
          style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
        ),
        const SizedBox(height: 6),
        Text(subtitulo, textAlign: TextAlign.center),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: onRetry,
          icon: const Icon(Icons.refresh),
          label: const Text('Recarregar'),
        ),
      ],
    );
  }
}
