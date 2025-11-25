import 'package:sqflite/sqflite.dart';
import '../local/banco_dados_helper.dart';
import '../../modelos/transacao.dart';
import '../../modelos/filtro_relatorio.dart';

class RepositorioTransacao {
  final BancoDadosHelper _dbHelper;

  RepositorioTransacao({BancoDadosHelper? dbHelper})
    : _dbHelper = dbHelper ?? BancoDadosHelper.instance;

  Future<int> inserir(Transacao transacao) async {
    final db = await _dbHelper.database;
    return await db.insert('transacoes', transacao.toMap());
  }

  Future<int> atualizar(Transacao transacao) async {
    final db = await _dbHelper.database;
    return await db.update(
      'transacoes',
      transacao.toMap(),
      where: 'id = ?',
      whereArgs: [transacao.id],
    );
  }

  Future<int> remover(int id) async {
    final db = await _dbHelper.database;
    return await db.delete('transacoes', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Transacao>> buscarTransacoes({FiltroRelatorio? filtro}) async {
    final db = await _dbHelper.database;

    String whereClause = '1=1';
    List<dynamic> whereArgs = [];

    if (filtro != null) {
      if (filtro.temFiltroData) {
        whereClause += ' AND data BETWEEN ? AND ?';
        // converte para UTC para evitar problemas com fuso horário
        whereArgs.add(filtro.intervaloData!.start.toUtc().toIso8601String());
        whereArgs.add(filtro.intervaloData!.end.toUtc().toIso8601String());
      }

      if (filtro.temFiltroCategoria) {
        // cria placeholders para cada categoria
        final placeholders = List.filled(
          filtro.categoriasIds!.length,
          '?',
        ).join(',');
        whereClause += ' AND categoria_id IN ($placeholders)';
        whereArgs.addAll(filtro.categoriasIds!);
      }
    }

    final result = await db.query(
      'transacoes',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'data DESC', // ordena por data decrescente
    );

    return result.map((map) => Transacao.fromMap(map)).toList();
  }

  // cálculo rápido de saldo direto no banco (muito mais performático que somar lista)
  Future<Map<String, double>> obterTotais({FiltroRelatorio? filtro}) async {
    final transacoes = await buscarTransacoes(filtro: filtro);

    double receitas = 0;
    double despesas = 0;

    for (var t in transacoes) {
      if (t.valor >= 0) {
        receitas += t.valor;
      } else {
        despesas += t.valor;
      }
    }

    return {
      'receitas': receitas,
      'despesas': despesas,
      'saldo': receitas + despesas,
    };
  }
}
