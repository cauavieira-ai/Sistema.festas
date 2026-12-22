 =====================================================================
-- script-ddl.sql | Sistema de Controle de Acesso - Festas e Eventos
-- SGBD: MySQL 8 / MariaDB
-- =====================================================================
-- ATENCAO: apaga o banco anterior para o script poder ser executado do zero.
DROP DATABASE IF EXISTS sistema_festas;
CREATE DATABASE sistema_festas;
USE sistema_festas;

CREATE TABLE organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    telefone       VARCHAR(20)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    data_cadastro  DATE         NOT NULL
);

CREATE TABLE tipo_evento (
    id_tipo   INT AUTO_INCREMENT PRIMARY KEY,
    nome      VARCHAR(50)  NOT NULL UNIQUE,
    descricao VARCHAR(150) NOT NULL,
    ativo     BOOLEAN      NOT NULL DEFAULT TRUE
);

CREATE TABLE local_evento (
    id_local   INT AUTO_INCREMENT PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL,
    endereco   VARCHAR(150) NOT NULL,
    cidade     VARCHAR(60)  NOT NULL,
    capacidade INT          NOT NULL CHECK (capacidade > 0)
);

CREATE TABLE operador_portaria (
    id_operador INT AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    cpf         CHAR(11)     NOT NULL UNIQUE,
    turno       VARCHAR(10)  NOT NULL CHECK (turno IN ('Manha','Tarde','Noite'))
);

CREATE TABLE evento (
    id_evento         INT AUTO_INCREMENT PRIMARY KEY,
    id_organizador    INT          NOT NULL,
    id_tipo           INT          NOT NULL,
    id_local          INT          NOT NULL,
    nome_evento       VARCHAR(100) NOT NULL,
    data_hora         DATETIME     NOT NULL,
    capacidade_maxima INT          NOT NULL CHECK (capacidade_maxima > 0),
    FOREIGN KEY (id_organizador) REFERENCES organizador (id_organizador),
    FOREIGN KEY (id_tipo)        REFERENCES tipo_evento (id_tipo),
    FOREIGN KEY (id_local)       REFERENCES local_evento (id_local)
);

CREATE TABLE convidado (
    id_convidado   INT AUTO_INCREMENT PRIMARY KEY,
    id_evento      INT          NOT NULL,
    nome_completo  VARCHAR(100) NOT NULL,
    documento      VARCHAR(20),  -- conferido na portaria
    telefone       VARCHAR(20),
    grupo_familiar VARCHAR(60),
    eh_titular     BOOLEAN      NOT NULL DEFAULT TRUE,
    status_rsvp    VARCHAR(12)  NOT NULL DEFAULT 'Pendente'
                   CHECK (status_rsvp IN ('Pendente','Confirmado','Recusado')),
    UNIQUE (id_convidado, id_evento),
    FOREIGN KEY (id_evento) REFERENCES evento (id_evento)
);

CREATE TABLE convite (
    id_convite     INT AUTO_INCREMENT PRIMARY KEY,
    id_convidado   INT         NOT NULL UNIQUE,
    id_evento      INT         NOT NULL,
    codigo_qr      VARCHAR(50) NOT NULL UNIQUE,
    status_convite VARCHAR(10) NOT NULL DEFAULT 'Ativo'
                   CHECK (status_convite IN ('Ativo','Utilizado','Cancelado')),
    data_emissao   DATE        NOT NULL,
    -- garante que o convite pertence ao mesmo evento do convidado
    FOREIGN KEY (id_convidado, id_evento) REFERENCES convidado (id_convidado, id_evento)
);

CREATE TABLE portaria (
    id_entrada        INT AUTO_INCREMENT PRIMARY KEY,
    id_convite        INT      NOT NULL UNIQUE,  -- um check-in por QR Code
    id_operador       INT      NOT NULL,
    data_hora_entrada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_convite)  REFERENCES convite (id_convite),
    FOREIGN KEY (id_operador) REFERENCES operador_portaria (id_operador)
);

-- =====================================================================
-- ETAPA 1 - EVOLUCAO DA ESTRUTURA
-- =====================================================================

-- Regra de negocio: a gestao precisa saber se o evento esta agendado,
-- realizado ou cancelado. DEFAULT preserva os registros existentes.
ALTER TABLE evento
    ADD COLUMN status_evento VARCHAR(10) NOT NULL DEFAULT 'Agendado'
    CHECK (status_evento IN ('Agendado','Realizado','Cancelado'));

-- Regra de negocio: eventos corporativos costumam ter nomes longos
-- (empresa + campanha + ano), que nao cabiam em 100 caracteres.
ALTER TABLE evento
    MODIFY COLUMN nome_evento VARCHAR(150) NOT NULL;

-- Regra de negocio: o buffet precisa conhecer restricoes alimentares.
ALTER TABLE convidado
    ADD COLUMN restricao_alimentar VARCHAR(100) NOT NULL DEFAULT 'Nenhuma';

-- Regra de negocio 4: o QR Code e invalidado logo apos o primeiro uso.
-- (o reuso tambem e barrado pelo UNIQUE de portaria.id_convite)
CREATE TRIGGER trg_invalida_qr AFTER INSERT ON portaria
FOR EACH ROW
    UPDATE convite SET status_convite = 'Utilizado' WHERE id_convite = NEW.id_convite;

