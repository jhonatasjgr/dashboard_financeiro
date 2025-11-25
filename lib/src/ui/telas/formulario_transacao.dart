import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';
import '../../blocos/bloco_transacao/bloco_transacao.dart';
import '../../blocos/bloco_transacao/bloco_transacao_event.dart';
import '../../modelos/transacao.dart';

class FormularioTransacao extends StatefulWidget {
  const FormularioTransacao({super.key});

  @override
  State<FormularioTransacao> createState() => _FormularioTransacaoState();
}

class _FormularioTransacaoState extends State<FormularioTransacao> {
  final _formKey = GlobalKey<FormState>();

  // Controladores
  final _tituloController = TextEditingController();
  final _valorController = TextEditingController();
  DateTime _dataSelecionada = DateTime.now();
  int? _categoriaId;

  // Mock temporário das categorias (igual ao Seed do banco)
  final List<Map<String, dynamic>> _categoriasMock = [
    {'id': 1, 'nome': 'Salário', 'tipo': 'receita'},
    {'id': 2, 'nome': 'Alimentação', 'tipo': 'despesa'},
    {'id': 3, 'nome': 'Transporte', 'tipo': 'despesa'},
    {'id': 4, 'nome': 'Lazer', 'tipo': 'despesa'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Nova Transação")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Título
              TextFormField(
                controller: _tituloController,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.description),
                ),
                validator: (v) =>
                    v == null || v.isEmpty ? 'Informe um título' : null,
              ),
              const SizedBox(height: 16),

              // Valor
              TextFormField(
                controller: _valorController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Valor (R\$)',
                  hintText: 'Ex: 50.00',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.attach_money),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) return 'Informe o valor';
                  if (double.tryParse(v.replaceAll(',', '.')) == null)
                    return 'Valor inválido';
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // Data
              InkWell(
                onTap: _escolherData,
                child: InputDecorator(
                  decoration: const InputDecoration(
                    labelText: 'Data',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.calendar_today),
                  ),
                  child: Text(
                    DateFormat('dd/MM/yyyy').format(_dataSelecionada),
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Categoria (Dropdown)
              DropdownButtonFormField<int>(
                value: _categoriaId,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                items: _categoriasMock.map((cat) {
                  return DropdownMenuItem<int>(
                    value: cat['id'] as int,
                    child: Row(
                      children: [
                        Icon(
                          cat['tipo'] == 'receita'
                              ? Icons.arrow_upward
                              : Icons.arrow_downward,
                          color: cat['tipo'] == 'receita'
                              ? Colors.green
                              : Colors.red,
                          size: 16,
                        ),
                        const SizedBox(width: 8),
                        Text(cat['nome']),
                      ],
                    ),
                  );
                }).toList(),
                onChanged: (v) => setState(() => _categoriaId = v),
                validator: (v) => v == null ? 'Selecione uma categoria' : null,
              ),

              const SizedBox(height: 32),

              // Botão Salvar
              FilledButton.icon(
                onPressed: _salvar,
                icon: const Icon(Icons.save),
                label: const Text(
                  "SALVAR TRANSAÇÃO",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _escolherData() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _dataSelecionada,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() => _dataSelecionada = picked);
    }
  }

  void _salvar() {
    if (_formKey.currentState!.validate()) {
      final valorBruto = double.parse(
        _valorController.text.replaceAll(',', '.'),
      );

      // Identifica se é despesa baseada na categoria selecionada (lógica simples por enquanto)
      final categoria = _categoriasMock.firstWhere(
        (c) => c['id'] == _categoriaId,
      );
      final multiplicador = categoria['tipo'] == 'despesa' ? -1 : 1;
      final valorFinal = valorBruto.abs() * multiplicador;

      final novaTransacao = Transacao.novo(
        titulo: _tituloController.text,
        valor: valorFinal,
        data: _dataSelecionada,
        categoriaId: _categoriaId,
      );

      // Dispara evento para o BLoC
      context.read<BlocoTransacao>().add(AdicionarTransacao(novaTransacao));

      Navigator.pop(context); // Fecha a tela

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Transação salva com sucesso!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }
}
