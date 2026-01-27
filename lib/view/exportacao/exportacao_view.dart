import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../services/formatacao_servico.dart';
import '../../viewmodels/exportacao_viewmodel.dart';

class ExportacaoView extends StatefulWidget {
  const ExportacaoView({super.key});

  @override
  State<ExportacaoView> createState() => _ExportacaoViewState();
}

class _ExportacaoViewState extends State<ExportacaoView> {
  static const _primary = Color(0xFF11B4D4); // do seu layout novo
  static const _secondary = Color(0xFF9333EA);
  static const _bgLight = Color(0xFFF6F8F8);
  static const _bgDark = Color(0xFF101F22);
  static const _textLight = Color(0xFF111718);

  ExportFormat _format = ExportFormat.pdf;

  Future<void> _pickDate(
      BuildContext context, {
        required DateTime initial,
        required void Function(DateTime) onPicked,
      }) async {
    final d = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );
    if (d != null) onPicked(d);
  }

  Future<void> _gerar(ExportacaoViewModel vm) async {
    if (vm.estado == EstadoExportacao.carregando) return;

    if (_format == ExportFormat.pdf) {
      await vm.exportarPdf();
    } else {
      await vm.exportarCsv();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ExportacaoViewModel>(
      builder: (context, vm, _) {
        final isDark = Theme.of(context).brightness == Brightness.dark;

        final bg = isDark ? _bgDark : _bgLight;
        final surface = isDark ? const Color(0xFF0F1618) : Colors.white;
        final border = isDark ? const Color(0xFF213033) : const Color(0xFFEFF3F3);
        final muted = isDark ? Colors.grey[400]! : const Color(0xFF6B7280);
        final textColor = isDark ? Colors.white : _textLight;

        final carregando = vm.estado == EstadoExportacao.carregando;

        return Scaffold(
          backgroundColor: bg,
          body: SafeArea(
            child: Stack(
              children: [
                Column(
                  children: [
                    _TopBarExportar(
                      title: 'Exportar Dados',
                      primary: _primary,
                      onBack: () => Navigator.pop(context),
                    ),
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 10, 16, 160),
                        children: [
                          const SizedBox(height: 6),

                          Text(
                            'Período',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor),
                          ),
                          const SizedBox(height: 10),

                          _DateCard(
                            title: 'Data Inicial',
                            value: FormatacaoServico.data(vm.inicio),
                            primary: _primary,
                            surface: surface,
                            border: border,
                            textColor: textColor,
                            mutedColor: muted,
                            enabled: !carregando,
                            onTap: () => _pickDate(
                              context,
                              initial: vm.inicio,
                              onPicked: vm.setInicio,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _DateCard(
                            title: 'Data Final',
                            value: FormatacaoServico.data(vm.fim),
                            primary: _primary,
                            surface: surface,
                            border: border,
                            textColor: textColor,
                            mutedColor: muted,
                            enabled: !carregando,
                            onTap: () => _pickDate(
                              context,
                              initial: vm.fim,
                              onPicked: vm.setFim,
                            ),
                          ),

                          const SizedBox(height: 22),

                          Text(
                            'Formato do Arquivo',
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900, color: textColor),
                          ),
                          const SizedBox(height: 12),

                          Row(
                            children: [
                              Expanded(
                                child: _FormatCard(
                                  selected: _format == ExportFormat.pdf,
                                  title: 'Documento PDF',
                                  icon: Icons.picture_as_pdf,
                                  accent: _primary,
                                  surface: surface,
                                  border: border,
                                  textColor: textColor,
                                  enabled: !carregando,
                                  onTap: () => setState(() => _format = ExportFormat.pdf),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: _FormatCard(
                                  selected: _format == ExportFormat.csv,
                                  title: 'Arquivo CSV',
                                  icon: Icons.table_view,
                                  accent: _secondary,
                                  surface: surface,
                                  border: border,
                                  textColor: textColor,
                                  enabled: !carregando,
                                  onTap: () => setState(() => _format = ExportFormat.csv),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 18),

                          _InfoNote(
                            primary: _primary,
                            isDark: isDark,
                            text:
                            'O relatório incluirá todas as transações do período selecionado. '
                                'No PDF, também exportamos gráficos e resumos (quando disponíveis).',
                          ),

                          const SizedBox(height: 18),

                          if (vm.estado == EstadoExportacao.carregando)
                            const Center(
                              child: Padding(
                                padding: EdgeInsets.symmetric(vertical: 10),
                                child: CircularProgressIndicator(),
                              ),
                            ),

                          if (vm.estado == EstadoExportacao.erro)
                            _StatusBox(
                              kind: _StatusKind.error,
                              title: 'Erro ao exportar',
                              subtitle: vm.erro ?? 'Erro desconhecido',
                              isDark: isDark,
                            ),

                          if (vm.estado == EstadoExportacao.sucesso)
                            _StatusBox(
                              kind: _StatusKind.success,
                              title: 'Arquivo exportado com sucesso!',
                              subtitle: 'Arquivo gerado e pronto para compartilhar.',
                              isDark: isDark,
                            ),
                        ],
                      ),
                    ),
                  ],
                ),

                // Footer fixo (igual HTML)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: _BottomAction(
                    primary: _primary,
                    isDark: isDark,
                    loading: carregando,
                    onPressed: carregando ? null : () => _gerar(vm),
                    label: 'Gerar Arquivo',
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

enum ExportFormat { pdf, csv }

/* ------------------ TOP BAR ------------------ */

class _TopBarExportar extends StatelessWidget {
  final String title;
  final Color primary;
  final VoidCallback onBack;

  const _TopBarExportar({
    required this.title,
    required this.primary,
    required this.onBack,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bg = (isDark ? const Color(0xFF101F22) : Colors.white).withOpacity(0.85);
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEEF2F2);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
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
                    fontSize: 18,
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

/* ------------------ DATE CARD ------------------ */

class _DateCard extends StatelessWidget {
  final String title;
  final String value;
  final Color primary;
  final Color surface;
  final Color border;
  final Color textColor;
  final Color mutedColor;
  final bool enabled;
  final VoidCallback onTap;

  const _DateCard({
    required this.title,
    required this.value,
    required this.primary,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.mutedColor,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.65,
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(color: mutedColor, fontWeight: FontWeight.w700, fontSize: 12)),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: Text(value, style: TextStyle(color: textColor, fontWeight: FontWeight.w900, fontSize: 16)),
                    ),
                    Icon(Icons.calendar_today, color: primary, size: 18),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ------------------ FORMAT CARD ------------------ */

class _FormatCard extends StatelessWidget {
  final bool selected;
  final String title;
  final IconData icon;
  final Color accent;
  final Color surface;
  final Color border;
  final Color textColor;
  final bool enabled;
  final VoidCallback onTap;

  const _FormatCard({
    required this.selected,
    required this.title,
    required this.icon,
    required this.accent,
    required this.surface,
    required this.border,
    required this.textColor,
    required this.enabled,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cardBorder = selected ? accent : border;
    final cardBorderWidth = selected ? 2.0 : 1.0;

    return Opacity(
      opacity: enabled ? 1 : 0.65,
      child: Material(
        color: surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: enabled ? onTap : null,
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cardBorder, width: cardBorderWidth),
              boxShadow: selected
                  ? [
                BoxShadow(
                  color: accent.withOpacity(0.18),
                  blurRadius: 16,
                  offset: const Offset(0, 8),
                )
              ]
                  : [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                )
              ],
            ),
            child: Column(
              children: [
                Stack(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: BoxDecoration(
                        color: accent.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(icon, color: accent, size: 30),
                    ),
                    if (selected)
                      Positioned(
                        right: 0,
                        top: 0,
                        child: Icon(Icons.check_circle, color: accent, size: 20),
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontWeight: FontWeight.w900, fontSize: 13, color: textColor),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/* ------------------ INFO NOTE ------------------ */

class _InfoNote extends StatelessWidget {
  final Color primary;
  final bool isDark;
  final String text;

  const _InfoNote({
    required this.primary,
    required this.isDark,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: primary.withOpacity(isDark ? 0.12 : 0.06),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: primary.withOpacity(0.12)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info_outline, color: primary),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: TextStyle(
                fontSize: 12,
                height: 1.35,
                color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------------ STATUS BOX ------------------ */

enum _StatusKind { success, error }

class _StatusBox extends StatelessWidget {
  final _StatusKind kind;
  final String title;
  final String subtitle;
  final bool isDark;

  const _StatusBox({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    final ok = kind == _StatusKind.success;

    final bg = ok ? const Color(0xFF22C55E).withOpacity(isDark ? 0.14 : 0.08) : const Color(0xFFEF4444).withOpacity(isDark ? 0.14 : 0.08);
    final border = ok ? const Color(0xFF22C55E).withOpacity(0.22) : const Color(0xFFEF4444).withOpacity(0.22);
    final dotBg = ok ? const Color(0xFF22C55E) : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(color: dotBg, shape: BoxShape.circle),
            child: Icon(ok ? Icons.check : Icons.error_outline, color: Colors.white),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: FontWeight.w900,
                    color: isDark ? Colors.white : const Color(0xFF111718),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.grey[400] : const Color(0xFF6B7280),
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/* ------------------ BOTTOM ACTION ------------------ */

class _BottomAction extends StatelessWidget {
  final Color primary;
  final bool isDark;
  final bool loading;
  final VoidCallback? onPressed;
  final String label;

  const _BottomAction({
    required this.primary,
    required this.isDark,
    required this.loading,
    required this.onPressed,
    required this.label,
  });

  @override
  Widget build(BuildContext context) {
    final bg = (isDark ? const Color(0xFF101F22) : Colors.white).withOpacity(0.90);
    final border = isDark ? const Color(0xFF213033) : const Color(0xFFEEF2F2);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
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
                elevation: 8,
              ),
              onPressed: onPressed,
              icon: loading
                  ? const SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
                  : const Icon(Icons.download),
              label: Text(loading ? 'Gerando...' : label),
            ),
          ),
        ),
      ),
    );
  }
}
