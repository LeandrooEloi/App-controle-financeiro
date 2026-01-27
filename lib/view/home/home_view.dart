import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/transacao.dart'; // TransacaoComCategoria [file:2]
import '../../repositories/transacao_repositorio.dart'; // listarPorMes [file:2]
import '../../services/formatacao_servico.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/home_viewmodel.dart';
import '../../viewmodels/meta_viewmodel.dart';

import '../categorias/categoria_view.dart';
import '../metas/meta_view.dart';
import '../ orcamento/orcamento_view.dart';
import '../recorrencias/recorrencia_view.dart';
import '../relatorios/relatorio_view.dart';
import '../transacoes/transacao_lista_view.dart';

import '../shared/app_icones_categoria.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});

  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> with WidgetsBindingObserver {
  int _bottomIndex = 0;

  // Transações recentes (mês atual do HomeViewModel)
  EstadoUi _estadoRecentes = EstadoUi.carregando;
  String? _erroRecentes;
  List<TransacaoComCategoria> _recentes = const [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.microtask(_atualizarAoAbrirOuRetomar);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  Future<void> _atualizarAoAbrirOuRetomar() async {
    if (!mounted) return;

    await context.read<HomeViewModel>().carregar(); // resumo + recorrências [file:2]
    await context.read<MetaViewModel>().carregar(); // metas [file:2]
    await _carregarTransacoesRecentes();
  }

  Future<void> _carregarTransacoesRecentes() async {
    if (!mounted) return;

    setState(() {
      _estadoRecentes = EstadoUi.carregando;
      _erroRecentes = null;
    });

    try {
      final homeVm = context.read<HomeViewModel>();
      final repo = context.read<TransacaoRepositorio>();

      // listarPorMes faz JOIN com categorias e retorna categoriaicone/categoriacor [file:2]
      final list = await repo.listarPorMes(
        mes: homeVm.mes,
        ano: homeVm.ano,
        categoriaId: null,
        tipo: null,
      );

      setState(() {
        _recentes = list.take(4).toList();
        _estadoRecentes = _recentes.isEmpty ? EstadoUi.vazio : EstadoUi.conteudo;
      });
    } catch (e) {
      setState(() {
        _erroRecentes = e.toString();
        _estadoRecentes = EstadoUi.erro;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    if (state == AppLifecycleState.resumed) {
      Future.microtask(_atualizarAoAbrirOuRetomar);
    }
  }

  Future<void> _abrir(Widget page) async {
    final ok = await Navigator.push(context, MaterialPageRoute(builder: (_) => page));
    if (!mounted) return;
    // sempre recarrega ao voltar (garante ícones/categorias atualizados)
    await _atualizarAoAbrirOuRetomar();
    // evita warning do analyzer de "unused"
    // ignore: unused_local_variable
    final _ = ok;
  }

  void _onBottomTap(int index) {
    setState(() => _bottomIndex = index);

    if (index == 1) {
      _abrir(const TransacaoListaView());
    } else if (index == 2) {
      _abrir(const RelatorioView());
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<HomeViewModel>();
    final metaVm = context.watch<MetaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Cores Stitch
    const primary = Color(0xFF11B4D4);
    const secondary = Color(0xFFA855F7);
    const bgLight = Color(0xFFF6F8F8);
    const bgDark = Color(0xFF101F22);

    final scaffoldBg = isDark ? bgDark : bgLight;
    final surface = isDark ? const Color(0xFF0F1F22) : Colors.white;
    final border = isDark ? const Color(0xFF1A2D31) : const Color(0xFFDBE4E6);
    final muted = isDark ? Colors.white60 : const Color(0xFF618389);
    final text = isDark ? Colors.white : const Color(0xFF111718);

    return Scaffold(
      backgroundColor: scaffoldBg,
      bottomNavigationBar: _HomeBottomBarStitch(
        currentIndex: _bottomIndex,
        onTap: _onBottomTap,
      ),
      body: SafeArea(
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
                      Text(vm.erro ?? 'Erro ao carregar.', style: TextStyle(color: text)),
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
            final mesAnoLabel = _mesAnoLabel(vm.mes, vm.ano);
            final saldoDestaque = r.saldo; // receitas - despesas [file:2]

            return ListView(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
              children: [
                /*_HeaderStitchSemNotificacao(
                  nome: 'Rodrigo',
                  subtitle: 'Bem-vindo de volta',
                  primary: primary,
                  text: text,
                  muted: muted,
                ),*/
                const SizedBox(height: 14),

                _MonthRowStitch(
                  titulo: mesAnoLabel,
                  primary: primary,
                  onVerTudo: () => _abrir(const TransacaoListaView()),
                ),
                const SizedBox(height: 12),

                _BalanceCardStitchLimpo(
                  primary: primary,
                  secondary: secondary,
                  label: 'Saldo Total',
                  valor: FormatacaoServico.moeda(saldoDestaque),
                  onDetalhes: () => _abrir(const RelatorioView()),
                ),
                const SizedBox(height: 14),

                Row(
                  children: [
                    Expanded(
                      child: _MiniStatCardStitch(
                        title: 'Receitas',
                        value: FormatacaoServico.moeda(r.receitas),
                        icon: Icons.arrow_upward,
                        iconBg: isDark ? const Color(0xFF123A2A) : const Color(0xFFD1FAE5),
                        iconFg: isDark ? const Color(0xFF34D399) : const Color(0xFF059669),
                        surface: surface,
                        border: border,
                        muted: muted,
                        text: text,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _MiniStatCardStitch(
                        title: 'Despesas',
                        value: FormatacaoServico.moeda(r.despesas),
                        icon: Icons.arrow_downward,
                        iconBg: isDark ? const Color(0xFF3A1C20) : const Color(0xFFFFE4E6),
                        iconFg: isDark ? const Color(0xFFFB7185) : const Color(0xFFE11D48),
                        surface: surface,
                        border: border,
                        muted: muted,
                        text: text,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                Text(
                  'Transações Recentes',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: text),
                ),
                const SizedBox(height: 10),

                _RecentesSection(
                  estado: _estadoRecentes,
                  erro: _erroRecentes,
                  itens: _recentes,
                  surface: surface,
                  border: border,
                  text: text,
                  muted: muted,
                  primary: primary,
                  onAbrirExtrato: () => _abrir(const TransacaoListaView()),
                ),

                const SizedBox(height: 18),
                Text(
                  'Ações rápidas',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: text),
                ),
                const SizedBox(height: 10),

                GridView.count(
                  crossAxisCount: 2,
                  childAspectRatio: 1.65,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _QuickActionStitch(
                      icon: Icons.receipt_long,
                      title: 'Transações',
                      primary: primary,
                      surface: surface,
                      border: border,
                      onTap: () => _abrir(const TransacaoListaView()),
                    ),
                    _QuickActionStitch(
                      icon: Icons.sell,
                      title: 'Categorias',
                      primary: primary,
                      surface: surface,
                      border: border,
                      onTap: () => _abrir(const CategoriaView()),
                    ),
                    _QuickActionStitch(
                      icon: Icons.bar_chart,
                      title: 'Relatórios',
                      primary: primary,
                      surface: surface,
                      border: border,
                      onTap: () => _abrir(const RelatorioView()),
                    ),
                    _QuickActionStitch(
                      icon: Icons.event_repeat,
                      title: 'Recorrências',
                      primary: primary,
                      surface: surface,
                      border: border,
                      onTap: () => _abrir(const RecorrenciaView()),
                    ),
                    _QuickActionStitch(
                      icon: Icons.account_balance,
                      title: 'Orçamentos',
                      primary: primary,
                      surface: surface,
                      border: border,
                      onTap: () => _abrir(const OrcamentoView()),
                    ),
                    _QuickActionStitch(
                      icon: Icons.track_changes,
                      title: 'Metas',
                      primary: primary,
                      surface: surface,
                      border: border,
                      onTap: () => _abrir(const MetaView()),
                    ),
                  ],
                ),

                const SizedBox(height: 18),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Metas ativas',
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: text),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _abrir(const MetaView()),
                      child: Text('Ver todas', style: TextStyle(color: primary)),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                _MetasPreviewFlat(metaVm: metaVm, isDark: isDark),
              ],
            );
          },
        ),
      ),
    );
  }
}

String _mesAnoLabel(int mes, int ano) {
  const nomes = [
    'Janeiro', 'Fevereiro', 'Março', 'Abril', 'Maio', 'Junho',
    'Julho', 'Agosto', 'Setembro', 'Outubro', 'Novembro', 'Dezembro'
  ];
  final idx = (mes.clamp(1, 12)) - 1;
  return '${nomes[idx]} $ano';
}

/* ----------------------------- Header ----------------------------- */

class _HeaderStitchSemNotificacao extends StatelessWidget {
  final String nome;
  final String subtitle;
  final Color primary;
  final Color text;
  final Color muted;

  const _HeaderStitchSemNotificacao({
    required this.nome,
    required this.subtitle,
    required this.primary,
    required this.text,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: primary.withOpacity(0.20), width: 2),
            color: primary.withOpacity(0.08),
          ),
          alignment: Alignment.center,
          child: Icon(Icons.person, color: primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Olá, $nome', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900, color: text)),
              const SizedBox(height: 2),
              Text(subtitle, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: muted)),
            ],
          ),
        ),
      ],
    );
  }
}

/* ----------------------------- Month row ----------------------------- */

class _MonthRowStitch extends StatelessWidget {
  final String titulo;
  final Color primary;
  final VoidCallback onVerTudo;

  const _MonthRowStitch({
    required this.titulo,
    required this.primary,
    required this.onVerTudo,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
        ),
        TextButton.icon(
          onPressed: onVerTudo,
          icon: const Icon(Icons.chevron_right),
          label: const Text('Ver tudo'),
          style: TextButton.styleFrom(foregroundColor: primary),
        ),
      ],
    );
  }
}

/* ----------------------------- Balance card ----------------------------- */

class _BalanceCardStitchLimpo extends StatelessWidget {
  final Color primary;
  final Color secondary;
  final String label;
  final String valor;
  final VoidCallback onDetalhes;

  const _BalanceCardStitchLimpo({
    required this.primary,
    required this.secondary,
    required this.label,
    required this.valor,
    required this.onDetalhes,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [primary, primary, secondary],
        ),
        boxShadow: [
          BoxShadow(
            color: primary.withOpacity(0.22),
            blurRadius: 18,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.10),
              ),
            ),
          ),
          Positioned(
            left: -40,
            bottom: -40,
            child: Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withOpacity(0.06),
              ),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label.toUpperCase(),
                style: TextStyle(
                  color: Colors.white.withOpacity(0.82),
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                valor,
                style: const TextStyle(fontSize: 34, fontWeight: FontWeight.w900, color: Colors.white),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: Alignment.centerRight,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(14),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                    child: InkWell(
                      onTap: onDetalhes,
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.18),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          'Detalhes',
                          style: TextStyle(color: Colors.white, fontWeight: FontWeight.w900),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/* ----------------------------- Mini stats ----------------------------- */

class _MiniStatCardStitch extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color iconBg;
  final Color iconFg;
  final Color surface;
  final Color border;
  final Color muted;
  final Color text;

  const _MiniStatCardStitch({
    required this.title,
    required this.value,
    required this.icon,
    required this.iconBg,
    required this.iconFg,
    required this.surface,
    required this.border,
    required this.muted,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.14 : 0.05),
            blurRadius: 14,
            offset: const Offset(0, 6),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(16)),
            alignment: Alignment.center,
            child: Icon(icon, color: iconFg),
          ),
          const SizedBox(height: 14),
          Text(
            title.toUpperCase(),
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: muted, letterSpacing: 1.0),
          ),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: text)),
        ],
      ),
    );
  }
}

/* ----------------------------- Recentes ----------------------------- */

class _RecentesSection extends StatelessWidget {
  final EstadoUi estado;
  final String? erro;
  final List<TransacaoComCategoria> itens;

  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final Color primary;

  final VoidCallback onAbrirExtrato;

  const _RecentesSection({
    required this.estado,
    required this.erro,
    required this.itens,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.primary,
    required this.onAbrirExtrato,
  });

  @override
  Widget build(BuildContext context) {
    if (estado == EstadoUi.carregando) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(child: CircularProgressIndicator()),
      );
    }

    if (estado == EstadoUi.erro) {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: border),
        ),
        child: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red),
            const SizedBox(width: 10),
            Expanded(child: Text(erro ?? 'Erro ao carregar transações.', style: TextStyle(color: text))),
            TextButton(
              onPressed: onAbrirExtrato,
              child: Text('Abrir extrato', style: TextStyle(color: primary)),
            ),
          ],
        ),
      );
    }

    if (estado == EstadoUi.vazio || itens.isEmpty) {
      return Text('Nenhuma transação no período.', style: TextStyle(color: muted, fontWeight: FontWeight.w600));
    }

    return Column(
      children: [
        for (final t in itens) ...[
          _TransactionTileFromModel(
            t: t,
            surface: surface,
            border: border,
            text: text,
            muted: muted,
            primary: primary,
            onTap: onAbrirExtrato,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _TransactionTileFromModel extends StatelessWidget {
  final TransacaoComCategoria t;

  final Color surface;
  final Color border;
  final Color text;
  final Color muted;
  final Color primary;
  final VoidCallback onTap;

  const _TransactionTileFromModel({
    required this.t,
    required this.surface,
    required this.border,
    required this.text,
    required this.muted,
    required this.primary,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isReceita = t.tipo.trim().toLowerCase() == 'receita';

    // ÍCONE: vem do JOIN c.icone AS categoriaicone [file:2]
    final icon = AppIconesCategoria.fromKey(t.iconeCategoria);

    // COR: vem do JOIN c.cor AS categoriacor (ARGB int no model) [file:2]
    final corCat = Color(t.corCategoria ?? primary.value);

    final iconBg = corCat.withOpacity(0.14);
    final iconFg = corCat;

    final titulo = (t.descricao?.trim().isNotEmpty ?? false)
        ? t.descricao!.trim()
        : (t.nomeCategoria ?? 'Transação');

    final subt = '${t.nomeCategoria ?? 'Categoria'} • ${_tempoCurto(t.data)}';

    final valorFmt = FormatacaoServico.moeda(t.valor);
    final valorTxt = isReceita ? '+ $valorFmt' : '- $valorFmt';
    final valueColor = isReceita ? const Color(0xFF059669) : const Color(0xFFE11D48);

    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        borderRadius: BorderRadius.circular(18),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border.withOpacity(0.0)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(Theme.of(context).brightness == Brightness.dark ? 0.14 : 0.04),
                blurRadius: 12,
                offset: const Offset(0, 5),
              )
            ],
          ),
          child: Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: iconBg,
                  borderRadius: BorderRadius.circular(18),
                ),
                alignment: Alignment.center,
                child: Icon(icon, color: iconFg),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(titulo, style: TextStyle(fontWeight: FontWeight.w900, color: text)),
                    const SizedBox(height: 3),
                    Text(subt, style: TextStyle(fontSize: 12, color: muted, fontWeight: FontWeight.w600)),
                  ],
                ),
              ),
              Text(valorTxt, style: TextStyle(fontWeight: FontWeight.w900, color: valueColor)),
            ],
          ),
        ),
      ),
    );
  }
}

String _tempoCurto(DateTime data) {
  final now = DateTime.now();
  final d0 = DateTime(now.year, now.month, now.day);
  final d1 = DateTime(data.year, data.month, data.day);
  final diff = d0.difference(d1).inDays;

  if (diff == 0) return 'Hoje';
  if (diff == 1) return 'Ontem';

  final dd = data.day.toString().padLeft(2, '0');
  final mm = data.month.toString().padLeft(2, '0');
  return '$dd/$mm';
}

/* ----------------------------- Quick actions ----------------------------- */

class _QuickActionStitch extends StatelessWidget {
  final IconData icon;
  final String title;
  final Color primary;
  final Color surface;
  final Color border;
  final VoidCallback onTap;

  const _QuickActionStitch({
    required this.icon,
    required this.title,
    required this.primary,
    required this.surface,
    required this.border,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: primary),
              const Spacer(),
              Text(title, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w900)),
            ],
          ),
        ),
      ),
    );
  }
}

/* ----------------------------- Bottom bar ----------------------------- */

class _HomeBottomBarStitch extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;

  const _HomeBottomBarStitch({
    required this.currentIndex,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final navTheme = NavigationBarThemeData(
      indicatorColor: Colors.transparent,
      surfaceTintColor: Colors.transparent,
      backgroundColor: Colors.transparent,
      labelTextStyle: WidgetStateProperty.resolveWith<TextStyle?>((states) {
        final selected = states.contains(WidgetState.selected);
        return TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w800,
          color: selected ? const Color(0xFF11B4D4) : (isDark ? Colors.white60 : const Color(0xFF618389)),
        );
      }),
      iconTheme: WidgetStateProperty.resolveWith<IconThemeData?>((states) {
        final selected = states.contains(WidgetState.selected);
        return IconThemeData(
          color: selected ? const Color(0xFF11B4D4) : (isDark ? Colors.white60 : const Color(0xFF618389)),
        );
      }),
    );

    return ClipRRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          decoration: BoxDecoration(
            color: (isDark ? const Color(0xFF0B1416) : Colors.white).withOpacity(0.82),
            border: Border(top: BorderSide(color: isDark ? const Color(0xFF223136) : const Color(0xFFE5E7EB))),
          ),
          child: NavigationBarTheme(
            data: navTheme,
            child: NavigationBar(
              selectedIndex: currentIndex,
              onDestinationSelected: onTap,
              elevation: 0,
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home),
                  label: 'Início',
                ),
                NavigationDestination(
                  icon: Icon(Icons.history),
                  selectedIcon: Icon(Icons.history),
                  label: 'Extrato',
                ),
                NavigationDestination(
                  icon: Icon(Icons.trending_up),
                  selectedIcon: Icon(Icons.trending_up),
                  label: 'Análise',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ----------------------------- Metas preview ----------------------------- */

class _MetasPreviewFlat extends StatelessWidget {
  final MetaViewModel metaVm;
  final bool isDark;

  const _MetasPreviewFlat({
    required this.metaVm,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    if (metaVm.estado == EstadoUi.carregando) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (metaVm.estado == EstadoUi.erro) {
      return Text(metaVm.erro ?? 'Erro ao carregar metas.');
    }
    if (metaVm.metas.isEmpty) {
      return const Text('Nenhuma meta ativa.');
    }

    final metas = metaVm.metas.take(3).toList();
    return Column(
      children: [
        for (final m in metas) ...[
          _MetaFlatCard(
            titulo: m.nome,
            progresso: m.progresso,
            atual: m.valorAtual,
            alvo: m.valorAlvo,
            isDark: isDark,
          ),
          const SizedBox(height: 12),
        ],
      ],
    );
  }
}

class _MetaFlatCard extends StatelessWidget {
  final String titulo;
  final double progresso;
  final double atual;
  final double alvo;
  final bool isDark;

  const _MetaFlatCard({
    required this.titulo,
    required this.progresso,
    required this.atual,
    required this.alvo,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF317C36);
    final border = isDark ? const Color(0xFF2D372D) : const Color(0xFFE2E8F0);
    final bg = isDark ? const Color(0xFF111111) : Colors.white;

    final pct = (progresso * 100).clamp(0, 100).round();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
              Text(
                '$pct%',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: isDark ? Colors.white60 : Colors.black45,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: progresso.clamp(0, 1),
              minHeight: 8,
              backgroundColor: isDark ? const Color(0xFF1E1E1E) : const Color(0xFFF1F1F1),
              valueColor: const AlwaysStoppedAnimation(primary),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            '${FormatacaoServico.moeda(atual)} de ${FormatacaoServico.moeda(alvo)}',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white60 : Colors.black45,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
