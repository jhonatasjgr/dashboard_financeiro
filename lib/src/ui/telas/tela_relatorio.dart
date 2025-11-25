import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../blocos/bloco_transacao/bloco_transacao.dart';
import '../../blocos/bloco_transacao/bloco_transacao_state.dart';
import '../componentes/graficos/grafico_gastos_categoria.dart';

class TelaRelatorio extends StatelessWidget {
  const TelaRelatorio({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Relatórios Financeiros")),
      body: BlocBuilder<BlocoTransacao, TransacaoState>(
        builder: (context, state) {
          if (state is TransacaoCarregando) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TransacaoCarregadas) {
            if (state.transacoes.isEmpty) {
              return const Center(
                child: Text("Sem dados para gerar gráficos."),
              );
            }

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  const Text(
                    "Distribuição de Gastos",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 24),
                  // O componente de gráfico que criamos
                  GraficoGastosPorCategoria(transacoes: state.transacoes),

                  // depois criar g´raficos de balanço
                ],
              ),
            );
          } else if (state is TransacaoErro) {
            return Center(child: Text(state.mensagem));
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }
}
