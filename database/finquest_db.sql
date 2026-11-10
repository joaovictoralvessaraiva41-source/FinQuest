CREATE DATABASE finquest_BD
    CHARACTER SET utf8mb4
    COLLATE utf8mb4_unicode_ci;

USE finquest_BD;

CREATE TABLE usuarios (
    id BIGINT NOT NULL AUTO_INCREMENT,
    email VARCHAR(255) NOT NULL,
    senha VARCHAR(255) NOT NULL,
    nome_completo VARCHAR(150) NOT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE (email)
);

CREATE TABLE missoes (
    id BIGINT NOT NULL AUTO_INCREMENT,
    codigo_missao VARCHAR(50) NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    descricao VARCHAR(500),
    ordem_exibicao INT NOT NULL DEFAULT 0,
    pontos_recompensa INT NOT NULL DEFAULT 0,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    UNIQUE (codigo_missao),
    CHECK (ordem_exibicao >= 0),
    CHECK (pontos_recompensa >= 0)
);

CREATE TABLE metas_financeiras (
    id BIGINT NOT NULL AUTO_INCREMENT,
    usuario_id BIGINT NOT NULL,
    titulo VARCHAR(150) NOT NULL,
    categoria VARCHAR(100),
    valor_meta DECIMAL(12 , 2 ) NOT NULL,
    prazo_meses INT,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atualizado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    UNIQUE (usuario_id , titulo),
    FOREIGN KEY (usuario_id)
        REFERENCES usuarios (id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CHECK (valor_meta > 0),
    CHECK (prazo_meses IS NULL OR prazo_meses > 0)
);

CREATE TABLE movimentacoes_poupanca (
    id BIGINT NOT NULL AUTO_INCREMENT,
    meta_financeira_id BIGINT NOT NULL,
    valor DECIMAL(12,2) NOT NULL,
    criado_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,

    PRIMARY KEY (id),
    FOREIGN KEY (meta_financeira_id) REFERENCES metas_financeiras(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CHECK (valor > 0)
);

CREATE TABLE progresso_missoes_usuarios (
    id BIGINT NOT NULL AUTO_INCREMENT,
    usuario_id BIGINT NOT NULL,
    missao_id BIGINT NOT NULL,
    concluido_em TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    pontos_obtidos INT NOT NULL DEFAULT 0,

    PRIMARY KEY (id),
    UNIQUE (usuario_id, missao_id),
    FOREIGN KEY (usuario_id) REFERENCES usuarios(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    FOREIGN KEY (missao_id) REFERENCES missoes(id)
        ON DELETE RESTRICT ON UPDATE CASCADE,
    CHECK (pontos_obtidos >= 0)
);
