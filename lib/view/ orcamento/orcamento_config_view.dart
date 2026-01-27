import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../viewmodels/orcamento_viewmodel.dart';

class OrcamentoConfigView extends StatefulWidget {
  final int categoriaId;
  final String categoriaNome;
  final double limiteAtual;

  const OrcamentoConfigView({
    super.key,
    required this.categoriaId,
    required this.categoriaNome,
    required this.limiteAtual,
  });

  @override
  State<OrcamentoConfigView> createState() => _OrcamentoConfigViewState();
}

class _OrcamentoConfigViewState extends State<OrcamentoConfigView> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _ctrl;

  bool _salvando = false;

  // Azul usado no orçamento
  static const _primary = Color(0xFF11B4D4);

  // Backgrounds (igual vibe do HTML)
  static const _bgLight = Color(0xFFF8FAFC);
  static const _bgDark = Color(0xFF171121);

  // Texto
  static const _textLight = Color(0xFF141117);

  // Info teal (igual HTML)
  static const _infoTealBgLight = Color(0xFFE6F6F4);
  static const _infoTealText = Color(0xFF0D9488);

  // Danger
  static const _danger = Color(0xFFEF4444);

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: widget.limiteAtual > 0 ? widget.limiteAtual.toStringAsFixed(2).replaceAll('.', ',') : '0,00',
    );
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  double? _parseValor() {
    final raw = _ctrl.text.trim();
    if (raw.isEmpty) return null;
    final normalized = raw.replaceAll('.', '').replaceAll(',', '.');
    return double.tryParse(normalized);
  }

  Future<void> _salvar() async {
    if (_salvando) return;

    final okForm = _formKey.currentState?.validate() ?? false;
    if (!okForm) return;

    final valor = _parseValor();
    if (valor == null || valor <= 0) return;

    setState(() => _salvando = true);
    try {
      await context.read<OrcamentoViewModel>().definirLimite(
        categoriaId: widget.categoriaId,
        valorLimite: valor,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  Future<void> _remover() async {
    if (_salvando) return;

    setState(() => _salvando = true);
    try {
      await context.read<OrcamentoViewModel>().removerLimite(categoriaId: widget.categoriaId);

      if (!mounted) return;
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrcamentoViewModel>();
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bg = isDark ? _bgDark : _bgLight;
    final surface = isDark ? const Color(0xFF251B33) : Colors.white;
    final border = isDark ? const Color(0xFF352A45) : const Color(0xFFF0EFF2);
    final muted = isDark ? const Color(0xFFA199B0) : const Color(0xFF716487);

    final mesAno = '${vm.mes.toString().padLeft(2, '0')}/${vm.ano}';
    final mesLabel = 'Mês: $mesAno';

    return Scaffold(
      backgroundColor: bg,
      body: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                _TopBarOrcamento(
                  title: 'Definir Orçamento',
                  primary: _primary,
                  onBack: () => Navigator.pop(context, false),
                ),
                Expanded(
                  child: Form(
                    key: _formKey,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 170),
                      children: [
                        const SizedBox(height: 12),

                        // Headline
                        Column(
                          children: [
                            Text(
                              widget.categoriaNome,
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.2,
                                color: isDark ? Colors.white : _textLight,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              mesLabel,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w600,
                                color: muted,
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 22),

                        // Card input (igual HTML)
                        Container(
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: surface,
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withOpacity(isDark ? 0.18 : 0.06),
                                blurRadius: 20,
                                offset: const Offset(0, 10),
                              )
                            ],
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Valor do Limite'.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w900,
                                  letterSpacing: 1.1,
                                  color: muted,
                                ),
                              ),
                              const SizedBox(height: 12),

                              Row(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text('R\$',
                                      style: TextStyle(
                                        color: _primary,
                                        fontSize: 30,
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                      )),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: TextFormField(
                                      controller: _ctrl,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                      style: TextStyle(
                                        fontSize: 46,
                                        fontWeight: FontWeight.w900,
                                        height: 1.0,
                                        color: isDark ? Colors.white : _textLight,
                                      ),
                                      decoration: InputDecoration(
                                        hintText: '0,00',
                                        hintStyle: TextStyle(
                                          color: isDark ? const Color(0xFF5A5266) : const Color(0xFFDFDCE5),
                                          fontWeight: FontWeight.w900,
                                        ),
                                        border: InputBorder.none,
                                        isDense: true,
                                        contentPadding: EdgeInsets.zero,
                                      ),
                                      validator: (_) {
                                        final v = _parseValor();
                                        if (v == null || v <= 0) return 'Informe um limite válido (> 0).';
                                        return null;
                                      },
                                    ),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 16),
                              Container(height: 1, color: border),
                              const SizedBox(height: 12),

                              Row(
                                children: [
                                  Icon(Icons.info_outline, size: 16, color: muted),
                                  const SizedBox(width: 8),
                                  Text(
                                    'Limite atual: ${FormatacaoServico.moeda(widget.limiteAtual)}',
                                    style: TextStyle(fontSize: 14, color: muted, fontWeight: FontWeight.w500),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 16),

                        // Insight card (teal, igual HTML)
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: isDark ? _infoTealBgLight.withOpacity(0.10) : _infoTealBgLight,
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(color: _infoTealText.withOpacity(0.12)),
                          ),
                          child: Column(
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Container(
                                    width: 40,
                                    height: 40,
                                    decoration: BoxDecoration(
                                      color: _infoTealText.withOpacity(0.10),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(Icons.lightbulb_outline, color: _infoTealText),
                                  ),
                                  const SizedBox(width: 14),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        const Text(
                                          'Dica de Orçamento',
                                          style: TextStyle(
                                            color: _infoTealText,
                                            fontWeight: FontWeight.w900,
                                            fontSize: 16,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          'Este limite ajudará você a controlar seus gastos mensais com '
                                              '${widget.categoriaNome}. Notificaremos você quando atingir 80% do valor.',
                                          style: TextStyle(
                                            color: isDark ? const Color(0xFFD1D5DB) : const Color(0xFF4B5563),
                                            fontSize: 13,
                                            height: 1.35,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 10),
                              Align(
                                alignment: Alignment.centerLeft,
                                child: TextButton.icon(
                                  onPressed: () {},
                                  icon: const SizedBox.shrink(),
                                  label: const Text('Saiba mais'),
                                  style: TextButton.styleFrom(
                                    foregroundColor: _infoTealText,
                                    textStyle: const TextStyle(fontWeight: FontWeight.w900),
                                    padding: const EdgeInsets.only(left: 54),
                                  ),
                                ),
                              ),
                            ],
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
              child: _BottomActions(
                isDark: isDark,
                primary: _primary,
                onSalvar: _salvando ? null : _salvar,
                onCancelar: _salvando ? null : () => Navigator.pop(context, false),
                onRemover: (!_salvando) ? _remover : null,
                salvando: _salvando,
                showRemover: true,
                danger: _danger,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TopBarOrcamento extends StatelessWidget {
  final String title;
  final Color primary;
  final VoidCallback onBack;

  const _TopBarOrcamento({
    required this.title,
    required this.primary,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = (isDark ? const Color(0xFF171121) : const Color(0xFFF8FAFC)).withOpacity(0.90);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(8, 10, 8, 8),
          color: bg,
          child: Row(
            children: [
              IconButton(
                onPressed: onBack,
                icon: Icon(Icons.arrow_back_ios_new, color: primary, size: 20),
              ),
              Expanded(
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF141117),
                  ),
                ),
              ),
              const SizedBox(width: 44),
            ],
          ),
        ),
      ),
    );
  }
}

class _BottomActions extends StatelessWidget {
  final bool isDark;
  final Color primary;
  final Color danger;

  final VoidCallback? onSalvar;
  final VoidCallback? onCancelar;
  final VoidCallback? onRemover;

  final bool salvando;
  final bool showRemover;

  const _BottomActions({
    required this.isDark,
    required this.primary,
    required this.danger,
    required this.onSalvar,
    required this.onCancelar,
    required this.onRemover,
    required this.salvando,
    required this.showRemover,
  });

  @override
  Widget build(BuildContext context) {
    final bg = (isDark ? const Color(0xFF171121) : Colors.white).withOpacity(0.85);
    final border = isDark ? const Color(0xFF352A45) : const Color(0xFFDFDCE5);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 18),
          decoration: BoxDecoration(
            color: bg,
            border: Border(top: BorderSide(color: border)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                height: 54,
                width: double.infinity,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 16),
                    elevation: 6,
                  ),
                  onPressed: onSalvar,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (salvando) ...[
                        const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                        ),
                        const SizedBox(width: 10),
                        const Text('Salvando...'),
                      ] else ...[
                        const Text('Salvar Orçamento'),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                height: 44,
                width: double.infinity,
                child: TextButton(
                  style: TextButton.styleFrom(
                    foregroundColor: isDark ? Colors.white : const Color(0xFF141117),
                    textStyle: const TextStyle(fontWeight: FontWeight.w900, fontSize: 14),
                  ),
                  onPressed: onCancelar,
                  child: const Text('Cancelar'),
                ),
              ),
              if (showRemover) ...[
                const SizedBox(height: 4),
                SizedBox(
                  height: 44,
                  width: double.infinity,
                  child: TextButton.icon(
                    onPressed: onRemover,
                    icon: Icon(Icons.delete_outline, color: danger, size: 20),
                    label: Text('Remover limite', style: TextStyle(color: danger, fontWeight: FontWeight.w900)),
                    style: TextButton.styleFrom(
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
