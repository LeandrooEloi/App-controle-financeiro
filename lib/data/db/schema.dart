class Schema {
  static const dbName = 'financeiro.db';

  /// MVP1 = v1 (categorias/transacoes)
  /// MVP3 = v2 (recorrencias)
  /// MVP4 = v3 (orcamentos)
  /// MVP4.1 = v4 (categorias.ehFixa)
  static const dbVersion = 4;

  static const tabelaCategorias = 'categorias';
  static const tabelaTransacoes = 'transacoes';
  static const tabelaRecorrencias = 'recorrencias';

  // MVP4
  static const tabelaOrcamentos = 'orcamentos';

  // MVP4.1
  static const colCategoriaEhFixa = 'ehFixa';

  static const createCategorias = '''
CREATE TABLE $tabelaCategorias (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT NOT NULL UNIQUE,
  cor TEXT NOT NULL,
  icone TEXT NOT NULL,
  tipoPermitido TEXT NOT NULL,
  $colCategoriaEhFixa INTEGER NOT NULL DEFAULT 0,
  ativa INTEGER NOT NULL DEFAULT 1,
  dataCriacao TEXT NOT NULL
);
''';

  static const createTransacoes = '''
CREATE TABLE $tabelaTransacoes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tipo TEXT NOT NULL,
  valor REAL NOT NULL,
  data TEXT NOT NULL,
  categoriaId INTEGER NOT NULL,
  descricao TEXT,
  formaPagamento TEXT,
  observacoes TEXT,
  dataCriacao TEXT NOT NULL,
  FOREIGN KEY (categoriaId) REFERENCES $tabelaCategorias(id) ON DELETE CASCADE
);
''';

  // MVP3
  static const createRecorrencias = '''
CREATE TABLE $tabelaRecorrencias (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  categoriaId INTEGER NOT NULL,
  tipo TEXT NOT NULL, -- 'receita' ou 'despesa'
  valor REAL NOT NULL,
  descricao TEXT,
  regra TEXT NOT NULL, -- 'mensal','semanal','quinzenal','personalizado'
  diasintervalo INTEGER, -- usado quando regra='personalizado'
  proximaexecucao TEXT NOT NULL, -- ISO8601
  ativa INTEGER NOT NULL DEFAULT 1, -- 1/0
  datainicio TEXT NOT NULL, -- ISO8601
  datafim TEXT, -- nullable ISO8601
  datacriacao TEXT NOT NULL,
  FOREIGN KEY (categoriaId) REFERENCES $tabelaCategorias(id) ON DELETE CASCADE
);
''';

  // MVP4 (Orçamentos)
  static const createOrcamentos = '''
CREATE TABLE $tabelaOrcamentos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  categoriaId INTEGER NOT NULL,
  mesano TEXT NOT NULL, -- ex: '2026-01'
  valorlimite REAL NOT NULL,
  datacriacao TEXT NOT NULL,
  UNIQUE(categoriaId, mesano),
  FOREIGN KEY (categoriaId) REFERENCES $tabelaCategorias(id) ON DELETE CASCADE
);
''';

  static const idxTransacaoData = '''
CREATE INDEX idx_transacao_data ON $tabelaTransacoes(data);
''';

  static const idxTransacaoCategoria = '''
CREATE INDEX idx_transacao_categoria ON $tabelaTransacoes(categoriaId);
''';

  static const idxTransacaoTipo = '''
CREATE INDEX idx_transacao_tipo ON $tabelaTransacoes(tipo);
''';

  // MVP3
  static const idxRecorrenciaProxima = '''
CREATE INDEX idx_recorrencia_proxima ON $tabelaRecorrencias(proximaexecucao);
''';

  // MVP4
  static const idxOrcamentoMesAno = '''
CREATE INDEX idx_orcamento_mesano ON $tabelaOrcamentos(mesano);
''';
}
