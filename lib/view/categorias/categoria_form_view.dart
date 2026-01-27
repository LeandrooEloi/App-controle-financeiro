import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/categoria.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../shared/app_icones_categoria.dart'; // helper acima

class CategoriaFormView extends StatefulWidget {
  final Categoria? categoriaEditar;
  const CategoriaFormView({super.key, this.categoriaEditar});

  @override
  State<CategoriaFormView> createState() => _CategoriaFormViewState();
}

class _CategoriaFormViewState extends State<CategoriaFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();

  String _tipoPermitido = 'despesa'; // 'despesa' | 'receita' | 'ambos' [file:2]
  int _cor = 0xFF11B4D4; // primary do Stitch (ajustável)
  String _icone = AppIconesCategoria.restaurant;

  bool _ehFixa = false;
  bool _ativa = true;

  // Paleta do HTML (12 cores)
  static const List<int> _cores = [
    0xFF11B4D4, // primary
    0xFFA78BFA, // secondary-purple
    0xFFF472B6,
    0xFFFB923C,
    0xFF4ADE80,
    0xFF2DD4BF,
    0xFF60A5FA,
    0xFF818CF8,
    0xFFF87171,
    0xFFFBBF24,
    0xFFA1A1AA,
    0xFF334155,
  ];

  @override
  void initState() {
    super.initState();
    final c = widget.categoriaEditar;
    if (c != null) {
      _nomeCtrl.text = c.nome;
      _tipoPermitido = c.tipoPermitido; // 'ambos'|'receita'|'despesa' [file:2]
      _cor = c.cor;
      _icone = c.icone;
      _ehFixa = c.ehFixa;
      _ativa = c.ativa;
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    super.dispose();
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;

    final old = widget.categoriaEditar;
    final cat = Categoria(
      id: old?.id,
      nome: _nomeCtrl.text.trim(),
      cor: _cor,
      icone: _icone, // STRING salva no SQLite [file:2]
      tipoPermitido: _tipoPermitido,
      ehFixa: _ehFixa,
      ativa: _ativa,
      dataCriacao: old?.dataCriacao ?? DateTime.now(),
    );

    try {
      await context.read<CategoriaViewModel>().salvar(cat);
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    const primary = Color(0xFF11B4D4);
    const bgLight = Color(0xFFF6F8F8);
    const bgDark = Color(0xFF101F22);

    final scaffoldBg = isDark ? bgDark : bgLight;
    final surface = isDark ? const Color(0xFF1A2D31) : Colors.white;
    final border = isDark ? const Color(0xFF2A3F43) : const Color(0xFFDBE4E6);
    final muted = isDark ? Colors.white60 : const Color(0xFF618389);

    final isEdit = widget.categoriaEditar != null;

    return Scaffold(
      backgroundColor: scaffoldBg,
      body: SafeArea(
        child: Column(
          children: [
            _TopBarStitch(
              title: isEdit ? 'Editar Categoria' : 'Criar Categoria',
              onBack: () => Navigator.pop(context),
              isDark: isDark,
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  children: [
                    const SizedBox(height: 6),

                    _LabelStitch('Nome da Categoria', isDark: isDark),
                    const SizedBox(height: 8),
                    TextFormField(
                      controller: _nomeCtrl,
                      validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
                      decoration: InputDecoration(
                        hintText: 'Ex: Supermercado',
                        filled: true,
                        fillColor: surface,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: border),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide(color: primary.withOpacity(0.7), width: 1.4),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),

                    _LabelStitch('Tipo de Lançamento', isDark: isDark),
                    const SizedBox(height: 10),
                    _Segmented3Stitch(
                      value: _tipoPermitido,
                      onChanged: (v) => setState(() => _tipoPermitido = v),
                      isDark: isDark,
                    ),

                    const SizedBox(height: 22),

                    _LabelStitch('Ícone', isDark: isDark),
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 74,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: AppIconesCategoria.keys.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 14),
                        itemBuilder: (_, i) {
                          final key = AppIconesCategoria.keys[i];
                          final selected = key == _icone;

                          return InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => setState(() => _icone = key),
                            child: Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: selected
                                    ? primary.withOpacity(0.10)
                                    : (isDark ? const Color(0xFF1A2D31) : bgLight),
                                border: Border.all(
                                  color: selected ? primary : Colors.transparent,
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                AppIconesCategoria.fromKey(key),
                                color: selected ? primary : muted,
                                size: 28,
                              ),
                            ),
                          );
                        },
                      ),
                    ),

                    const SizedBox(height: 22),

                    _LabelStitch('Cor da Categoria', isDark: isDark),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: _cores.length,
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 6,
                        crossAxisSpacing: 14,
                        mainAxisSpacing: 14,
                      ),
                      itemBuilder: (_, i) {
                        final c = _cores[i];
                        final selected = c == _cor;

                        return InkWell(
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => setState(() => _cor = c),
                          child: Container(
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: Color(c),
                              border: Border.all(
                                color: selected ? (isDark ? const Color(0xFF1A2D31) : Colors.white) : Colors.transparent,
                                width: 4,
                              ),
                              boxShadow: selected
                                  ? [BoxShadow(color: Color(c).withOpacity(0.35), blurRadius: 0, spreadRadius: 2)]
                                  : null,
                            ),
                            child: selected
                                ? const Center(child: Icon(Icons.check, color: Colors.white, size: 18))
                                : null,
                          ),
                        );
                      },
                    ),

                    const SizedBox(height: 24),

                    // Card do switch (igual HTML)
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: (isDark ? const Color(0xFF1A2D31) : const Color(0xFFF6F8F8)).withOpacity(0.6),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border.withOpacity(0.6)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Categoria Fixa',
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: isDark ? Colors.white : const Color(0xFF111718))),
                                const SizedBox(height: 4),
                                Text(
                                  'Repetir automaticamente todos os meses',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: muted),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _ehFixa,
                            onChanged: (v) => setState(() => _ehFixa = v),
                            activeColor: Colors.white,
                            activeTrackColor: primary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 18),

                    // (Opcional) ativa/inativa, mantém seu model [file:2]
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: surface,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: border),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Categoria Ativa',
                                    style: TextStyle(fontWeight: FontWeight.w900, fontSize: 15, color: isDark ? Colors.white : const Color(0xFF111718))),
                                const SizedBox(height: 4),
                                Text('Permitir lançamentos nesta categoria',
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: muted)),
                              ],
                            ),
                          ),
                          Switch(
                            value: _ativa,
                            onChanged: (v) => setState(() => _ativa = v),
                            activeColor: Colors.white,
                            activeTrackColor: primary,
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 120),
                  ],
                ),
              ),
            ),

            // Footer fixo igual HTML
            _FooterSalvarStitch(
              isDark: isDark,
              onSalvar: _salvar,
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

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 6),
      color: isDark ? const Color(0xFF101F22) : Colors.white,
      child: Row(
        children: [
          IconButton(
            onPressed: onBack,
            icon: const Icon(Icons.arrow_back, size: 26),
          ),
          Expanded(
            child: Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
            ),
          ),
          const SizedBox(width: 48),
        ],
      ),
    );
  }
}

class _LabelStitch extends StatelessWidget {
  final String text;
  final bool isDark;

  const _LabelStitch(this.text, {required this.isDark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w800,
          color: isDark ? Colors.white70 : const Color(0xFF111718),
        ),
      ),
    );
  }
}

class _Segmented3Stitch extends StatelessWidget {
  final String value; // 'despesa'|'receita'|'ambos'
  final ValueChanged<String> onChanged;
  final bool isDark;

  const _Segmented3Stitch({
    required this.value,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF11B4D4);
    final bg = isDark ? const Color(0xFF1A2D31) : const Color(0xFFF6F8F8);

    Widget chip(String key, String label) {
      final selected = value == key;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onChanged(key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 42,
            decoration: BoxDecoration(
              color: selected ? primary : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected ? [BoxShadow(color: Colors.black.withOpacity(isDark ? 0.25 : 0.08), blurRadius: 10, offset: const Offset(0, 2))] : null,
            ),
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: selected ? FontWeight.w900 : FontWeight.w700,
                color: selected ? Colors.white : (isDark ? Colors.white60 : const Color(0xFF618389)),
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          chip('despesa', 'Despesa'),
          const SizedBox(width: 6),
          chip('receita', 'Receita'),
          const SizedBox(width: 6),
          chip('ambos', 'Ambos'),
        ],
      ),
    );
  }
}

class _FooterSalvarStitch extends StatelessWidget {
  final bool isDark;
  final VoidCallback onSalvar;

  const _FooterSalvarStitch({
    required this.isDark,
    required this.onSalvar,
  });

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF11B4D4);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF101F22) : Colors.white,
        border: Border(top: BorderSide(color: isDark ? const Color(0xFF1A2D31) : const Color(0xFFF6F8F8))),
      ),
      child: SizedBox(
        height: 56,
        width: double.infinity,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 8,
            shadowColor: primary.withOpacity(0.30),
            textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
          ),
          onPressed: onSalvar,
          child: const Text('Salvar Alterações'),
        ),
      ),
    );
  }
}
