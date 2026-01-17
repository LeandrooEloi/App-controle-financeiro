class Schema {
  Schema._();

  // Banco
  static const dbName = 'financeiro.db';

  /// v1 MVP1: categorias + transacoes
  /// v2 MVP3: recorrencias
  /// v3 MVP4: orcamentos
  /// v4 MVP4.1: categorias.ehFixa
  /// v5 MVP4.2: metas
  static const dbVersion = 5;

  // Tabelas
  static const tabelaCategorias = 'categorias';
  static const tabelaTransacoes = 'transacoes';
  static const tabelaRecorrencias = 'recorrencias';
  static const tabelaOrcamentos = 'orcamentos';
  static const tabelaMetas = 'metas';

  // Colunas extras MVP4.1
  static const colCategoriaEhFixa = 'ehFixa';

  // MVP1 - Categorias
  // IMPORTANTE: já inclui ehFixa (v4) para instalações novas.
  static const createCategorias = '''
CREATE TABLE $tabelaCategorias (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT NOT NULL UNIQUE,
  cor TEXT NOT NULL,
  icone TEXT NOT NULL,
  tipoPermitido TEXT NOT NULL, -- 'receita' | 'despesa' | 'ambos'
  ativa INTEGER NOT NULL DEFAULT 1,
  dataCriacao TEXT NOT NULL,
  $colCategoriaEhFixa INTEGER NOT NULL DEFAULT 0
);
''';

  // MVP1 - Transações
  static const createTransacoes = '''
CREATE TABLE $tabelaTransacoes (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  tipo TEXT NOT NULL, -- 'receita' | 'despesa'
  valor REAL NOT NULL,
  data TEXT NOT NULL, -- ISO8601
  categoriaId INTEGER NOT NULL,
  descricao TEXT,
  formaPagamento TEXT,
  observacoes TEXT,
  dataCriacao TEXT NOT NULL,
  FOREIGN KEY (categoriaId) REFERENCES $tabelaCategorias(id) ON DELETE CASCADE
);
''';

  // MVP3 - Recorrências
  static const createRecorrencias = '''
CREATE TABLE $tabelaRecorrencias (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  categoriaId INTEGER NOT NULL,
  tipo TEXT NOT NULL, -- 'receita' | 'despesa'
  valor REAL NOT NULL,
  descricao TEXT,
  regra TEXT NOT NULL, -- 'mensal' | 'semanal' | 'quinzenal' | 'personalizado'
  diasintervalo INTEGER,
  proximaexecucao TEXT NOT NULL,
  ativa INTEGER NOT NULL DEFAULT 1,
  datainicio TEXT NOT NULL,
  datafim TEXT,
  datacriacao TEXT NOT NULL,
  FOREIGN KEY (categoriaId) REFERENCES $tabelaCategorias(id) ON DELETE CASCADE
);
''';

  // MVP4 - Orçamentos
  static const createOrcamentos = '''
CREATE TABLE $tabelaOrcamentos (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  categoriaId INTEGER NOT NULL,
  mesano TEXT NOT NULL, -- '2026-01'
  valorlimite REAL NOT NULL,
  datacriacao TEXT NOT NULL,
  UNIQUE(categoriaId, mesano),
  FOREIGN KEY (categoriaId) REFERENCES $tabelaCategorias(id) ON DELETE CASCADE
);
''';

  // MVP4.2 - Metas
  static const createMetas = '''
CREATE TABLE $tabelaMetas (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  nome TEXT NOT NULL,
  descricao TEXT,
  valor_alvo REAL NOT NULL,
  valor_atual REAL NOT NULL DEFAULT 0,
  data_alvo TEXT NOT NULL, -- ISO8601
  tipo TEXT NOT NULL, -- 'economia' | 'reducao_gastos'
  ativa INTEGER NOT NULL DEFAULT 1,
  data_criacao TEXT NOT NULL
);
''';

  // Índices
  static const idxTransacaoData = '''
CREATE INDEX IF NOT EXISTS idx_transacao_data ON $tabelaTransacoes(data);
''';

  static const idxTransacaoCategoria = '''
CREATE INDEX IF NOT EXISTS idx_transacao_categoria ON $tabelaTransacoes(categoriaId);
''';

  static const idxTransacaoTipo = '''
CREATE INDEX IF NOT EXISTS idx_transacao_tipo ON $tabelaTransacoes(tipo);
''';

  static const idxRecorrenciaProxima = '''
CREATE INDEX IF NOT EXISTS idx_recorrencia_proxima ON $tabelaRecorrencias(proximaexecucao);
''';

  static const idxOrcamentoMesAno = '''
CREATE INDEX IF NOT EXISTS idx_orcamento_mes_ano ON $tabelaOrcamentos(mesano);
''';

  static const idxMetaAtivaData = '''
CREATE INDEX IF NOT EXISTS idx_meta_ativa_data ON $tabelaMetas(ativa, data_alvo);
''';

  // Helpers (usados no onUpgrade)
  static String alterAddEhFixa() => '''
ALTER TABLE $tabelaCategorias
ADD COLUMN $colCategoriaEhFixa INTEGER NOT NULL DEFAULT 0;
''';
}
