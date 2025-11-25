import 'package:equatable/equatable.dart';
import '../../modelos/transacao.dart';
import '../../modelos/filtro_relatorio.dart';

// uma classe para cada vento/transação possível no bloco de transações
abstract class TransacaoEvent extends Equatable {
  @override
  List<Object?> get props => [];
}

class CarregarTransacoes extends TransacaoEvent {
  final FiltroRelatorio? filtro;
  CarregarTransacoes({this.filtro});
}

class AdicionarTransacao extends TransacaoEvent {
  final Transacao transacao;
  AdicionarTransacao(this.transacao);
}

class AtualizarTransacao extends TransacaoEvent {
  final Transacao transacao;
  AtualizarTransacao(this.transacao);
}

class RemoverTransacao extends TransacaoEvent {
  final int id;
  RemoverTransacao(this.id);
}
