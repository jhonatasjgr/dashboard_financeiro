import 'package:equatable/equatable.dart';
import '../../modelos/transacao.dart';

abstract class TransacaoState extends Equatable {
  @override
  List<Object?> get props => [];
}

class TransacaoInicial extends TransacaoState {}

class TransacaoCarregando extends TransacaoState {}

class TransacaoCarregadas extends TransacaoState {
  final List<Transacao> transacoes;
  final double saldoTotal;
  final double totalReceitas;
  final double totalDespesas;

  TransacaoCarregadas({
    required this.transacoes,
    required this.saldoTotal,
    required this.totalReceitas,
    required this.totalDespesas,
  });

  @override
  List<Object?> get props => [transacoes, saldoTotal];
}

class TransacaoErro extends TransacaoState {
  final String mensagem;
  TransacaoErro(this.mensagem);
}
