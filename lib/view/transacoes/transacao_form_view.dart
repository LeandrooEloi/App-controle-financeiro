import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/utils/formatacao_servico.dart';
import '../../models/transacao.dart';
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
  final _formKey = GlobalKey<FormState>();

  late String _tipo; // 'receita' | 'despesa'
  late DateTime _data;

  final _valorCtrl = TextEditingController();
  final _descCtrl = TextEditingController();
  final _formaCtrl = TextEditingController();

  int? _categoriaId;

  bool _isLoadingCategorias = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();

    final t = widget.transacaoEditar;

    _tipo = t?.tipo ?? 'despesa';
    _data = t?.data ?? DateTime.now();
    _valorCtrl.text = t?.valor.toStringAsFixed(2) ?? '';
    _descCtrl.text = t?.descricao ?? '';
    _formaCtrl.text = t?.formaPagamento ?? '';
    _categoriaId = t?.categoriaId;

    Future.microtask(() => _carregarCategorias(autoselecionarSeUnica: _categoriaId == null));
  }

  @override
  void dispose() {
    _valorCtrl.dispose();
    _descCtrl.dispose();
    _formaCtrl.dispose();
    super.dispose();
  }

  Future<void> _carregarCategorias({required bool autoselecionarSeUnica}) async {
    setState(() => _isLoadingCategorias = true);

    try {
      await context.read<CategoriaViewModel>().carregar(tipoFiltro: _tipo);

      if (!mounted) return;

      final cats = context.read<CategoriaViewModel>().categorias;

      if (autoselecionarSeUnica && cats.length == 1) {
        setState(() => _categoriaId = cats.first.id);
      } else {
        setState(() {});
      }
    } catch (_) {
      // CategoriaViewModel já guarda erro/estado; aqui só garante que UI não trava.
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
      lastDate: DateTime.now().add(const Duration(days: 1)),
    );
    if (picked != null) setState(() => _data = picked);
  }

  Future<void> _irCriarCategoria() async {
    // Abre form de categoria e ao voltar recarrega a lista filtrada pelo tipo.
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CategoriaFormView(),
      ),
    );
    if (!mounted) return;
    await _carregarCategorias(autoselecionarSeUnica: true);
  }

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
      observacoes: tOld?.observacoes,
      dataCriacao: tOld?.dataCriacao ?? DateTime.now(),
    );

    setState(() => _isSaving = true);

    try {
      await context.read<TransacaoViewModel>().salvar(transacao);
      if (mounted) Navigator.pop(context);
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

    final semCategorias = !_isLoadingCategorias && cats.isEmpty;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEdit ? 'Editar transação' : 'Nova transação'),
        actions: [
          IconButton(
            tooltip: 'Recarregar categorias',
            onPressed: () => _carregarCategorias(autoselecionarSeUnica: false),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              DropdownButtonFormField<String>(
                value: _tipo,
                items: const [
                  DropdownMenuItem(value: 'receita', child: Text('Receita')),
                  DropdownMenuItem(value: 'despesa', child: Text('Despesa')),
                ],
                onChanged: (v) async {
                  if (v == null) return;
                  setState(() {
                    _tipo = v;
                    _categoriaId = null;
                  });
                  await _carregarCategorias(autoselecionarSeUnica: true);
                },
                decoration: const InputDecoration(labelText: 'Tipo'),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _valorCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Valor'),
                validator: (v) {
                  final valor = _parseValor(v ?? '');
                  if (valor == null || valor <= 0) return 'Informe um valor > 0';
                  return null;
                },
              ),
              const SizedBox(height: 12),

              if (_isLoadingCategorias)
                const Padding(
                  padding: EdgeInsets.only(bottom: 12),
                  child: LinearProgressIndicator(),
                ),

              DropdownButtonFormField<int>(
                value: _categoriaId,
                items: cats
                    .where((c) => c.id != null)
                    .map((c) => DropdownMenuItem(value: c.id, child: Text(c.nome)))
                    .toList(),
                onChanged: semCategorias ? null : (v) => setState(() => _categoriaId = v),
                decoration: const InputDecoration(labelText: 'Categoria'),
                validator: (v) {
                  if (semCategorias) return 'Crie uma categoria para este tipo antes.';
                  if (v == null) return 'Selecione uma categoria';
                  return null;
                },
              ),

              if (semCategorias) ...[
                const SizedBox(height: 10),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text('Nenhuma categoria disponível para: $_tipo.'),
                        const SizedBox(height: 8),
                        FilledButton.tonalIcon(
                          onPressed: _irCriarCategoria,
                          icon: const Icon(Icons.add),
                          label: const Text('Criar categoria'),
                        ),
                      ],
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data'),
                subtitle: Text(FormatacaoServico.dataCurta(_data)),
                trailing: const Icon(Icons.date_range),
                onTap: _selecionarData,
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição'),
              ),
              const SizedBox(height: 12),

              TextFormField(
                controller: _formaCtrl,
                decoration: const InputDecoration(labelText: 'Forma de pagamento'),
              ),
              const SizedBox(height: 18),

              FilledButton(
                onPressed: (_isSaving || semCategorias) ? null : _salvar,
                child: _isSaving
                    ? const SizedBox(
                  height: 18,
                  width: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
                    : const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
