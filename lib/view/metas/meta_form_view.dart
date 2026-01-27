import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/meta.dart';
import '../../viewmodels/meta_viewmodel.dart';

class MetaFormView extends StatefulWidget {
  final Meta? metaEditar;
  const MetaFormView({super.key, this.metaEditar});

  @override
  State<MetaFormView> createState() => _MetaFormViewState();
}

class _MetaFormViewState extends State<MetaFormView> {
  final formKey = GlobalKey<FormState>();

  final nomeCtrl = TextEditingController();
  final descCtrl = TextEditingController();
  final alvoCtrl = TextEditingController();
  final atualCtrl = TextEditingController();

  String tipo = 'economia'; // economia | reducao_gastos
  DateTime? dataAlvo;
  bool ativa = true;

  bool get isEdit => widget.metaEditar != null;

  // Paleta do HTML do form
  static const _primary = Color(0xFF11B4D4);
  static const _secondary = Color(0xFFA855F7);

  static const _bgLight = Color(0xFFF6F8F8);
  static const _bgDark = Color(0xFF101F22);
  static const _textLight = Color(0xFF111718);

  @override
  void initState() {
    super.initState();
    final m = widget.metaEditar;
    if (m != null) {
      nomeCtrl.text = m.nome;
      descCtrl.text = m.descricao ?? '';
      alvoCtrl.text = m.valorAlvo.toStringAsFixed(2).replaceAll('.', ',');
      atualCtrl.text = m.valorAtual.toStringAsFixed(2).replaceAll('.', ',');
      tipo = m.tipo;
      dataAlvo = m.dataAlvo;
      ativa = m.ativa;
    }
  }

  @override
  void dispose() {
    nomeCtrl.dispose();
    descCtrl.dispose();
    alvoCtrl.dispose();
    atualCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDataAlvo() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
      initialDate: dataAlvo ?? DateTime(now.year, 12, 31),
    );
    if (picked != null) setState(() => dataAlvo = picked);
  }

  String _fmtDate(DateTime d) =>
      '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}/${d.year}';

  double _parseMoney(String raw) {
    // aceita "1.234,56" ou "1234,56"
    return double.parse(raw.replaceAll('.', '').replaceAll(',', '.'));
  }

  Future<void> _salvar() async {
    final vm = context.read<MetaViewModel>();
    if (!formKey.currentState!.validate()) return;

    final alvo = _parseMoney(alvoCtrl.text);
    final atual = atualCtrl.text.trim().isEmpty ? 0.0 : (_parseMoney(atualCtrl.text));

    final old = widget.metaEditar;
    final meta = Meta(
      id: old?.id,
      nome: nomeCtrl.text.trim(),
      descricao: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
      valorAlvo: alvo,
      valorAtual: atual,
      dataAlvo: dataAlvo ?? DateTime(DateTime.now().year, 12, 31),
      tipo: tipo,
      ativa: ativa,
      dataCriacao: old?.dataCriacao ?? DateTime.now(),
    );

    try {
      await vm.salvar(meta);
      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? _bgDark : _bgLight;
    final surface = isDark ? const Color(0xFF1A2A2D) : Colors.white;
    final border = isDark ? const Color(0xFF223437) : const Color(0xFFEFF3F3);
    final fieldBorder = isDark ? const Color(0xFF2B4247) : const Color(0xFFE5E7EB);
    final textColor = isDark ? Colors.white : _textLight;
    final labelColor = isDark ? Colors.grey[300]! : const Color(0xFF6B7280);
    final hintColor = isDark ? Colors.grey[600]! : Colors.grey[400]!;

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBar(
                  title: 'Configurar Meta',
                  onBack: () => Navigator.pop(context),
                  isDark: isDark,
                ),
                Expanded(
                  child: Form(
                    key: formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 14, 16, 140),
                      children: [
                        // HERO: Valor alvo grande (igual HTML)
                        _HeroTargetAmount(
                          controller: alvoCtrl,
                          surface: surface,
                          border: border,
                          textColor: textColor,
                          labelColor: labelColor,
                          hintColor: hintColor,
                          primary: _primary,
                        ),

                        const SizedBox(height: 16),

                        _FieldLabel('Nome da Meta', color: labelColor),
                        const SizedBox(height: 8),
                        _Input(
                          controller: nomeCtrl,
                          hint: 'Ex: Viagem para o Japão',
                          borderColor: fieldBorder,
                          fill: surface,
                          hintColor: hintColor,
                          textColor: textColor,
                          validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
                        ),

                        const SizedBox(height: 14),

                        _FieldLabel('Descrição', color: labelColor),
                        const SizedBox(height: 8),
                        _Input(
                          controller: descCtrl,
                          hint: 'Detalhes sobre sua meta financeira...',
                          borderColor: fieldBorder,
                          fill: surface,
                          hintColor: hintColor,
                          textColor: textColor,
                          maxLines: 4,
                        ),

                        const SizedBox(height: 16),

                        _FieldLabel('Tipo de Meta', color: labelColor),
                        const SizedBox(height: 10),
                        _SegmentedTipoMeta(
                          value: tipo,
                          onChanged: (v) => setState(() => tipo = v),
                          isDark: isDark,
                          surface: surface,
                          primary: _primary,
                          border: border,
                        ),

                        const SizedBox(height: 16),

                        _FieldLabel('Data Alvo', color: labelColor),
                        const SizedBox(height: 8),
                        _DatePickerTile(
                          value: dataAlvo == null ? 'Selecionar data limite' : _fmtDate(dataAlvo!),
                          isPlaceholder: dataAlvo == null,
                          onTap: _pickDataAlvo,
                          isDark: isDark,
                          surface: surface,
                          border: fieldBorder,
                          secondary: _secondary,
                        ),

                        const SizedBox(height: 16),

                        // Campo opcional (mantém seu "valor atual")
                        _FieldLabel('Valor Atual (opcional)', color: labelColor),
                        const SizedBox(height: 8),
                        _MoneyInput(
                          controller: atualCtrl,
                          hint: '0,00',
                          surface: surface,
                          border: fieldBorder,
                          textColor: textColor,
                          hintColor: hintColor,
                        ),

                        const SizedBox(height: 14),

                        // Toggle ativa (você já tem essa regra)
                        _ActiveSwitch(
                          value: ativa,
                          onChanged: (v) => setState(() => ativa = v),
                          isDark: isDark,
                          primary: _primary,
                          textColor: textColor,
                          muted: labelColor,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            // FOOTER fixo (igual HTML)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: _BottomSaveBar(
                primary: _primary,
                isDark: isDark,
                onSave: _salvar,
                label: isEdit ? 'Salvar Alterações' : 'Salvar Meta',
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ---------------- TOP BAR ---------------- */

class _TopBar extends StatelessWidget {
  final String title;
  final VoidCallback onBack;
  final bool isDark;

  const _TopBar({required this.title, required this.onBack, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final bg = (isDark ? const Color(0xFF101F22) : const Color(0xFFF6F8F8)).withOpacity(0.85);
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEFF3F3);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          decoration: BoxDecoration(
            color: bg,
            border: Border(bottom: BorderSide(color: border)),
          ),
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_ios_new, size: 18, color: isDark ? Colors.white : const Color(0xFF111718)),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF111718),
                  ),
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

/* ---------------- UI PARTS ---------------- */

class _HeroTargetAmount extends StatelessWidget {
  final TextEditingController controller;
  final Color surface;
  final Color border;
  final Color textColor;
  final Color labelColor;
  final Color hintColor;
  final Color primary;

  const _HeroTargetAmount({
    required this.controller,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.labelColor,
    required this.hintColor,
    required this.primary,
  });

  double? _tryParseMoney(String raw) {
    final s = raw.trim();
    if (s.isEmpty) return null;
    final n = double.tryParse(s.replaceAll('.', '').replaceAll(',', '.'));
    return n;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFA855F7).withOpacity(0.10), // “purple glow”
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Valor Alvo', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: labelColor)),
          const SizedBox(height: 10),
          Row(
            children: [
              Text('R\$',
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w900,
                    color: primary,
                  )),
              const SizedBox(width: 8),
              Expanded(
                child: TextFormField(
                  controller: controller,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  validator: (v) {
                    final n = _tryParseMoney(v ?? '');
                    if (n == null || n <= 0) return 'Informe um valor alvo válido';
                    return null;
                  },
                  style: TextStyle(fontSize: 40, fontWeight: FontWeight.w900, color: textColor, height: 1.05),
                  decoration: InputDecoration(
                    hintText: '0,00',
                    hintStyle: TextStyle(color: hintColor, fontSize: 40, fontWeight: FontWeight.w900),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ),
              Icon(Icons.payments_outlined, color: isDark ? Colors.grey[500] : Colors.grey[400]),
            ],
          ),
        ],
      ),
    );
  }
}

class _FieldLabel extends StatelessWidget {
  final String text;
  final Color color;

  const _FieldLabel(this.text, {required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 2),
      child: Text(text, style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: color)),
    );
  }
}

class _Input extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Color borderColor;
  final Color fill;
  final Color hintColor;
  final Color textColor;
  final int maxLines;
  final String? Function(String?)? validator;

  const _Input({
    required this.controller,
    required this.hint,
    required this.borderColor,
    required this.fill,
    required this.hintColor,
    required this.textColor,
    this.maxLines = 1,
    this.validator,
  });

  static const _primary = Color(0xFF11B4D4);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      validator: validator,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: hintColor, fontWeight: FontWeight.w600),
        filled: true,
        fillColor: fill,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderColor)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: borderColor)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _primary, width: 1.4)),
      ),
      style: TextStyle(color: textColor, fontWeight: FontWeight.w700),
    );
  }
}

class _SegmentedTipoMeta extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  final bool isDark;
  final Color surface;
  final Color primary;
  final Color border;

  const _SegmentedTipoMeta({
    required this.value,
    required this.onChanged,
    required this.isDark,
    required this.surface,
    required this.primary,
    required this.border,
  });

  @override
  Widget build(BuildContext context) {
    final base = isDark ? const Color(0xFF1B2A2D) : const Color(0xFFF1F5F5);

    Widget item({
      required String key,
      required String label,
      required IconData icon,
    }) {
      final selected = value == key;

      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onChanged(key),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            height: 46,
            decoration: BoxDecoration(
              color: selected ? surface : Colors.transparent,
              borderRadius: BorderRadius.circular(12),
              boxShadow: selected
                  ? [
                BoxShadow(
                  color: Colors.black.withOpacity(isDark ? 0.25 : 0.06),
                  blurRadius: 12,
                  offset: const Offset(0, 5),
                )
              ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(icon, size: 20, color: selected ? primary : (isDark ? Colors.grey[400] : Colors.grey[600])),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 13,
                    color: selected ? primary : (isDark ? Colors.grey[400] : Colors.grey[600]),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: base,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border.withOpacity(0.0)),
      ),
      child: Row(
        children: [
          item(key: 'economia', label: 'Economia', icon: Icons.savings_outlined),
          const SizedBox(width: 8),
          item(key: 'reducao_gastos', label: 'Redução', icon: Icons.trending_down),
        ],
      ),
    );
  }
}

class _DatePickerTile extends StatelessWidget {
  final String value;
  final bool isPlaceholder;
  final VoidCallback onTap;

  final bool isDark;
  final Color surface;
  final Color border;
  final Color secondary;

  const _DatePickerTile({
    required this.value,
    required this.isPlaceholder,
    required this.onTap,
    required this.isDark,
    required this.surface,
    required this.border,
    required this.secondary,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: surface,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Container(
          height: 56,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
          ),
          child: Row(
            children: [
              Icon(Icons.calendar_today, size: 18, color: isPlaceholder ? Colors.grey[400] : secondary),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  value,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w800,
                    color: isPlaceholder ? (isDark ? Colors.grey[500] : const Color(0xFF6B7280)) : (isDark ? Colors.white : const Color(0xFF111718)),
                  ),
                ),
              ),
              Icon(Icons.chevron_right, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }
}

class _MoneyInput extends StatelessWidget {
  final TextEditingController controller;
  final String hint;
  final Color surface;
  final Color border;
  final Color textColor;
  final Color hintColor;

  const _MoneyInput({
    required this.controller,
    required this.hint,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.hintColor,
  });

  static const _primary = Color(0xFF11B4D4);

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      decoration: InputDecoration(
        prefixText: 'R\$ ',
        prefixStyle: TextStyle(fontWeight: FontWeight.w800, color: Colors.grey[500]),
        hintText: hint,
        hintStyle: TextStyle(color: hintColor, fontWeight: FontWeight.w600),
        filled: true,
        fillColor: surface,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border)),
        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: BorderSide(color: border)),
        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(16), borderSide: const BorderSide(color: _primary, width: 1.4)),
      ),
      style: TextStyle(color: textColor, fontWeight: FontWeight.w800),
    );
  }
}

class _ActiveSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;

  final bool isDark;
  final Color primary;
  final Color textColor;
  final Color muted;

  const _ActiveSwitch({
    required this.value,
    required this.onChanged,
    required this.isDark,
    required this.primary,
    required this.textColor,
    required this.muted,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Meta ativa', style: TextStyle(fontWeight: FontWeight.w900, color: textColor)),
                const SizedBox(height: 4),
                Text('Exibir no painel principal', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: muted)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeTrackColor: primary,
            activeColor: Colors.white,
          ),
        ],
      ),
    );
  }
}

/* ---------------- BOTTOM BAR ---------------- */

class _BottomSaveBar extends StatelessWidget {
  final Color primary;
  final bool isDark;
  final VoidCallback onSave;
  final String label;

  const _BottomSaveBar({
    required this.primary,
    required this.isDark,
    required this.onSave,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final bg = (isDark ? const Color(0xFF101F22) : const Color(0xFFF6F8F8)).withOpacity(0.92);
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEFF3F3);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          decoration: BoxDecoration(
            color: bg,
            border: Border(top: BorderSide(color: border)),
          ),
          child: SizedBox(
            height: 56,
            width: double.infinity,
            child: FilledButton.icon(
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                elevation: 10,
              ),
              onPressed: onSave,
              icon: const Icon(Icons.check_circle),
              label: Text(label),
            ),
          ),
        ),
      ),
    );
  }
}
