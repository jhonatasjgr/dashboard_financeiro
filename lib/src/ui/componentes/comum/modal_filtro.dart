import 'package:flutter/material.dart';
import '../../../modelos/filtro_relatorio.dart';

class ModalFiltro extends StatefulWidget {
  final FiltroRelatorio? filtroAtual;

  const ModalFiltro({super.key, this.filtroAtual});

  @override
  State<ModalFiltro> createState() => _ModalFiltroState();
}

class _ModalFiltroState extends State<ModalFiltro> {
  // controle de seleção
  String _periodoSelecionado = 'total'; // 'mes', 'semana', 'total'
  final List<int> _categoriasSelecionadas = [];

  // mock de categorias (O mesmo do formulário)
  final List<Map<String, dynamic>> _categoriasMock = [
    {'id': 1, 'nome': 'Salário', 'tipo': 'receita'},
    {'id': 2, 'nome': 'Alimentação', 'tipo': 'despesa'},
    {'id': 3, 'nome': 'Transporte', 'tipo': 'despesa'},
    {'id': 4, 'nome': 'Lazer', 'tipo': 'despesa'},
  ];

  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(24),
      // altura dinâmica baseada no conteúdo, para rolagem também
      height: 500,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.only(bottom: 24),
              decoration: BoxDecoration(
                color: Colors.grey.shade300,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const Text(
            "Filtrar Período",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _buildChipPeriodo('Este Mês', 'mes'),
              _buildChipPeriodo('Esta Semana', 'semana'),
              _buildChipPeriodo('Todo o Período', 'total'),
            ],
          ),

          const SizedBox(height: 24),

          const Text(
            "Filtrar por Tipo/Categoria",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: SingleChildScrollView(
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: _categoriasMock.map((cat) {
                  final isSelected = _categoriasSelecionadas.contains(
                    cat['id'],
                  );
                  return FilterChip(
                    label: Text(cat['nome']),
                    selected: isSelected,
                    onSelected: (bool selected) {
                      setState(() {
                        if (selected) {
                          _categoriasSelecionadas.add(cat['id']);
                        } else {
                          _categoriasSelecionadas.remove(cat['id']);
                        }
                      });
                    },
                    backgroundColor: Colors.grey.shade100,
                    selectedColor:
                        (cat['tipo'] == 'receita' ? Colors.green : Colors.red)
                            .withOpacity(0.2),
                    labelStyle: TextStyle(
                      color: isSelected
                          ? (cat['tipo'] == 'receita'
                                ? Colors.green
                                : Colors.red)
                          : Colors.black87,
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    checkmarkColor: (cat['tipo'] == 'receita'
                        ? Colors.green
                        : Colors.red),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(20),
                      side: BorderSide(
                        color: isSelected
                            ? (cat['tipo'] == 'receita'
                                  ? Colors.green
                                  : Colors.red)
                            : Colors.grey.shade300,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ),

          const SizedBox(height: 16),

          // botão de aplicar o filtro
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: _aplicarFiltro,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
              child: const Text("APLICAR FILTROS"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChipPeriodo(String label, String valor) {
    final isSelected = _periodoSelecionado == valor;
    return ChoiceChip(
      label: Text(label),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) setState(() => _periodoSelecionado = valor);
      },
      selectedColor: const Color(0xFF1ABC9C).withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? const Color(0xFF16A085) : Colors.black87,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
    );
  }

  void _aplicarFiltro() {
    DateTimeRange? range;
    final agora = DateTime.now();

    // lógica de datas
    if (_periodoSelecionado == 'mes') {
      // primeiro dia do mês atual
      final inicio = DateTime(agora.year, agora.month, 1);
      // último dia do mês atual
      final fim = DateTime(agora.year, agora.month + 1, 0, 23, 59, 59);
      range = DateTimeRange(start: inicio, end: fim);
    } else if (_periodoSelecionado == 'semana') {
      // calcula o inicio da semana (segunda-feira)
      // weekday: 1 = seg, 7 = dom
      final diasParaSubtrair = agora.weekday - 1;
      final inicio = DateTime(
        agora.year,
        agora.month,
        agora.day - diasParaSubtrair,
      );
      final fim = inicio.add(const Duration(days: 6, hours: 23, minutes: 59));
      range = DateTimeRange(start: inicio, end: fim);
    }

    // cria o objeto filtro
    final filtro = FiltroRelatorio(
      intervaloData: range,
      categoriasIds: _categoriasSelecionadas.isEmpty
          ? null
          : _categoriasSelecionadas,
    );

    // retorna para a tela anterior
    Navigator.pop(context, filtro);
  }
}
