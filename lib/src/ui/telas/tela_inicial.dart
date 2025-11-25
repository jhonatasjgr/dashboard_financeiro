import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../blocos/bloco_transacao/bloco_transacao_event.dart';
import '../../blocos/bloco_transacao/bloco_transacao.dart';
import '../../blocos/bloco_transacao/bloco_transacao_state.dart';
import '../../modelos/transacao.dart';
import '../componentes/comum/modal_filtro.dart';
import '../../modelos/filtro_relatorio.dart';
// import '../componentes/graficos/grafico_gastos_categoria.dart';
import 'formulario_transacao.dart';
import 'tela_relatorio.dart';

class TelaInicial extends StatelessWidget {
  const TelaInicial({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Minhas Finanças',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () async {
              // abre o Modal e espera o usuário clicar em "Aplicar"
              final FiltroRelatorio? filtroResultado =
                  await showModalBottomSheet<FiltroRelatorio>(
                    context: context,
                    isScrollControlled: true, // permite que o modal cresça
                    shape: const RoundedRectangleBorder(
                      borderRadius: BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                    ),
                    builder: (context) => const ModalFiltro(),
                  );

              // se retornou um filtro (não fechou clicando fora)
              if (filtroResultado != null && context.mounted) {
                // dispara o evento pro BLoC recarregar tudo com as novas regras
                context.read<BlocoTransacao>().add(
                  CarregarTransacoes(filtro: filtroResultado),
                );

                // Feedback visual simples
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Filtro aplicado!")),
                );
              }
            },
          ),
          IconButton(
            icon: const Icon(Icons.pie_chart),
            onPressed: () {
              // redireciona para a tela de gráfico pizza
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const TelaRelatorio()),
              );
            },
          ),
        ],
      ),
      body: BlocBuilder<BlocoTransacao, TransacaoState>(
        builder: (context, state) {
          if (state is TransacaoCarregando || state is TransacaoInicial) {
            return const Center(child: CircularProgressIndicator());
          } else if (state is TransacaoErro) {
            return Center(child: Text("Erro: ${state.mensagem}"));
          } else if (state is TransacaoCarregadas) {
            return _buildDashboard(context, state);
          }
          return const SizedBox.shrink();
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const FormularioTransacao()),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildDashboard(BuildContext context, TransacaoCarregadas state) {
    return RefreshIndicator(
      onRefresh: () async {
        context.read<BlocoTransacao>().add(CarregarTransacoes());
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _buildCardSaldo(state.saldoTotal),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _buildCardResumo(
                  "Receitas",
                  state.totalReceitas,
                  Colors.green,
                  Icons.arrow_upward,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _buildCardResumo(
                  "Despesas",
                  state.totalDespesas,
                  Colors.red,
                  Icons.arrow_downward,
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // // seção do gráfico de gastos por categoria
          // if (state.transacoes.isNotEmpty) ...[
          //   const Text(
          //     "Gastos por Categoria",
          //     style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          //   ),
          //   const SizedBox(height: 16),
          //   // aqui o componente do gráfico
          //   GraficoGastosPorCategoria(transacoes: state.transacoes),
          //   const SizedBox(height: 24),
          // ],
          const Text(
            "Recentes",
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),

          if (state.transacoes.isEmpty)
            _buildEmptyState()
          else
            ...state.transacoes.map((t) => _buildItemTransacao(t)),

          const SizedBox(height: 80),
        ],
      ),
    );
  }

  Widget _buildCardSaldo(double valor) {
    final formatador = NumberFormat.simpleCurrency(locale: 'pt_BR');
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF1ABC9C), Color(0xFF16A085)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            "Saldo Atual",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            formatador.format(valor),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 32,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardResumo(
    String titulo,
    double valor,
    Color cor,
    IconData icone,
  ) {
    final formatador = NumberFormat.simpleCurrency(locale: 'pt_BR');
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.grey.shade200, blurRadius: 6)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icone, color: cor, size: 20),
              const SizedBox(width: 4),
              Text(
                titulo,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            formatador.format(valor.abs()),
            style: TextStyle(
              color: cor,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildItemTransacao(Transacao transacao) {
    final currency = NumberFormat.simpleCurrency(locale: 'pt_BR');
    final dateFmt = DateFormat('dd/MM/yyyy');
    final isReceita = transacao.valor >= 0;

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: isReceita
              ? Colors.green.withOpacity(0.1)
              : Colors.red.withOpacity(0.1),
          child: Icon(
            isReceita ? Icons.attach_money : Icons.money_off,
            color: isReceita ? Colors.green : Colors.red,
          ),
        ),
        title: Text(
          transacao.titulo,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        subtitle: Text(dateFmt.format(transacao.data)),
        trailing: Text(
          currency.format(transacao.valor),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isReceita ? Colors.green : Colors.red,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          children: const [
            Icon(
              Icons.account_balance_wallet_outlined,
              size: 64,
              color: Colors.grey,
            ),
            SizedBox(height: 16),
            Text(
              "Nenhuma transação encontrada.",
              style: TextStyle(color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
