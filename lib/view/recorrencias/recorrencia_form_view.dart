import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/categoria.dart';
import '../../models/recorrencia.dart';
import '../../viewmodels/categoria_viewmodel.dart';
import '../../viewmodels/estado_ui.dart';
import '../../viewmodels/recorrencia_viewmodel.dart';

class RecorrenciaFormView extends StatefulWidget {
  final Recorrencia? edicao;
  const RecorrenciaFormView({super.key, this.edicao});

  @override
  State<RecorrenciaFormView> createState() => _RecorrenciaFormViewState();
}

class _RecorrenciaFormViewState extends State<RecorrenciaFormView> {
  final _formKey = GlobalKey<FormState>();

  String _tipo = 'despesa';
  String _regra = 'mensal';
  int? _diasIntervalo;

  int? _categoriaId;
  double _valor = 0;
  String? _descricao;

  DateTime _dataInicio = DateTime.now();
  DateTime? _dataFim;

  bool _carregandoCategorias = true;
  List<Categoria> _categoriasFiltradas = [];

  @override
  void initState() {
    super.initState();

    final r = widget.edicao;
    if (r != null) {
      _tipo = r.tipo;
      _regra = r.regra;
      _diasIntervalo = r.diasIntervalo;
      _categoriaId = r.categoriaId;
      _valor = r.valor;
      _descricao = r.descricao;
      _dataInicio = r.dataInicio;
      _dataFim = r.dataFim;
    }

    Future.microtask(_carregarCategorias);
  }

  Future<void> _carregarCategorias() async {
    if (mounted) setState(() => _carregandoCategorias = true);

    try {
      // Carrega todas (sem filtro no banco) e filtra aqui incluindo "ambos".
      await context.read<CategoriaViewModel>().carregar(tipoFiltro: null);

      if (!mounted) return;
      _aplicarFiltroCategorias();
    } finally {
      if (mounted) setState(() => _carregandoCategorias = false);
    }
  }

  void _aplicarFiltroCategorias() {
    final catVm = context.read<CategoriaViewModel>();

    final tipo = _tipo; // 'despesa' ou 'receita'
    final lista = catVm.categorias.where((c) {
      final tp = c.tipoPermitido.trim().toLowerCase();
      return tp == 'ambos' || tp == tipo;
    }).toList();

    setState(() {
      _categoriasFiltradas = lista;

      // Ajusta categoria selecionada
      if (_categoriaId == null && _categoriasFiltradas.isNotEmpty) {
        _categoriaId = _categoriasFiltradas.first.id;
      }
      final existe = _categoriasFiltradas.any((c) => c.id == _categoriaId);
      if (!existe) {
        _categoriaId =
        _categoriasFiltradas.isNotEmpty ? _categoriasFiltradas.first.id : null;
      }
    });
  }

  DateTime _calcPrimeiraProximaExecucao() {
    return DateTime(_dataInicio.year, _dataInicio.month, _dataInicio.day);
  }

  bool get _podeSalvar => _categoriasFiltradas.isNotEmpty && _categoriaId != null;

  @override
  Widget build(BuildContext context) {
    final vm = context.read<RecorrenciaViewModel>();
    final catVm = context.watch<CategoriaViewModel>();

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.edicao == null ? 'Nova recorrência' : 'Editar recorrência'),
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
                  DropdownMenuItem(value: 'despesa', child: Text('Despesa')),
                  DropdownMenuItem(value: 'receita', child: Text('Receita')),
                ],
                onChanged: (v) async {
                  final novo = v ?? 'despesa';
                  setState(() => _tipo = novo);

                  // Se já tem categorias carregadas, só reaplica filtro.
                  if (catVm.estado == EstadoUi.conteudo || catVm.estado == EstadoUi.vazio) {
                    _aplicarFiltroCategorias();
                  } else {
                    await _carregarCategorias();
                  }
                },
                decoration: const InputDecoration(labelText: 'Tipo'),
              ),

              const SizedBox(height: 12),

              if (_carregandoCategorias || catVm.estado == EstadoUi.carregando) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ] else if (catVm.estado == EstadoUi.erro) ...[
                Text(catVm.erro ?? 'Erro ao carregar categorias.'),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _carregarCategorias,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Recarregar categorias'),
                ),
              ] else if (_categoriasFiltradas.isEmpty) ...[
                Text(
                  'Nenhuma categoria disponível para "$_tipo".\n'
                      'Crie uma categoria de $_tipo (ou "ambos") e volte aqui.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: _carregarCategorias,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Recarregar categorias'),
                ),
              ] else ...[
                DropdownButtonFormField<int>(
                  value: _categoriaId,
                  items: _categoriasFiltradas.map((c) {
                    final cor = Color(c.cor);
                    return DropdownMenuItem<int>(
                      value: c.id,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircleAvatar(radius: 10, backgroundColor: cor),
                          const SizedBox(width: 10),
                          Flexible(
                            fit: FlexFit.loose,
                            child: Text(
                              c.nome,
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          ),
                        ],
                      ),
                    );
                  }).toList(),
                  onChanged: (id) => setState(() => _categoriaId = id),
                  validator: (_) =>
                  _categoriaId == null ? 'Selecione uma categoria' : null,
                  decoration: const InputDecoration(labelText: 'Categoria'),
                ),
              ],

              const SizedBox(height: 12),

              TextFormField(
                initialValue: _valor == 0 ? '' : _valor.toString(),
                decoration: const InputDecoration(labelText: 'Valor'),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (v) {
                  final parsed = double.tryParse((v ?? '').replaceAll(',', '.'));
                  if (parsed == null) return 'Valor inválido';
                  if (parsed <= 0) return 'Informe um valor > 0';
                  return null;
                },
                onSaved: (v) => _valor = double.parse(v!.replaceAll(',', '.')),
              ),

              const SizedBox(height: 12),

              TextFormField(
                initialValue: _descricao ?? '',
                decoration: const InputDecoration(labelText: 'Descrição'),
                onSaved: (v) =>
                _descricao = (v?.trim().isEmpty ?? true) ? null : v!.trim(),
              ),

              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _regra,
                items: const [
                  DropdownMenuItem(value: 'mensal', child: Text('Mensal')),
                  DropdownMenuItem(value: 'semanal', child: Text('Semanal')),
                  DropdownMenuItem(value: 'quinzenal', child: Text('Quinzenal')),
                  DropdownMenuItem(value: 'personalizado', child: Text('A cada X dias')),
                ],
                onChanged: (v) => setState(() => _regra = v ?? 'mensal'),
                decoration: const InputDecoration(labelText: 'Regra'),
              ),

              if (_regra == 'personalizado') ...[
                const SizedBox(height: 12),
                TextFormField(
                  initialValue: _diasIntervalo?.toString() ?? '',
                  decoration: const InputDecoration(labelText: 'Intervalo (dias)'),
                  keyboardType: TextInputType.number,
                  validator: (v) {
                    if (_regra != 'personalizado') return null;
                    final n = int.tryParse(v ?? '');
                    if (n == null || n <= 0) return 'Informe um número > 0';
                    return null;
                  },
                  onSaved: (v) => _diasIntervalo = int.parse(v!),
                ),
              ],

              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Início: ${_dataInicio.toString().split(' ').first}'),
                trailing: const Icon(Icons.date_range),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDate: _dataInicio,
                  );
                  if (picked != null) setState(() => _dataInicio = picked);
                },
              ),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text(
                  'Fim: ${_dataFim == null ? "Sem fim" : _dataFim.toString().split(" ").first}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Limpar',
                      onPressed: () => setState(() => _dataFim = null),
                      icon: const Icon(Icons.clear),
                    ),
                    const Icon(Icons.date_range),
                  ],
                ),
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(2000),
                    lastDate: DateTime(2100),
                    initialDate: _dataFim ?? _dataInicio,
                  );
                  if (picked != null) setState(() => _dataFim = picked);
                },
              ),

              const SizedBox(height: 16),

              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: !_podeSalvar
                      ? null
                      : () async {
                    if (!_formKey.currentState!.validate()) return;
                    _formKey.currentState!.save();

                    final now = DateTime.now();

                    final recorrencia = Recorrencia(
                      id: widget.edicao?.id,
                      categoriaId: _categoriaId!,
                      tipo: _tipo,
                      valor: _valor,
                      descricao: _descricao,
                      regra: _regra,
                      diasIntervalo: _regra == 'personalizado'
                          ? _diasIntervalo
                          : null,
                      proximaExecucao: _calcPrimeiraProximaExecucao(),
                      ativa: widget.edicao?.ativa ?? true,
                      dataInicio: _dataInicio,
                      dataFim: _dataFim,
                      dataCriacao: widget.edicao?.dataCriacao ?? now,
                    );

                    await vm.salvar(recorrencia);

                    if (!mounted) return;
                    Navigator.pop(context, true);
                  },
                  child: const Text('Salvar'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
