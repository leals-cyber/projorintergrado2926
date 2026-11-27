DROP TABLE IF EXISTS item_solicitacao;
DROP TABLE IF EXISTS amostra;
DROP TABLE IF EXISTS solicitacao;
DROP TABLE IF EXISTS telefone_paciente;
DROP TABLE IF EXISTS exame;
DROP TABLE IF EXISTS funcionario;
DROP TABLE IF EXISTS paciente;
DROP TABLE IF EXISTS medico;
DROP TABLE IF EXISTS convenio;
DROP TABLE IF EXISTS setor;

CREATE TABLE setor (
    id    INTEGER      PRIMARY KEY,
    nome  VARCHAR(60)  NOT NULL UNIQUE
);

CREATE TABLE convenio (
    id    INTEGER      PRIMARY KEY,
    nome  VARCHAR(80)  NOT NULL UNIQUE
);

CREATE TABLE medico (
    id    INTEGER      PRIMARY KEY,
    nome  VARCHAR(120) NOT NULL,
    crm   VARCHAR(10)  NOT NULL,
    uf    CHAR(2)      NOT NULL,
    CONSTRAINT uq_medico_crm_uf UNIQUE (crm, uf)
);

CREATE TABLE paciente (
    id               INTEGER      PRIMARY KEY,
    nome             VARCHAR(120) NOT NULL,
    cpf              CHAR(11)     NOT NULL UNIQUE,
    data_nascimento  DATE         NOT NULL,
    sexo             CHAR(1)      NOT NULL CHECK (sexo IN ('F', 'M')),
    email            VARCHAR(120),
    convenio_id      INTEGER,
    criado_em        TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (convenio_id) REFERENCES convenio(id)
        ON DELETE SET NULL
);

CREATE TABLE funcionario (
    id         INTEGER      PRIMARY KEY,
    nome       VARCHAR(120) NOT NULL,
    cargo      VARCHAR(30)  NOT NULL
               CHECK (cargo IN ('BIOMEDICO', 'TECNICO', 'COLETADOR', 'RECEPCIONISTA')),
    ativo      BOOLEAN      NOT NULL DEFAULT TRUE,
    setor_id   INTEGER      NOT NULL,
    FOREIGN KEY (setor_id) REFERENCES setor(id)
        ON DELETE RESTRICT
);

CREATE TABLE exame (
    id           INTEGER       PRIMARY KEY,
    codigo       VARCHAR(10)   NOT NULL UNIQUE,
    nome         VARCHAR(100)  NOT NULL,
    preco        DECIMAL(10,2) NOT NULL CHECK (preco >= 0),
    prazo_horas  INTEGER       NOT NULL CHECK (prazo_horas > 0),
    setor_id     INTEGER       NOT NULL,
    FOREIGN KEY (setor_id) REFERENCES setor(id)
        ON DELETE RESTRICT
);

CREATE TABLE telefone_paciente (
    id           INTEGER      PRIMARY KEY,
    paciente_id  INTEGER      NOT NULL,
    numero       VARCHAR(15)  NOT NULL,
    CONSTRAINT uq_telefone_paciente UNIQUE (paciente_id, numero),
    FOREIGN KEY (paciente_id) REFERENCES paciente(id)
        ON DELETE CASCADE
);

CREATE TABLE solicitacao (
    id                 INTEGER      PRIMARY KEY,
    paciente_id        INTEGER      NOT NULL,
    medico_id          INTEGER,
    data_solicitacao   TIMESTAMP    NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status             VARCHAR(15)  NOT NULL DEFAULT 'ABERTA'
                       CHECK (status IN ('ABERTA', 'EM_ANALISE', 'CONCLUIDA', 'CANCELADA')),
    FOREIGN KEY (paciente_id) REFERENCES paciente(id)
        ON DELETE RESTRICT,
    FOREIGN KEY (medico_id) REFERENCES medico(id)
        ON DELETE SET NULL
);

CREATE TABLE amostra (
    id              INTEGER      PRIMARY KEY,
    solicitacao_id  INTEGER      NOT NULL,
    tipo            VARCHAR(20)  NOT NULL
                    CHECK (tipo IN ('SANGUE', 'URINA', 'FEZES', 'SALIVA')),
    coletada_em     TIMESTAMP    NOT NULL,
    coletor_id      INTEGER      NOT NULL,
    FOREIGN KEY (solicitacao_id) REFERENCES solicitacao(id)
        ON DELETE RESTRICT,
    FOREIGN KEY (coletor_id) REFERENCES funcionario(id)
        ON DELETE RESTRICT
);

CREATE TABLE item_solicitacao (
    solicitacao_id   INTEGER       NOT NULL,
    exame_id         INTEGER       NOT NULL,
    preco_cobrado    DECIMAL(10,2) NOT NULL CHECK (preco_cobrado >= 0),
    resultado        VARCHAR(200),
    liberado_em      TIMESTAMP,
    responsavel_id   INTEGER,
    PRIMARY KEY (solicitacao_id, exame_id),
    CHECK ((resultado IS NULL AND liberado_em IS NULL)
        OR (resultado IS NOT NULL AND liberado_em IS NOT NULL)),
    FOREIGN KEY (solicitacao_id) REFERENCES solicitacao(id)
        ON DELETE RESTRICT,
    FOREIGN KEY (exame_id) REFERENCES exame(id)
        ON DELETE RESTRICT,
    FOREIGN KEY (responsavel_id) REFERENCES funcionario(id)
        ON DELETE RESTRICT
);
