DROP TABLE IF EXISTS fila_espera;
DROP TABLE IF EXISTS credito;
DROP TABLE IF EXISTS pagamento;
DROP TABLE IF EXISTS agendamento;
DROP TABLE IF EXISTS reserva;
DROP TABLE IF EXISTS pacote_servico;
DROP TABLE IF EXISTS pacote;
DROP TABLE IF EXISTS cliente;
DROP TABLE IF EXISTS disponibilidade;
DROP TABLE IF EXISTS profissional_especialidade;
DROP TABLE IF EXISTS profissional;
DROP TABLE IF EXISTS servico;
DROP TABLE IF EXISTS especialidade;

-- QUEM ATENDE

CREATE TABLE especialidade (
    id_especialidade INT          NOT NULL AUTO_INCREMENT,
    nome             VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id_especialidade),
    UNIQUE KEY uk_especialidade_nome (nome)
) ENGINE = InnoDB;

CREATE TABLE servico (
    id_servico       INT           NOT NULL AUTO_INCREMENT,
    nome             VARCHAR(100)  NOT NULL,
    duracao_min      INT           NOT NULL,
    valor            DECIMAL(10,2) NOT NULL,
    id_especialidade INT           NOT NULL,
    PRIMARY KEY (id_servico),
    CONSTRAINT fk_servico_especialidade
        FOREIGN KEY (id_especialidade) REFERENCES especialidade (id_especialidade),
    CONSTRAINT ck_servico_duracao CHECK (duracao_min > 0),
    CONSTRAINT ck_servico_valor   CHECK (valor >= 0)
) ENGINE = InnoDB;

CREATE TABLE profissional (
    id_profissional INT          NOT NULL AUTO_INCREMENT,
    nome            VARCHAR(100) NOT NULL,
    telefone        VARCHAR(20),
    PRIMARY KEY (id_profissional)
) ENGINE = InnoDB;

CREATE TABLE profissional_especialidade (
    id_profissional  INT NOT NULL,
    id_especialidade INT NOT NULL,
    PRIMARY KEY (id_profissional, id_especialidade),
    CONSTRAINT fk_pe_profissional
        FOREIGN KEY (id_profissional)  REFERENCES profissional (id_profissional),
    CONSTRAINT fk_pe_especialidade
        FOREIGN KEY (id_especialidade) REFERENCES especialidade (id_especialidade)
) ENGINE = InnoDB;

CREATE TABLE disponibilidade (
    id_disponibilidade INT      NOT NULL AUTO_INCREMENT,
    id_profissional    INT      NOT NULL,
    dia_semana         TINYINT  NOT NULL,
    hora_inicio        TIME     NOT NULL,
    hora_fim           TIME     NOT NULL,
    PRIMARY KEY (id_disponibilidade),
    CONSTRAINT fk_disp_profissional
        FOREIGN KEY (id_profissional) REFERENCES profissional (id_profissional),
    CONSTRAINT ck_disp_dia  CHECK (dia_semana BETWEEN 1 AND 7),
    CONSTRAINT ck_disp_hora CHECK (hora_fim > hora_inicio)
) ENGINE = InnoDB;

-- A RESERVA

CREATE TABLE cliente (
    id_cliente INT          NOT NULL AUTO_INCREMENT,
    nome       VARCHAR(100) NOT NULL,
    cpf        CHAR(11)     NOT NULL,
    email      VARCHAR(120),
    telefone   VARCHAR(20),
    PRIMARY KEY (id_cliente),
    UNIQUE KEY uk_cliente_cpf (cpf)
) ENGINE = InnoDB;

CREATE TABLE pacote (
    id_pacote INT           NOT NULL AUTO_INCREMENT,
    nome      VARCHAR(100)  NOT NULL,
    valor     DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_pacote),
    CONSTRAINT ck_pacote_valor CHECK (valor >= 0)
) ENGINE = InnoDB;

CREATE TABLE pacote_servico (
    id_pacote       INT           NOT NULL,
    id_servico      INT           NOT NULL,
    valor_no_pacote DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_pacote, id_servico),
    CONSTRAINT fk_ps_pacote
        FOREIGN KEY (id_pacote)  REFERENCES pacote (id_pacote),
    CONSTRAINT fk_ps_servico
        FOREIGN KEY (id_servico) REFERENCES servico (id_servico),
    CONSTRAINT ck_ps_valor CHECK (valor_no_pacote >= 0)
) ENGINE = InnoDB;

CREATE TABLE reserva (
    id_reserva       INT           NOT NULL AUTO_INCREMENT,
    id_cliente       INT           NOT NULL,
    canal            VARCHAR(10)   NOT NULL,
    data_atendimento DATE          NOT NULL,
    data_reserva     DATE          NOT NULL DEFAULT (CURRENT_DATE),
    valor_total      DECIMAL(10,2) NOT NULL,
    status           VARCHAR(12)   NOT NULL DEFAULT 'confirmada',
    PRIMARY KEY (id_reserva),
    CONSTRAINT fk_reserva_cliente
        FOREIGN KEY (id_cliente) REFERENCES cliente (id_cliente),
    CONSTRAINT ck_reserva_canal  CHECK (canal IN ('site', 'recepcao')),
    CONSTRAINT ck_reserva_valor  CHECK (valor_total >= 0),
    CONSTRAINT ck_reserva_status CHECK (status IN ('confirmada', 'concluida', 'cancelada', 'falta'))
) ENGINE = InnoDB;

CREATE TABLE agendamento (
    id_agendamento         INT           NOT NULL AUTO_INCREMENT,
    id_reserva             INT           NOT NULL,
    id_servico             INT           NOT NULL,
    id_profissional        INT           NOT NULL,
    id_pacote              INT           NULL,
    profissional_escolhido BOOLEAN       NOT NULL DEFAULT FALSE,
    hora_inicio            DATETIME      NOT NULL,
    hora_fim               DATETIME      NOT NULL,
    hora_chegada           DATETIME      NULL,
    valor_cobrado          DECIMAL(10,2) NOT NULL,
    status                 VARCHAR(10)   NOT NULL DEFAULT 'agendado',
    PRIMARY KEY (id_agendamento),
    CONSTRAINT fk_agend_reserva
        FOREIGN KEY (id_reserva)      REFERENCES reserva (id_reserva),
    CONSTRAINT fk_agend_servico
        FOREIGN KEY (id_servico)      REFERENCES servico (id_servico),
    CONSTRAINT fk_agend_profissional
        FOREIGN KEY (id_profissional) REFERENCES profissional (id_profissional),
    CONSTRAINT fk_agend_pacote
        FOREIGN KEY (id_pacote)       REFERENCES pacote (id_pacote),
    CONSTRAINT ck_agend_horas  CHECK (hora_fim > hora_inicio),
    CONSTRAINT ck_agend_valor  CHECK (valor_cobrado >= 0),
    CONSTRAINT ck_agend_status CHECK (status IN ('agendado', 'concluido', 'cancelado', 'liberado')),
    KEY idx_agend_prof_horario (id_profissional, hora_inicio, hora_fim)
) ENGINE = InnoDB;

-- DINHEIRO E FILA

CREATE TABLE pagamento (
    id_pagamento   INT           NOT NULL AUTO_INCREMENT,
    id_reserva     INT           NOT NULL,
    tipo           VARCHAR(10)   NOT NULL,
    valor          DECIMAL(10,2) NOT NULL,
    data_pagamento DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    cartao_final   CHAR(4)       NULL,
    status         VARCHAR(10)   NOT NULL DEFAULT 'aprovado',
    PRIMARY KEY (id_pagamento),
    CONSTRAINT fk_pag_reserva
        FOREIGN KEY (id_reserva) REFERENCES reserva (id_reserva),
    CONSTRAINT ck_pag_tipo   CHECK (tipo IN ('cartao', 'credito')),
    CONSTRAINT ck_pag_valor  CHECK (valor > 0),
    CONSTRAINT ck_pag_status CHECK (status IN ('aprovado', 'estornado')),
    CONSTRAINT ck_pag_cartao CHECK (
        (tipo = 'cartao'  AND cartao_final IS NOT NULL) OR
        (tipo = 'credito' AND cartao_final IS NULL))
) ENGINE = InnoDB;

CREATE TABLE credito (
    id_credito        INT           NOT NULL AUTO_INCREMENT,
    id_reserva_origem INT           NOT NULL,
    id_reserva_uso    INT           NULL,
    valor             DECIMAL(10,2) NOT NULL,
    data_geracao      DATE          NOT NULL DEFAULT (CURRENT_DATE),
    utilizado         BOOLEAN       NOT NULL DEFAULT FALSE,
    PRIMARY KEY (id_credito),
    CONSTRAINT fk_cred_origem
        FOREIGN KEY (id_reserva_origem) REFERENCES reserva (id_reserva),
    CONSTRAINT fk_cred_uso
        FOREIGN KEY (id_reserva_uso)    REFERENCES reserva (id_reserva),
    CONSTRAINT ck_cred_valor CHECK (valor > 0),
    CONSTRAINT ck_cred_uso   CHECK (utilizado = (id_reserva_uso IS NOT NULL)),
    CONSTRAINT ck_cred_dif   CHECK (id_reserva_uso IS NULL OR id_reserva_uso <> id_reserva_origem)
) ENGINE = InnoDB;

CREATE TABLE fila_espera (
    id_fila           INT         NOT NULL AUTO_INCREMENT,
    id_cliente        INT         NOT NULL,
    id_servico        INT         NOT NULL,
    id_profissional   INT         NULL,
    id_agendamento    INT         NULL,
    data_hora_chegada DATETIME    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status            VARCHAR(10) NOT NULL DEFAULT 'aguardando',
    PRIMARY KEY (id_fila),
    CONSTRAINT fk_fila_cliente
        FOREIGN KEY (id_cliente)      REFERENCES cliente (id_cliente),
    CONSTRAINT fk_fila_servico
        FOREIGN KEY (id_servico)      REFERENCES servico (id_servico),
    CONSTRAINT fk_fila_profissional
        FOREIGN KEY (id_profissional) REFERENCES profissional (id_profissional),
    CONSTRAINT fk_fila_agendamento
        FOREIGN KEY (id_agendamento)  REFERENCES agendamento (id_agendamento),
    CONSTRAINT ck_fila_status CHECK (status IN ('aguardando', 'atendido', 'desistiu'))
) ENGINE = InnoDB;
