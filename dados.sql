CREATE TABLE IF NOT EXISTS categoria(
	id BIGINT PRIMARY KEY,
	nome VARCHAR(120) NOT NULL UNIQUE,
	descricao TEXT,
	ativo BOOLEAN NOT NULL DEFAULT true,
	dt_criacao TIMESTAMPTZ NOT NULL DEFAULT now(),
	dt_atualizacao TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS unidade_medida(
	id SMALLINT PRIMARY KEY,
	sigla VARCHAR(10) NOT NULL UNIQUE,
	descricao VARCHAR(80)
);

CREATE TABLE IF NOT EXISTS produto(
	id BIGINT PRIMARY KEY,
	sku VARCHAR(40) NOT NULL UNIQUE,
	nome VARCHAR(200) NOT NULL,
	id_categoria BIGINT NOT NULL REFERENCES categoria(id),
	id_unidade BIGINT NOT NULL REFERENCES unidade_medida(id),
	pericivel BOOLEAN NOT NULL,
	controla_lote BOOLEAN NOT NULL,
	preco_custo_avg NUMERIC(14, 4) NOT NULL,
	estoque_min NUMERIC(14, 3),
	estoque_max NUMERIC(14, 3),
	ativo BOOLEAN NOT NULL DEFAULT true,
	dt_criacao TIMESTAMPTZ NOT NULL DEFAULT now(),
	dt_atualizacao TIMESTAMPTZ,
	CHECK ((pericivel = true AND controla_lote = true) OR pericivel = true)
);

CREATE TABLE IF NOT EXISTS fornecedor(
	id BIGINT PRIMARY KEY,
	nome_fantasia VARCHAR(200) NOT NULL,
	razao_social VARCHAR(200),
	cnpj VARCHAR(18) NOT NULL UNIQUE,
	ie VARCHAR(20),
	email VARCHAR(120),
	telefone VARCHAR(20),
	ativo BOOLEAN NOT NULL DEFAULT true,
	dt_criacao TIMESTAMPTZ NOT NULL DEFAULT now(),
	dt_atualizacao TIMESTAMPTZ
);

CREATE TABLE IF NOT EXISTS endereco(
	id BIGINT PRIMARY KEY,
	logradouro VARCHAR(200) NOT NULL,
	numero VARCHAR(20),
	complemento VARCHAR(80),
	bairro VARCHAR(100),
	cidade VARCHAR(100) NOT NULL,
	uf CHAR(2) NOT NULL,
	cep VARCHAR(9),
	pais VARCHAR(60)
);

CREATE TABLE IF NOT EXISTS fornecedor_endereco(
	id_fornecedor BIGINT NOT NULL REFERENCES fornecedor(id),
	id_endereco BIGINT NOT NULL REFERENCES endereco(id),
	tipo VARCHAR(20),
	PRIMARY KEY (id_fornecedor, id_endereco)
);

CREATE TABLE IF NOT EXISTS local_estoque(
	id BIGINT PRIMARY KEY,
	codigo VARCHAR(30) NOT NULL UNIQUE,
	descricao VARCHAR(120),
	tipo VARCHAR(20) NOT NULL,
	ativo BOOLEAN NOT NULL DEFAULT true,
	CHECK (tipo IN ('CD', 'LOJA'))
);

CREATE TABLE IF NOT EXISTS endereco_logistico(
	id BIGINT PRIMARY KEY,
	id_local BIGINT NOT NULL REFERENCES local_estoque(id),
	codigo VARCHAR(30) NOT NULL UNIQUE,
	descricao VARCHAR(120),
	capacidade NUMERIC(14, 3),
	unidade_capacidade VARCHAR(10),
	ativo BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS lote(
	id BIGINT PRIMARY KEY,
	id_produto BIGINT NOT NULL REFERENCES produto(id),
	codigo_lote VARCHAR(60) NOT NULL,
	dt_fabricacao DATE,
	dt_validade DATE,
	ativo BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS estoque_saldo(
	id_produto BIGINT NOT NULL REFERENCES produto(id),
	id_local BIGINT NOT NULL REFERENCES local_estoque(id),
	id_lote BIGINT NOT NULL REFERENCES lote(id),
	quantidade NUMERIC(14, 3) NOT NULL,
	custo_medio NUMERIC(14, 4) NOT NULL,
	dt_atualizacao TIMESTAMPTZ NOT NULL DEFAULT now(),
	PRIMARY KEY (id_produto, id_local, id_lote)
);

CREATE TABLE IF NOT EXISTS inventario_cab(
	id BIGINT PRIMARY KEY,
	id_local BIGINT NOT NULL REFERENCES local_estoque(id),
	referencia VARCHAR(40) NOT NULL UNIQUE,
	tipo VARCHAR(20) NOT NULL,
	status VARCHAR(20) NOT NULL,
	dt_abertura TIMESTAMPTZ NOT NULL DEFAULT now(),
	dt_fechamento TIMESTAMPTZ,
	CHECK (tipo IN ('ciclico', 'geral')),
  	CHECK (status IN ('aberto', 'fechado'))
);

CREATE TABLE IF NOT EXISTS inventario_item(
	id_inventario BIGINT NOT NULL REFERENCES inventario_cab(id),
	seq INTEGER NOT NULL,
	id_produto BIGINT NOT NULL REFERENCES produto(id),
	id_lote BIGINT REFERENCES lote(id),
	quantidade_contada NUMERIC(14, 3) NOT NULL,
	quantidade_sistema NUMERIC(14, 3) NOT NULL,
	divergencia NUMERIC(14, 3) NOT NULL,
	PRIMARY KEY (id_inventario, seq)
);

CREATE TABLE IF NOT EXISTS tipo_movimento(
	id SMALLINT PRIMARY KEY,
	codigo VARCHAR(10) NOT NULL UNIQUE,
	descricao VARCHAR(120),
	fator SMALLINT NOT NULL,
	CHECK (codigo IN ('ENTRADA', 'SAIDA', 'AJUSTE', 'TRANSF')),
	CHECK (fator IN (1, -1))
);

CREATE TABLE IF NOT EXISTS usuario(
	id BIGINT PRIMARY KEY,
	nome VARCHAR(120) NOT NULL,
	email VARCHAR(120) NOT NULL UNIQUE,
	hash_senha VARCHAR(200) NOT NULL,
	ativo BOOLEAN NOT NULL DEFAULT true,
	dt_criacao TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE TABLE IF NOT EXISTS movimento_estoque(
	id BIGINT PRIMARY KEY,
	id_tipo SMALLINT NOT NULL REFERENCES tipo_movimento(id),
	id_local BIGINT NOT NULL REFERENCES local_estoque(id),
	id_produto BIGINT NOT NULL REFERENCES produto(id),
	id_lote BIGINT REFERENCES lote(id),
	quantidade NUMERIC(14, 3),
	custo_unit NUMERIC(14, 4),
	valor_total NUMERIC(14, 4) GENERATED ALWAYS AS (quantidade * custo_unit) STORED,
	origem VARCHAR(30) NOT NULL,
	documento VARCHAR(60),
	dt_mov TIMESTAMPTZ NOT NULL,
	usuario_criacao BIGINT NOT NULL REFERENCES usuario(id),
	observacao TEXT,
	CHECK (origem in ('REC', 'EXP', 'INV', 'AJU', 'MOV'))
);

CREATE TABLE IF NOT EXISTS ajuste_estoque(
	id BIGINT PRIMARY KEY,
	id_local BIGINT NOT NULL REFERENCES local_estoque(id),
	id_produto BIGINT NOT NULL REFERENCES produto(id),
	id_lote BIGINT REFERENCES lote(id),
	quantidade NUMERIC(14, 3) NOT NULL,
	motivo VARCHAR(120) NOT NULL,
	valor_estimado NUMERIC(14, 4),
	dt_ajuste TIMESTAMPTZ NOT NULL,
	aprovado_por BIGINT REFERENCES usuario(id)
);

CREATE TABLE IF NOT EXISTS perfil(
	id SMALLINT PRIMARY KEY,
	codigo VARCHAR(30) NOT NULL UNIQUE,
	descricao VARCHAR(120),
	ativo BOOLEAN NOT NULL DEFAULT true
);

CREATE TABLE IF NOT EXISTS usuario_perfil(
	id_usuario BIGINT NOT NULL REFERENCES usuario(id),
	id_perfil SMALLINT NOT NULL REFERENCES perfil(id),
	PRIMARY KEY (id_usuario, id_perfil)
);

CREATE TABLE IF NOT EXISTS log_auditoria(
	id BIGINT PRIMARY KEY,
	tabela VARCHAR(60) NOT NULL,
	id_registro VARCHAR(60) NOT NULL,
	acao VARCHAR(10) NOT NULL,
	antes JSONB,
	depois JSONB,
	id_usuario BIGINT REFERENCES usuario(id),
	dt_evento TIMESTAMPTZ NOT NULL,
	CHECK (acao IN ('INSERT', 'UPDATE', 'DELETE'))
)