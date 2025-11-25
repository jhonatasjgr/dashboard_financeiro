import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class BancoDadosHelper {
  static final BancoDadosHelper instance = BancoDadosHelper._init();
  static Database? _database;

  // Construtor privado
  BancoDadosHelper._init();

  // getter para o banco de dados (singleton) única instância
  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('financas.db');
    return _database!;
  }

  // inicializa o banco de dados
  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  // cria as tabelas do banco de dados
  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const intNullable = 'INTEGER';

    // Tabela Categorias, cor é armazenada como string hexadecimal para pintar na UI
    await db.execute('''
      CREATE TABLE categorias (
        id $idType,
        nome $textType,
        cor $textType, 
        tipo $textType,
        criado_em $textType,
        atualizado_em $textType
      )
    ''');

    // Tabela Transações
    await db.execute('''
      CREATE TABLE transacoes (
        id $idType,
        titulo $textType,
        valor $realType,
        data $textType,
        categoria_id $intNullable,
        nota TEXT,
        criado_em $textType,
        atualizado_em $textType,
        FOREIGN KEY (categoria_id) REFERENCES categorias(id) ON DELETE SET NULL
      )
    ''');

    // insere dados iniciais nas tabelas
    await _seedCategorias(db);
  }

  // insere categorias iniciais
  Future<void> _seedCategorias(Database db) async {
    final now = DateTime.now().toUtc().toIso8601String();

    final categorias = [
      {'id': 1, 'nome': 'Salário', 'cor': '#1ABC9C', 'tipo': 'receita'},
      {'id': 2, 'nome': 'Alimentação', 'cor': '#E74C3C', 'tipo': 'despesa'},
      {'id': 3, 'nome': 'Transporte', 'cor': '#3498DB', 'tipo': 'despesa'},
      {'id': 4, 'nome': 'Lazer', 'cor': '#9B59B6', 'tipo': 'despesa'},
    ];

    for (var cat in categorias) {
      await db.insert('categorias', {
        ...cat,
        'criado_em': now,
        'atualizado_em': now,
      });
    }
  }

  // fecha o banco de dados
  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}
