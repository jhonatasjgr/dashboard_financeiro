import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../modelos/transacao.dart';
import '../../../util/hex_color.dart';

class GraficoGastosPorCategoria extends StatefulWidget {
  final List<Transacao> transacoes;

  const GraficoGastosPorCategoria({super.key, required this.transacoes});

  @override
  State<GraficoGastosPorCategoria> createState() =>
      _GraficoGastosPorCategoriaState();
}

class _GraficoGastosPorCategoriaState extends State<GraficoGastosPorCategoria> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    // filtra apenas as despesas (valores negativos)
    final despesas = widget.transacoes.where((t) => t.valor < 0).toList();

    if (despesas.isEmpty) {
      return const SizedBox(
        height: 200,
        child: Center(child: Text("Sem despesas para exibir.")),
      );
    }

    // agrupa valor total por ID de Categoria para o gráfico
    final mapAgrupado = <int, double>{};
    final mapInfoCategoria = <int, Map<String, String>>{};

    for (var t in despesas) {
      final catId = t.categoriaId ?? 0;
      mapAgrupado[catId] = (mapAgrupado[catId] ?? 0) + t.valor.abs();
      mapInfoCategoria[catId] = _obterInfoMock(catId);
    }

    final valorTotalDespesas = mapAgrupado.values.fold(
      0.0,
      (sum, val) => sum + val,
    );

    // converte o Map para uma Lista ordenada para facilitar a exibição na legenda
    final listaDados = mapAgrupado.entries.map((entry) {
      final info = mapInfoCategoria[entry.key]!;
      final porcentagem = (entry.value / valorTotalDespesas) * 100;

      return _DadoCategoria(
        nome: info['nome']!,
        cor: HexColor.fromHex(info['cor']!),
        valor: entry.value,
        porcentagem: porcentagem,
      );
    }).toList();

    // ordena do maior gasto para o menor para melhor visualização
    listaDados.sort((a, b) => b.valor.compareTo(a.valor));

    return Column(
      children: [
        // gráfico de pizza
        AspectRatio(
          aspectRatio: 1.3,
          child: PieChart(
            PieChartData(
              sections: listaDados.asMap().entries.map((entry) {
                final index = entry.key;
                final data = entry.value;
                final isTouched = index == touchedIndex;
                final radius = isTouched ? 60.0 : 50.0;
                final fontSize = isTouched ? 18.0 : 14.0;

                return PieChartSectionData(
                  color: data.cor,
                  value: data.valor,
                  title: '${data.porcentagem.toStringAsFixed(0)}%',
                  radius: radius,
                  titleStyle: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                );
              }).toList(),
              centerSpaceRadius: 40,
              sectionsSpace: 2,
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
            ),
          ),
        ),

        const SizedBox(height: 24),

        // legenda em baixo do gráfico
        ...listaDados.map((data) => _buildLegendaItem(data)),
      ],
    );
  }

  Widget _buildLegendaItem(_DadoCategoria data) {
    final formatador = NumberFormat.simpleCurrency(locale: 'pt_BR');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          // bolinha de legenda
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(shape: BoxShape.circle, color: data.cor),
          ),
          const SizedBox(width: 12),

          // nome da categoria
          Expanded(
            child: Text(
              data.nome,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
            ),
          ),

          // valores
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                formatador.format(data.valor),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 15,
                ),
              ),
              Text(
                "${data.porcentagem.toStringAsFixed(1)}%",
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Map<String, String> _obterInfoMock(int id) {
    switch (id) {
      case 1:
        return {'nome': 'Salário', 'cor': '#1ABC9C'};
      case 2:
        return {'nome': 'Alimentação', 'cor': '#E74C3C'};
      case 3:
        return {'nome': 'Transporte', 'cor': '#3498DB'};
      case 4:
        return {'nome': 'Lazer', 'cor': '#9B59B6'};
      default:
        return {'nome': 'Outros', 'cor': '#95A5A6'};
    }
  }
}

// classe auxiliar privada e interna para organizar os dados
class _DadoCategoria {
  final String nome;
  final Color cor;
  final double valor;
  final double porcentagem;

  _DadoCategoria({
    required this.nome,
    required this.cor,
    required this.valor,
    required this.porcentagem,
  });
}
