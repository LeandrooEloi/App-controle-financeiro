import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../../models/categoria.dart';
import '../../../../models/recorrencia.dart';
import '../../../../viewmodels/categoria_viewmodel.dart';
import '../../../../viewmodels/estado_ui.dart';
import '../../../../viewmodels/recorrencia_viewmodel.dart';

class RecorrenciaFormView extends StatefulWidget {
  final Recorrencia? edicao;
  const RecorrenciaFormView({super.key, this.edicao});

  @override
  State<RecorrenciaFormView> createState() => RecorrenciaFormViewState();
}

class RecorrenciaFormViewState extends State<RecorrenciaFormView> {
  final formKey = GlobalKey<FormState>();

  String tipo = 'despesa';
  String regra = 'mensal';
  int? diasIntervalo;
  int? categoriaId;
  double valor = 0;
  String? descricao;
  DateTime dataInicio = DateTime.now();
  DateTime? dataFim;

  bool carregandoCategorias = true;
  List<Categoria> categoriasFiltradas = [];

  final valorCtrl = TextEditingController();
  final descCtrl = TextEditingController();

  // Azul do app (ajuste aqui se seu app usa outro tom)
  static const primary = Color(0xFF11B4D4);

  // Base Stitch (mais neutra)
  static const bgLight = Color(0xFFF8FAFC);
  static const bgDark = Color(0xFF111827);
  static const textLight = Color(0xFF141117);
  static const borderLight = Color(0xFFE5E7EB);

  @override
  void initState() {
    super.initState();
    final r = widget.edicao;
    if (r != null) {
      tipo = r.tipo;
      regra = r.regra;
      diasIntervalo = r.diasIntervalo;
      categoriaId = r.categoriaId;
      valor = r.valor;
      descricao = r.descricao;
      dataInicio = r.dataInicio;
      dataFim = r.dataFim;
    }

    valorCtrl.text = valor > 0 ? valor.toStringAsFixed(2).replaceAll('.', ',') : '';
    descCtrl.text = descricao ?? '';

    Future.microtask(carregarCategorias);
  }

  @override
  void dispose() {
    valorCtrl.dispose();
    descCtrl.dispose();
    super.dispose();
  }

  Future<void> carregarCategorias() async {
    if (mounted) setState(() => carregandoCategorias = true);
    try {
      await context.read<CategoriaViewModel>().carregar(tipoFiltro: null);
      if (!mounted) return;
      aplicarFiltroCategorias();
    } finally {
      if (mounted) setState(() => carregandoCategorias = false);
    }
  }

  void aplicarFiltroCategorias() {
    final catVm = context.read<CategoriaViewModel>();
    final t = tipo.trim().toLowerCase();

    final lista = catVm.categorias.where((c) {
      final tp = c.tipoPermitido.trim().toLowerCase();
      return tp == 'ambos' || tp == t;
    }).toList();

    setState(() {
      categoriasFiltradas = lista;

      if (categoriaId == null && categoriasFiltradas.isNotEmpty) {
        categoriaId = categoriasFiltradas.first.id;
      } else {
        final existe = categoriasFiltradas.any((c) => c.id == categoriaId);
        if (!existe) categoriaId = categoriasFiltradas.isNotEmpty ? categoriasFiltradas.first.id : null;
      }
    });
  }

  DateTime calcPrimeiraProximaExecucao() {
    return DateTime(dataInicio.year, dataInicio.month, dataInicio.day);
  }

  bool get podeSalvar => categoriasFiltradas.isNotEmpty && categoriaId != null;

  Future<void> pickInicio() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: dataInicio,
    );
    if (picked != null) setState(() => dataInicio = picked);
  }

  Future<void> pickFim() async {
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
      initialDate: dataFim ?? dataInicio,
    );
    if (picked != null) setState(() => dataFim = picked);
  }

  String fmtDate(DateTime d) => d.toIso8601String().split('T').first;

  double? _parseValor(String raw) {
    final v = raw.trim();
    if (v.isEmpty) return null;
    final normalized = v.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  Future<void> salvar() async {
    final vm = context.read<RecorrenciaViewModel>();

    final ok = formKey.currentState?.validate() ?? false;
    if (!ok) return;
    formKey.currentState?.save();

    final now = DateTime.now();

    final recorrencia = Recorrencia(
      id: widget.edicao?.id,
      categoriaId: categoriaId!,
      tipo: tipo,
      valor: valor,
      descricao: descricao,
      regra: regra,
      diasIntervalo: regra == 'personalizado' ? diasIntervalo : null,
      proximaExecucao: calcPrimeiraProximaExecucao(),
      ativa: widget.edicao?.ativa ?? true,
      dataInicio: dataInicio,
      dataFim: dataFim,
      dataCriacao: widget.edicao?.dataCriacao ?? now,
    );

    await vm.salvar(recorrencia);
    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final catVm = context.watch<CategoriaViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? bgDark : bgLight;
    final surface = isDark ? const Color(0xFF0B1220) : Colors.white;
    final border = isDark ? const Color(0xFF1F2A3A) : borderLight;
    final text = isDark ? Colors.white : textLight;
    final subText = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    // IMPORTANTE: forçar o menu do Dropdown a ser branco (remove “fundo verde”)
    final dropTheme = Theme.of(context).copyWith(
      canvasColor: Colors.white, // fundo do menu
    );

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBarStitch(
                  title: widget.edicao == null ? 'Nova Recorrência' : 'Editar Recorrência',
                  onBack: () => Navigator.pop(context),
                  isDark: isDark,
                ),
                Expanded(
                  child: Form(
                    key: formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 18, 16, 120),
                      children: [
                        // Segmented (Receita/Despesa)
                        Container(
                          height: 48,
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: isDark ? const Color(0xFF121C2B) : const Color(0xFFF3F4F6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: _SegPill(
                                  text: 'Receita',
                                  selected: tipo == 'receita',
                                  selectedColor: Colors.white,
                                  selectedTextColor: primary,
                                  unselectedTextColor: subText,
                                  onTap: () async {
                                    setState(() => tipo = 'receita');
                                    if (catVm.estado == EstadoUi.conteudo || catVm.estado == EstadoUi.vazio) {
                                      aplicarFiltroCategorias();
                                    } else {
                                      await carregarCategorias();
                                    }
                                  },
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _SegPill(
                                  text: 'Despesa',
                                  selected: tipo == 'despesa',
                                  selectedColor: Colors.white,
                                  selectedTextColor: primary,
                                  unselectedTextColor: subText,
                                  onTap: () async {
                                    setState(() => tipo = 'despesa');
                                    if (catVm.estado == EstadoUi.conteudo || catVm.estado == EstadoUi.vazio) {
                                      aplicarFiltroCategorias();
                                    } else {
                                      await carregarCategorias();
                                    }
                                  },
                                  isDark: isDark,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Card do valor
                        _Card(
                          surface: surface,
                          border: border,
                          child: Padding(
                            padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
                            child: Column(
                              children: [
                                Text(
                                  'VALOR DA RECORRÊNCIA',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 12,
                                    letterSpacing: 0.8,
                                    fontWeight: FontWeight.w800,
                                    color: subText,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Text(
                                      'R\$',
                                      style: const TextStyle(
                                        fontSize: 22,
                                        fontWeight: FontWeight.w900,
                                        color: primary,
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    SizedBox(
                                      width: 180,
                                      child: TextFormField(
                                        controller: valorCtrl,
                                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                        textAlign: TextAlign.center,
                                        style: TextStyle(
                                          fontSize: 40,
                                          height: 1.05,
                                          fontWeight: FontWeight.w900,
                                          color: text,
                                        ),
                                        decoration: InputDecoration(
                                          hintText: '0,00',
                                          hintStyle: TextStyle(color: subText, fontWeight: FontWeight.w900),
                                          border: InputBorder.none,
                                          isDense: true,
                                          contentPadding: EdgeInsets.zero,
                                        ),
                                        validator: (v) {
                                          final parsed = _parseValor(v ?? '');
                                          if (parsed == null) return 'Valor inválido';
                                          if (parsed <= 0) return 'Informe um valor > 0';
                                          return null;
                                        },
                                        onSaved: (v) => valor = _parseValor(v ?? '') ?? 0,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Divider(height: 1, color: border),
                                const SizedBox(height: 12),

                                Align(
                                  alignment: Alignment.centerLeft,
                                  child: Text(
                                    'Descrição',
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: subText),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextFormField(
                                  controller: descCtrl,
                                  style: TextStyle(fontSize: 15, color: text),
                                  decoration: InputDecoration(
                                    hintText: 'Ex: Assinatura Mensal',
                                    hintStyle: TextStyle(color: subText),
                                    filled: true,
                                    fillColor: surface,
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: BorderSide(color: border),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(14),
                                      borderSide: const BorderSide(color: primary, width: 1.2),
                                    ),
                                  ),
                                  onSaved: (v) => descricao = (v?.trim().isEmpty ?? true) ? null : v!.trim(),
                                ),
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Categoria
                        Text(
                          'Categoria',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: subText),
                        ),
                        const SizedBox(height: 8),
                        if (carregandoCategorias || catVm.estado == EstadoUi.carregando)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 18),
                            child: Center(child: CircularProgressIndicator()),
                          )
                        else if (catVm.estado == EstadoUi.erro)
                          _CategoriasEmptyCard(
                            title: 'Categorias não encontradas',
                            subtitle: catVm.erro ?? 'Verifique e tente novamente.',
                            onRecarregar: carregarCategorias,
                            isDark: isDark,
                          )
                        else if (categoriasFiltradas.isEmpty)
                            _CategoriasEmptyCard(
                              title: 'Categorias não encontradas',
                              subtitle: 'Crie uma categoria de tipo "$tipo" ou "ambos".',
                              onRecarregar: carregarCategorias,
                              isDark: isDark,
                            )
                          else
                            Theme(
                              data: dropTheme,
                              child: _Card(
                                surface: surface,
                                border: Colors.transparent,
                                child: Container(
                                  height: 56,
                                  padding: const EdgeInsets.symmetric(horizontal: 14),
                                  decoration: BoxDecoration(
                                    color: surface,
                                    borderRadius: BorderRadius.circular(16),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(isDark ? 0.20 : 0.06),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: DropdownButtonFormField<int>(
                                    value: categoriaId,
                                    isExpanded: true,
                                    dropdownColor: Colors.white, // menu branco
                                    icon: Icon(Icons.expand_more, color: subText),
                                    decoration: const InputDecoration(border: InputBorder.none),
                                    items: categoriasFiltradas.map((c) {
                                      final cor = Color(c.cor);
                                      final iconData = CategoryIconMapper.fromString(c.icone);

                                      return DropdownMenuItem<int>(
                                        value: c.id,
                                        child: Row(
                                          children: [
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: cor.withOpacity(0.18),
                                                shape: BoxShape.circle,
                                              ),
                                              child: Icon(iconData, color: cor, size: 20),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: Text(
                                                c.nome,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(color: text, fontWeight: FontWeight.w700),
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (id) => setState(() => categoriaId = id),
                                    validator: (_) => categoriaId == null ? 'Selecione uma categoria' : null,
                                  ),
                                ),
                              ),
                            ),

                        const SizedBox(height: 16),

                        // Repetição
                        _Card(
                          surface: surface,
                          border: border,
                          child: Padding(
                            padding: const EdgeInsets.all(16),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      width: 28,
                                      height: 28,
                                      decoration: BoxDecoration(
                                        color: primary.withOpacity(0.14),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.event_repeat, color: primary, size: 18),
                                    ),
                                    const SizedBox(width: 10),
                                    Text(
                                      'Configuração de Repetição',
                                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: text),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _SmallDrop(
                                        label: 'Frequência',
                                        value: regra,
                                        items: const [
                                          DropdownMenuItem(value: 'mensal', child: Text('Mensal')),
                                          DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                                          DropdownMenuItem(value: 'quinzenal', child: Text('Quinzenal')),
                                          DropdownMenuItem(value: 'personalizado', child: Text('A cada X dias')),
                                        ],
                                        onChanged: (v) => setState(() => regra = v ?? 'mensal'),
                                        isDark: isDark,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _SmallNumber(
                                        enabled: regra == 'personalizado',
                                        label: 'Intervalo',
                                        hintSuffix: 'dias',
                                        initialValue: diasIntervalo?.toString() ?? '',
                                        isDark: isDark,
                                        validator: (v) {
                                          if (regra != 'personalizado') return null;
                                          final n = int.tryParse((v ?? '').trim());
                                          if (n == null || n <= 0) return 'Informe > 0';
                                          return null;
                                        },
                                        onSaved: (v) {
                                          if (regra == 'personalizado') {
                                            diasIntervalo = int.tryParse((v ?? '').trim());
                                          } else {
                                            diasIntervalo = null;
                                          }
                                        },
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 14),
                                Row(
                                  children: [
                                    Expanded(
                                      child: _DatePickerTile(
                                        label: 'Início',
                                        value: fmtDate(dataInicio),
                                        icon: Icons.calendar_today,
                                        iconColor: primary,
                                        onTap: pickInicio,
                                        isDark: isDark,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: _DatePickerTile(
                                        label: 'Término',
                                        value: dataFim == null ? 'Opcional' : fmtDate(dataFim!),
                                        icon: Icons.event_busy,
                                        iconColor: dataFim == null ? subText : primary,
                                        onTap: pickFim,
                                        onClear: dataFim == null ? null : () => setState(() => dataFim = null),
                                        isDark: isDark,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomGradientAction(
                isDark: isDark,
                onPressed: podeSalvar ? salvar : null,
                text: 'Salvar Recorrência',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBarStitch extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final bool isDark;

  const _TopBarStitch({
    required this.title,
    required this.onBack,
    required this.isDark,
  });

  static const bgLight = Color(0xFFF8FAFC);
  static const bgDark = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    final border = isDark ? const Color(0xFF1F2A3A) : const Color(0xFFE5E7EB);
    final text = isDark ? Colors.white : const Color(0xFF141117);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
          decoration: BoxDecoration(
            color: (isDark ? bgDark : bgLight).withOpacity(0.92),
            border: Border(bottom: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_ios_new, size: 18, color: text),
                style: IconButton.styleFrom(shape: const CircleBorder()),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w900, color: text),
                ),
              ),
              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }
}

class _SegPill extends StatelessWidget {
  final String text;
  final bool selected;
  final Color selectedColor;
  final Color selectedTextColor;
  final Color unselectedTextColor;
  final VoidCallback onTap;
  final bool isDark;

  const _SegPill({
    required this.text,
    required this.selected,
    required this.selectedColor,
    required this.selectedTextColor,
    required this.unselectedTextColor,
    required this.onTap,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final pillBg = selected ? (isDark ? const Color(0xFF1E2B3F) : selectedColor) : Colors.transparent;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 150),
      decoration: BoxDecoration(
        color: pillBg,
        borderRadius: BorderRadius.circular(12),
        boxShadow: selected
            ? [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.20 : 0.08),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ]
            : null,
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Center(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w900,
              color: selected ? selectedTextColor : unselectedTextColor,
            ),
          ),
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  final Color surface;
  final Color border;
  final Widget child;

  const _Card({
    required this.surface,
    required this.border,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.18 : 0.06),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: child,
    );
  }
}

class _CategoriasEmptyCard extends StatelessWidget {
  final String title;
  final String subtitle;
  final VoidCallback onRecarregar;
  final bool isDark;

  const _CategoriasEmptyCard({
    required this.title,
    required this.subtitle,
    required this.onRecarregar,
    required this.isDark,
  });

  static const primary = Color(0xFF11B4D4);

  @override
  Widget build(BuildContext context) {
    final text = isDark ? Colors.white : const Color(0xFF141117);
    final sub = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: primary.withOpacity(isDark ? 0.16 : 0.08),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: primary.withOpacity(0.30)),
      ),
      child: Column(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: primary.withOpacity(0.14),
              shape: BoxShape.circle,
            ),
            child: const Icon(Icons.category, color: primary),
          ),
          const SizedBox(height: 10),
          Text(title, style: TextStyle(fontWeight: FontWeight.w900, color: text)),
          const SizedBox(height: 6),
          Text(subtitle, textAlign: TextAlign.center, style: TextStyle(color: sub)),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: onRecarregar,
            icon: const Icon(Icons.refresh, size: 18),
            label: const Text('Recarregar'),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              textStyle: const TextStyle(fontWeight: FontWeight.w900),
            ),
          ),
        ],
      ),
    );
  }
}

class _SmallDrop extends StatelessWidget {
  final String label;
  final String value;
  final List<DropdownMenuItem<String>> items;
  final ValueChanged<String?> onChanged;
  final bool isDark;

  const _SmallDrop({
    required this.label,
    required this.value,
    required this.items,
    required this.onChanged,
    required this.isDark,
  });

  static const primary = Color(0xFF11B4D4);

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final border = isDark ? const Color(0xFF1F2A3A) : const Color(0xFFE5E7EB);
    final fill = isDark ? const Color(0xFF121C2B) : const Color(0xFFF3F4F6);
    final text = isDark ? Colors.white : const Color(0xFF141117);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8, color: labelColor),
        ),
        const SizedBox(height: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: DropdownButtonFormField<String>(
            value: value,
            items: items,
            onChanged: onChanged,
            decoration: const InputDecoration(border: InputBorder.none),
            dropdownColor: Colors.white,
            style: TextStyle(color: text, fontWeight: FontWeight.w700),
            iconEnabledColor: primary,
          ),
        ),
      ],
    );
  }
}

class _SmallNumber extends StatelessWidget {
  final bool enabled;
  final String label;
  final String hintSuffix;
  final String initialValue;
  final String? Function(String?)? validator;
  final void Function(String?) onSaved;
  final bool isDark;

  const _SmallNumber({
    required this.enabled,
    required this.label,
    required this.hintSuffix,
    required this.initialValue,
    required this.onSaved,
    required this.isDark,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final border = isDark ? const Color(0xFF1F2A3A) : const Color(0xFFE5E7EB);
    final fill = isDark ? const Color(0xFF121C2B) : const Color(0xFFF3F4F6);
    final text = isDark ? Colors.white : const Color(0xFF141117);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label.toUpperCase(),
          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w900, letterSpacing: 0.8, color: labelColor),
        ),
        const SizedBox(height: 6),
        Container(
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: border),
          ),
          child: TextFormField(
            enabled: enabled,
            initialValue: initialValue,
            keyboardType: TextInputType.number,
            style: TextStyle(color: enabled ? text : labelColor, fontWeight: FontWeight.w800),
            validator: validator,
            onSaved: onSaved,
            decoration: InputDecoration(
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              hintText: enabled ? '1' : '-',
              suffixText: enabled ? hintSuffix : null,
            ),
          ),
        ),
      ],
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;
  final Color iconColor;
  final VoidCallback onTap;
  final VoidCallback? onClear;
  final bool isDark;

  const _DatePickerTile({
    required this.label,
    required this.value,
    required this.icon,
    required this.iconColor,
    required this.onTap,
    required this.isDark,
    this.onClear,
  });

  @override
  Widget build(BuildContext context) {
    final labelColor = isDark ? const Color(0xFF9CA3AF) : const Color(0xFF6B7280);
    final text = isDark ? Colors.white : const Color(0xFF141117);

    final surface = isDark ? const Color(0xFF0B1220) : Colors.white;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: labelColor)),
        const SizedBox(height: 8),
        InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Container(
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(
              color: surface,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.18 : 0.06),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: value == 'Opcional' ? labelColor : text,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                if (onClear != null)
                  IconButton(
                    tooltip: 'Limpar',
                    onPressed: onClear,
                    icon: const Icon(Icons.close, color: Colors.grey),
                  ),
                Icon(icon, color: iconColor, size: 20),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _BottomGradientAction extends StatelessWidget {
  final bool isDark;
  final VoidCallback? onPressed;
  final String text;

  const _BottomGradientAction({
    required this.isDark,
    required this.onPressed,
    required this.text,
  });

  static const primary = Color(0xFF11B4D4);
  static const bgLight = Color(0xFFF8FAFC);
  static const bgDark = Color(0xFF111827);

  @override
  Widget build(BuildContext context) {
    final bg = isDark ? bgDark : bgLight;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 16, 16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.bottomCenter,
          end: Alignment.topCenter,
          colors: [
            bg.withOpacity(1),
            bg.withOpacity(0.94),
            bg.withOpacity(0.0),
          ],
        ),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 56,
          width: double.infinity,
          child: FilledButton.icon(
            onPressed: onPressed,
            icon: const Icon(Icons.check_circle),
            label: Text(text),
            style: FilledButton.styleFrom(
              backgroundColor: primary,
              disabledBackgroundColor: primary.withOpacity(0.40),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
              textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15),
              elevation: 4,
            ),
          ),
        ),
      ),
    );
  }
}

/// Converte Categoria.icone (String) em IconData.
/// Seu model salva `icone` como string no banco. [file:2]
class CategoryIconMapper {
  static const Map<String, IconData> _map = {
    // Exemplos comuns (adicione os seus)
    'smart_display': Icons.smart_display,
    'movie': Icons.movie,
    'subscriptions': Icons.subscriptions,
    'restaurant': Icons.restaurant,
    'local_dining': Icons.local_dining,
    'shopping_cart': Icons.shopping_cart,
    'local_grocery_store': Icons.local_grocery_store,
    'directions_car': Icons.directions_car,
    'local_taxi': Icons.local_taxi,
    'home': Icons.home,
    'fitness_center': Icons.fitness_center,
    'payments': Icons.payments,
    'account_balance_wallet': Icons.account_balance_wallet,
    'category': Icons.category,
  };

  static IconData fromString(String? raw) {
    final key = (raw ?? '').trim();
    if (key.isEmpty) return Icons.category;
    return _map[key] ?? Icons.category;
  }
}
