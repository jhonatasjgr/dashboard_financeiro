// modelo de transação financeira
class Transacao {
  final int? id;
  final String titulo;
  final double valor;
  final DateTime data;
  final int? categoriaId;
  final String? nota;
  final DateTime criadoEm;
  final DateTime atualizadoEm;

  Transacao({
    this.id,
    required this.titulo,
    required this.valor,
    required this.data,
    this.categoriaId,
    this.nota,
    required this.criadoEm,
    required this.atualizadoEm,
  });

  // construtor para criar uma nova transação (datas automáticas agora, se não passadas)
  factory Transacao.novo({
    required String titulo,
    required double valor,
    required DateTime data,
    int? categoriaId,
    String? nota,
  }) {
    final now = DateTime.now().toUtc();
    return Transacao(
      titulo: titulo,
      valor: valor,
      data: data,
      categoriaId: categoriaId,
      nota: nota,
      criadoEm: now,
      atualizadoEm: now,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'titulo': titulo,
      'valor': valor,
      // formato de data ISO 8601 em UTC (documentação sqflite recomenda UTC)
      'data': data.toUtc().toIso8601String(),
      'categoria_id': categoriaId,
      'nota': nota,
      'criado_em': criadoEm.toUtc().toIso8601String(),
      'atualizado_em': atualizadoEm.toUtc().toIso8601String(),
    };
  }

  // construtor para criar uma transação a partir de um mapa (ex: do banco de dados)
  factory Transacao.fromMap(Map<String, dynamic> map) {
    return Transacao(
      id: map['id'] as int?,
      titulo: map['titulo'] as String,
      valor: map['valor'] as double,
      data: DateTime.parse(
        map['data'] as String,
      ).toLocal(), // Converte para Local ao ler
      categoriaId: map['categoria_id'] as int?,
      nota: map['nota'] as String?,
      criadoEm: DateTime.parse(map['criado_em'] as String).toLocal(),
      atualizadoEm: DateTime.parse(map['atualizado_em'] as String).toLocal(),
    );
  }

  // método para criar uma cópia modificada da transação
  Transacao copyWith({
    int? id,
    String? titulo,
    double? valor,
    DateTime? data,
    int? categoriaId,
    String? nota,
    DateTime? criadoEm,
    DateTime? atualizadoEm,
  }) {
    return Transacao(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      valor: valor ?? this.valor,
      data: data ?? this.data,
      categoriaId: categoriaId ?? this.categoriaId,
      nota: nota ?? this.nota,
      criadoEm: criadoEm ?? this.criadoEm,
      atualizadoEm: atualizadoEm ?? this.atualizadoEm,
    );
  }
}
