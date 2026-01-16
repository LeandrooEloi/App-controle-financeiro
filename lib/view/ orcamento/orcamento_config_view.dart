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

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(
      text: widget.limiteAtual > 0
          ? widget.limiteAtual.toStringAsFixed(2).replaceAll('.', ',')
          : '',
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
      await context.read<OrcamentoViewModel>().removerLimite(
        categoriaId: widget.categoriaId,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<OrcamentoViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Configurar orçamento'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 110),
          children: [
            Text(
              widget.categoriaNome,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 6),
            Text(
              'Mês: ${vm.mes.toString().padLeft(2, '0')}/${vm.ano}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 20),

            TextFormField(
              controller: _ctrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(
                labelText: 'Limite (R\$)',
                hintText: 'Ex: 600,00',
                prefixIcon: Icon(Icons.payments_outlined),
              ),
              validator: (_) {
                final v = _parseValor();
                if (v == null || v <= 0) return 'Informe um limite válido (> 0).';
                return null;
              },
            ),

            const SizedBox(height: 12),

            if (widget.limiteAtual > 0)
              Text(
                'Limite atual: ${FormatacaoServico.moeda(widget.limiteAtual)}',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.all(16),
        child: Row(
          children: [
            if (widget.limiteAtual > 0)
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: _salvando ? null : _remover,
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Remover'),
                ),
              ),
            if (widget.limiteAtual > 0) const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: _salvando ? null : _salvar,
                icon: _salvando
                    ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Icon(Icons.check),
                label: Text(_salvando ? 'Salvando...' : 'Salvar'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
