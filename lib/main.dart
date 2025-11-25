import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import 'package:intl/date_symbol_data_local.dart';

import 'src/dados/repositorios/repositorio_transacao.dart';
import 'src/blocos/bloco_transacao/bloco_transacao.dart';
import 'src/blocos/bloco_transacao/bloco_transacao_event.dart';
import 'src/ui/telas/tela_inicial.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // configuração de Locale para o Brasil
  await initializeDateFormatting('pt_BR', null);
  Intl.defaultLocale = 'pt_BR';

  runApp(const MeuAppFinanceiro());
}

class MeuAppFinanceiro extends StatelessWidget {
  const MeuAppFinanceiro({super.key});

  @override
  Widget build(BuildContext context) {
    // instância única do repositório
    final repositorioTransacao = RepositorioTransacao();

    return MultiBlocProvider(
      providers: [
        // injetamos o BLoC e já carregamos os dados iniciais
        BlocProvider<BlocoTransacao>(
          create: (context) =>
              BlocoTransacao(repositorio: repositorioTransacao)
                ..add(CarregarTransacoes()),
        ),
      ],
      child: MaterialApp(
        title: 'Dashboard Financeiro',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF1ABC9C), // Cor primária (Verde)
            brightness: Brightness.light,
          ),
          scaffoldBackgroundColor: const Color(0xFFF5F7FA),
        ),
        home: const TelaInicial(),
      ),
    );
  }
}
