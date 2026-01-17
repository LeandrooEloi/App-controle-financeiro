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

  String tipo = 'economia';
  DateTime dataAlvo = DateTime(DateTime.now().year, 12, 31);
  bool ativa = true;

  bool get isEdit => widget.metaEditar != null;

  @override
  void initState() {
    super.initState();
    final m = widget.metaEditar;
    if (m != null) {
      nomeCtrl.text = m.nome;
      descCtrl.text = m.descricao ?? '';
      alvoCtrl.text = m.valorAlvo.toStringAsFixed(2);
      atualCtrl.text = m.valorAtual.toStringAsFixed(2);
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

  @override
  Widget build(BuildContext context) {
    final vm = context.read<MetaViewModel>();

    return Scaffold(
      appBar: AppBar(title: Text(isEdit ? 'Editar meta' : 'Nova meta')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: nomeCtrl,
                decoration: const InputDecoration(labelText: 'Nome'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Informe um nome' : null,
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição (opcional)'),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: tipo,
                decoration: const InputDecoration(labelText: 'Tipo'),
                items: const [
                  DropdownMenuItem(value: 'economia', child: Text('Economia')),
                  DropdownMenuItem(value: 'reducao_gastos', child: Text('Redução de gastos')),
                ],
                onChanged: (v) => setState(() => tipo = v ?? 'economia'),
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: alvoCtrl,
                decoration: const InputDecoration(labelText: 'Valor-alvo'),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final n = double.tryParse((v ?? '').replaceAll(',', '.'));
                  if (n == null || n <= 0) return 'Valor-alvo inválido';
                  return null;
                },
              ),
              const SizedBox(height: 12),
              TextFormField(
                controller: atualCtrl,
                decoration: const InputDecoration(labelText: 'Valor atual'),
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 12),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Data-alvo'),
                subtitle: Text('${dataAlvo.day}/${dataAlvo.month}/${dataAlvo.year}'),
                trailing: const Icon(Icons.calendar_month),
                onTap: () async {
                  final now = DateTime.now();
                  final picked = await showDatePicker(
                    context: context,
                    firstDate: DateTime(now.year - 1),
                    lastDate: DateTime(now.year + 10),
                    initialDate: dataAlvo,
                  );
                  if (picked != null) setState(() => dataAlvo = picked);
                },
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                value: ativa,
                title: const Text('Ativa'),
                onChanged: (v) => setState(() => ativa = v),
              ),
              const SizedBox(height: 18),
              FilledButton(
                onPressed: () async {
                  if (!formKey.currentState!.validate()) return;

                  final alvo = double.parse(alvoCtrl.text.replaceAll(',', '.'));
                  final atual = double.tryParse(atualCtrl.text.replaceAll(',', '.')) ?? 0.0;

                  final old = widget.metaEditar;
                  final meta = Meta(
                    id: old?.id,
                    nome: nomeCtrl.text.trim(),
                    descricao: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
                    valorAlvo: alvo,
                    valorAtual: atual,
                    dataAlvo: dataAlvo,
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
