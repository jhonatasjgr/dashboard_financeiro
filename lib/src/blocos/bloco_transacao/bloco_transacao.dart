import 'package:flutter_bloc/flutter_bloc.dart';
import 'bloco_transacao_event.dart';
import 'bloco_transacao_state.dart';
import '../../dados/repositorios/repositorio_transacao.dart';

class BlocoTransacao extends Bloc<TransacaoEvent, TransacaoState> {
  final RepositorioTransacao _repositorio;

  BlocoTransacao({required RepositorioTransacao repositorio})
    : _repositorio = repositorio,
      super(TransacaoInicial()) {
    on<CarregarTransacoes>(_onCarregarTransacoes);
    on<AdicionarTransacao>(_onAdicionarTransacao);
    on<AtualizarTransacao>(_onAtualizarTransacao);
    on<RemoverTransacao>(_onRemoverTransacao);
  }

  Future<void> _onCarregarTransacoes(
    CarregarTransacoes event,
    Emitter<TransacaoState> emit,
  ) async {
    emit(TransacaoCarregando());
    try {
      final transacoes = await _repositorio.buscarTransacoes(
        filtro: event.filtro,
      );
      final totais = await _repositorio.obterTotais(filtro: event.filtro);

      emit(
        TransacaoCarregadas(
          transacoes: transacoes,
          saldoTotal: totais['saldo'] ?? 0,
          totalReceitas: totais['receitas'] ?? 0,
          totalDespesas: totais['despesas'] ?? 0,
        ),
      );
    } catch (e) {
      emit(TransacaoErro("Erro ao carregar dados: $e"));
    }
  }

  Future<void> _onAdicionarTransacao(
    AdicionarTransacao event,
    Emitter<TransacaoState> emit,
  ) async {
    try {
      await _repositorio.inserir(event.transacao);
      add(CarregarTransacoes());
    } catch (e) {
      emit(TransacaoErro("Erro ao adicionar: $e"));
    }
  }

  Future<void> _onRemoverTransacao(
    RemoverTransacao event,
    Emitter<TransacaoState> emit,
  ) async {
    try {
      await _repositorio.remover(event.id);
      add(CarregarTransacoes());
    } catch (e) {
      emit(TransacaoErro("Erro ao remover: $e"));
    }
  }

  Future<void> _onAtualizarTransacao(
    AtualizarTransacao event,
    Emitter<TransacaoState> emit,
  ) async {
    try {
      await _repositorio.atualizar(event.transacao);
      add(CarregarTransacoes());
    } catch (e) {
      emit(TransacaoErro("Erro ao atualizar: $e"));
    }
  }
}
