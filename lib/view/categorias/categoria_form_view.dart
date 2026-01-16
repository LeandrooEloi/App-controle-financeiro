import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/categoria.dart';
import '../../viewmodels/categoria_viewmodel.dart';

class CategoriaFormView extends StatefulWidget {
  final Categoria? categoriaEditar;
  const CategoriaFormView({super.key, this.categoriaEditar});

  @override
  State<CategoriaFormView> createState() => _CategoriaFormViewState();
}

class _CategoriaFormViewState extends State<CategoriaFormView> {
  final _formKey = GlobalKey<FormState>();
  final _nomeCtrl = TextEditingController();

  String _tipoPermitido = 'ambos';
  int _cor = 0xFF4CAF50; // verde padrão
  String _icone = 'category';

  bool _ehFixa = false; // NOVO

  @override
  void initState() {
    super.initState();
    final c = widget.categoriaEditar;
    if (c != null) {
      _nomeCtrl.text = c.nome;
      _tipoPermitido = c.tipoPermitido;
      _cor = c.cor;
      _icone = c.icone;
      _ehFixa = c.ehFixa;
    }
  }

  @override
  void dispose() {
    _nomeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.categoriaEditar != null;

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar categoria' : 'Nova categoria')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nomeCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
              ),
              const SizedBox(height: 12),

              DropdownButtonFormField<String>(
                value: _tipoPermitido,
                items: const [
                  DropdownMenuItem(value: 'ambos', child: Text('Ambos')),
                  DropdownMenuItem(value: 'receita', child: Text('Somente receita')),
                  DropdownMenuItem(value: 'despesa', child: Text('Somente despesa')),
                ],
                onChanged: (v) {
                  setState(() {
                    _tipoPermitido = v ?? 'ambos';
                    // Se for receita, "fixa" não faz sentido pra orçamento; força false.
                    if (_tipoPermitido == 'receita') _ehFixa = false;
                  });
                },
                decoration: const InputDecoration(labelText: 'Tipo permitido'),
              ),

              const SizedBox(height: 12),

              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Categoria fixa?'),
                subtitle: Text(
                  _tipoPermitido == 'receita'
                      ? 'Desativado para categorias de receita.'
                      : 'Marque para despesas fixas (aluguel, Netflix, academia).',
                ),
                value: _ehFixa,
                onChanged: _tipoPermitido == 'receita'
                    ? null
                    : (v) => setState(() => _ehFixa = v),
              ),

              const SizedBox(height: 12),

              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Cor (simples)'),
                subtitle: Text('0x${_cor.toRadixString(16)}'),
                trailing: CircleAvatar(backgroundColor: Color(_cor)),
                onTap: () async {
                  // seletor simples (ciclo). Depois você troca por um color picker.
                  const cores = [
                    0xFF4CAF50,
                    0xFF2196F3,
                    0xFFFFC107,
                    0xFFF44336,
                    0xFF9C27B0,
                  ];
                  final idx = cores.indexOf(_cor);
                  setState(() => _cor = cores[(idx + 1) % cores.length]);
                },
              ),

              const SizedBox(height: 12),

              TextFormField(
                initialValue: _icone,
                decoration: const InputDecoration(labelText: 'Ícone (string)'),
                onChanged: (v) =>
                _icone = v.trim().isEmpty ? 'category' : v.trim(),
              ),

              const SizedBox(height: 18),

              FilledButton(
                onPressed: () async {
                  if (!_formKey.currentState!.validate()) return;

                  final old = widget.categoriaEditar;
                  final categoria = Categoria(
                    id: old?.id,
                    nome: _nomeCtrl.text.trim(),
                    cor: _cor,
                    icone: _icone,
                    tipoPermitido: _tipoPermitido,
                    ehFixa: _ehFixa,
                    ativa: old?.ativa ?? true,
                    dataCriacao: old?.dataCriacao ?? DateTime.now(),
                  );

                  try {
                    await context.read<CategoriaViewModel>().salvar(categoria);
                    if (mounted) Navigator.pop(context);
                  } catch (e) {
                    if (!mounted) return;
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text(e.toString())),
                    );
                  }
                },
                child: const Text('Salvar'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
