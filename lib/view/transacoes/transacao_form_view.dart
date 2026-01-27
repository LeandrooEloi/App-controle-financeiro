import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/transacao.dart';
import '../../services/formatacao_servico.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../viewmodels/transacao_viewmodel.dart';
import '../categorias/categoria_form_view.dart';

class TransacaoFormView extends StatefulWidget {
  final Transacao? transacaoEditar;
  const TransacaoFormView({super.key, this.transacaoEditar});

  @override
  State<TransacaoFormView> createState() => _TransacaoFormViewState();
}

class _TransacaoFormViewState extends State<TransacaoFormView> {
  static const primary = Color(0xFF11B4D4);

  final _formKey = GlobalKey<FormState>();

  late String _tipo; // 'receita' | 'despesa'
  late DateTime _data;

  final _valorCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _formaCtrl = TextEditingController();
  final _notasCtrl = TextEditingController();

  int? _categoriaId;

  bool _isLoadingCategorias = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final t = widget.transacaoEditar;

    _tipo = (t?.tipo.trim().isNotEmpty ?? false) ? t!.tipo.trim().toLowerCase() : 'despesa';
    _data = t?.data ?? DateTime.now();

    _valorCtrl.text = t == null ? '' : t.valor.toStringAsFixed(2).replaceAll('.', ',');
    _descCtrl.text = t?.descricao ?? '';
    _formaCtrl.text = t?.formaPagamento ?? '';
    _notasCtrl.text = t?.observacoes ?? '';
    _categoriaId = t?.categoriaId;

    Future.microtask(() => _carregarCategorias(autoselecionarSeUnica: _categoriaId == null));
  }

  @override
  void dispose() {
    _valorCtrl.dispose();
    _descCtrl.dispose();
    _formaCtrl.dispose();
    _notasCtrl.dispose();
    super.dispose();
  }

  Future<void> _carregarCategorias({required bool autoselecionarSeUnica}) async {
    setState(() => _isLoadingCategorias = true);

    try {
      await context.read<CategoriaViewModel>().carregar(tipoFiltro: _tipo); // [file:2]
      if (!mounted) return;

      final cats = context.read<CategoriaViewModel>().categorias;

      if (autoselecionarSeUnica && cats.length == 1) {
        setState(() => _categoriaId = cats.first.id);
      } else {
        setState(() {});
      }
    } catch (_) {
      if (mounted) setState(() {});
    } finally {
      if (mounted) setState(() => _isLoadingCategorias = false);
    }
  }

  double? _parseValor(String raw) {
    final v = raw.trim().replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(v);
  }

  Future<void> _selecionarData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2000),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null && mounted) setState(() => _data = picked);
  }

  Future<void> _irCriarCategoria() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CategoriaFormView()),
    );
    if (!mounted) return;
    await _carregarCategorias(autoselecionarSeUnica: true);
  }

  String _fmtData(DateTime d) => FormatacaoServico.data(d); // [file:2]

  Future<void> _salvar() async {
    if (_isSaving) return;
    if (!_formKey.currentState!.validate()) return;

    final valor = _parseValor(_valorCtrl.text)!;
    final tOld = widget.transacaoEditar;

    final transacao = Transacao(
      id: tOld?.id,
      tipo: _tipo,
      valor: valor,
      data: _data,
      categoriaId: _categoriaId!,
      descricao: _descCtrl.text.trim().isEmpty ? null : _descCtrl.text.trim(),
      formaPagamento: _formaCtrl.text.trim().isEmpty ? null : _formaCtrl.text.trim(),
      observacoes: _notasCtrl.text.trim().isEmpty ? null : _notasCtrl.text.trim(),
      dataCriacao: tOld?.dataCriacao ?? DateTime.now(),
    );

    setState(() => _isSaving = true);

    try {
      await context.read<TransacaoViewModel>().salvar(transacao); // [file:2]
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final catVm = context.watch<CategoriaViewModel>();
    final isEdit = widget.transacaoEditar != null;
    final cats = catVm.categorias;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final semCategorias = !_isLoadingCategorias && cats.isEmpty;

    const bgLight = Color(0xFFF6F8F8);
    const bgDark = Color(0xFF101F22);
    final bgScaffold = isDark ? bgDark : bgLight;

    final surface = isDark ? const Color(0xFF1A2D31) : Colors.white;
    final fieldBorder = isDark ? const Color(0xFF2D4348) : const Color(0xFFE2E8F0);
    final muted = isDark ? const Color(0xFF94ADB2) : const Color(0xFF618389);
    final text = isDark ? Colors.white : const Color(0xFF111718);

    return Scaffold(
      backgroundColor: bgScaffold,
      body: SafeArea(
        child: Stack(
          children: [
            Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 86, 16, 140),
                children: [
                  _SegmentedTipoHtml(
                    value: _tipo,
                    onChanged: (v) async {
                      if (_tipo == v) return;
                      setState(() {
                        _tipo = v;
                        _categoriaId = null;
                      });
                      await _carregarCategorias(autoselecionarSeUnica: true);
                    },
                  ),
                  const SizedBox(height: 18),

                  // Valor (sem "VALOR" e sem "Premium Feature")
                  _ValorHeadline(
                    valorCtrl: _valorCtrl,
                    primary: primary,
                    text: text,
                    muted: muted,
                    validator: (v) {
                      final valor = _parseValor(v ?? '');
                      if (valor == null || valor <= 0) return 'Informe um valor > 0';
                      return null;
                    },
                  ),
                  const SizedBox(height: 18),

                  _FieldLabel('Categoria', muted: muted),
                  const SizedBox(height: 8),
                  if (_isLoadingCategorias) const LinearProgressIndicator(minHeight: 2),

                  // Categoria: sem ícone e dropdown com fundo branco
                  _SelectContainer(
                    surface: surface,
                    border: fieldBorder,
                    child: Theme(
                      data: Theme.of(context).copyWith(
                        canvasColor: Colors.white, // fundo do menu [file:2]
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<int?>(
                          value: _categoriaId,
                          isExpanded: true,
                          icon: Icon(Icons.expand_more, color: muted),
                          hint: Text('Selecione uma categoria', style: TextStyle(color: muted)),
                          items: [
                            const DropdownMenuItem<int?>(
                              value: null,
                              child: Text('Selecione uma categoria'),
                            ),
                            ...cats.where((c) => c.id != null).map(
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
                          onChanged: semCategorias ? null : (v) => setState(() => _categoriaId = v),
                        ),
                      ),
                    ),
                  ),

                  if (semCategorias) ...[
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: _irCriarCategoria,
                        icon: const Icon(Icons.add),
                        label: const Text('Criar categoria'),
                      ),
                    ),
                  ],

                  const SizedBox(height: 16),

                  _FieldLabel('Data', muted: muted),
                  const SizedBox(height: 8),

                  // Data: sem ícone
                  _SelectContainer(
                    surface: surface,
                    border: fieldBorder,
                    onTap: _selecionarData,
                    child: Text(
                      _fmtData(_data),
                      style: TextStyle(color: text, fontWeight: FontWeight.w800),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _FieldLabel('Descrição', muted: muted),
                  const SizedBox(height: 8),

                  // Inputs: sem ícones (pra não conflitar com o texto)
                  _InputContainer(
                    surface: surface,
                    border: fieldBorder,
                    child: TextFormField(
                      controller: _descCtrl,
                      style: TextStyle(color: text, fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: 'Ex: Jantar no restaurante',
                        hintStyle: TextStyle(color: muted),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _FieldLabel('Forma de Pagamento', muted: muted),
                  const SizedBox(height: 8),
                  _InputContainer(
                    surface: surface,
                    border: fieldBorder,
                    child: TextFormField(
                      controller: _formaCtrl,
                      style: TextStyle(color: text, fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: 'Ex: Cartão de Crédito',
                        hintStyle: TextStyle(color: muted),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  _FieldLabel('Notas (Opcional)', muted: muted),
                  const SizedBox(height: 8),
                  _InputContainer(
                    surface: surface,
                    border: fieldBorder,
                    child: TextFormField(
                      controller: _notasCtrl,
                      maxLines: 3,
                      style: TextStyle(color: text, fontWeight: FontWeight.w700),
                      decoration: InputDecoration(
                        hintText: 'Adicione observações extras aqui...',
                        hintStyle: TextStyle(color: muted),
                        border: InputBorder.none,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
                      ),
                    ),
                  ),

                  const SizedBox(height: 10),

                  // Removidos os chips "Adicionar Tag" e "Fixo mensal"
                ],
              ),
            ),

            // Top App Bar (sem os três pontinhos)
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              child: ClipRect(
                child: BackdropFilter(
                  filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
                    decoration: BoxDecoration(
                      color: bgScaffold.withOpacity(0.85),
                      border: Border(
                        bottom: BorderSide(
                          color: isDark ? const Color(0xFF2D4348) : const Color(0xFFE2E8F0),
                        ),
                      ),
                    ),
                    child: Row(
                      children: [
                        IconButton(
                          onPressed: () => Navigator.pop(context),
                          icon: Icon(Icons.close, color: text),
                        ),
                        Expanded(
                          child: Text(
                            isEdit ? 'Editar Transação' : 'Nova Transação',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w900, color: text),
                          ),
                        ),
                        const SizedBox(width: 48), // “spacer” p manter o título centralizado
                      ],
                    ),
                  ),
                ),
              ),
            ),

            // Footer fixo (botão salvar)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 18, 16, 18),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [bgScaffold, bgScaffold.withOpacity(0.0)],
                  ),
                ),
                child: SizedBox(
                  height: 62,
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: (_isSaving || semCategorias || _isLoadingCategorias) ? null : _salvar,
                    style: FilledButton.styleFrom(
                      backgroundColor: primary,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
                      textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    ),
                    icon: _isSaving
                        ? const SizedBox(
                      height: 20,
                      width: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                        : const Icon(Icons.check_circle),
                    label: Text(_isSaving ? 'Salvando...' : 'Salvar Transação'),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* -------------------------- Widgets UI -------------------------- */

class _SegmentedTipoHtml extends StatelessWidget {
  final String value; // 'despesa' | 'receita'
  final ValueChanged<String> onChanged;

  const _SegmentedTipoHtml({
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = isDark ? Colors.white.withOpacity(0.06) : Colors.black.withOpacity(0.06);

    Widget item(String v, String label) {
      final selected = value == v;
      final fg = selected ? const Color(0xFF11B4D4) : (isDark ? Colors.white60 : Colors.black54);

      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => onChanged(v),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 48,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? (isDark ? Colors.white.withOpacity(0.08) : Colors.white) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
              boxShadow: selected
                  ? [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.22 : 0.08),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                )
              ]
                  : null,
            ),
            child: Text(label, style: TextStyle(fontWeight: FontWeight.w900, color: fg)),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          item('despesa', 'Despesa'),
          const SizedBox(width: 6),
          item('receita', 'Receita'),
        ],
      ),
    );
  }
}

class _ValorHeadline extends StatelessWidget {
  final TextEditingController valorCtrl;
  final Color primary;
  final Color text;
  final Color muted;
  final String? Function(String?) validator;

  const _ValorHeadline({
    required this.valorCtrl,
    required this.primary,
    required this.text,
    required this.muted,
    required this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text('R\$', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: primary)),
        const SizedBox(width: 6),
        SizedBox(
          width: 280,
          child: TextFormField(
            controller: valorCtrl,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 48, fontWeight: FontWeight.w900, color: text),
            decoration: InputDecoration(
              hintText: '0,00',
              hintStyle: TextStyle(color: muted),
              border: InputBorder.none,
            ),
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            validator: validator,
          ),
        ),
      ],
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final Color muted;

  const _FieldLabel(this.text, {required this.muted});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w900, color: muted),
      ),
    );
  }
}

class _SelectContainer extends StatelessWidget {
  final Color surface;
  final Color border;
  final Widget child;
  final VoidCallback? onTap;

  const _SelectContainer({
    required this.surface,
    required this.border,
    required this.child,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final body = Container(
      height: 56,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      alignment: Alignment.centerLeft,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: child,
    );

    if (onTap == null) return body;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: body,
      ),
    );
  }
}

class _InputContainer extends StatelessWidget {
  final Color surface;
  final Color border;
  final Widget child;

  const _InputContainer({
    required this.surface,
    required this.border,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: child,
    );
  }
}
