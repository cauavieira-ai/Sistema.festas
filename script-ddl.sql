-- =====================================================================
-- script-ddl.sql | Sistema de Controle de Acesso - Festas e Eventos
-- SGBD: MySQL 8 / MariaDB
--
-- Aqui a gente monta a "casa" do sistema: cria o banco e as tabelas
-- que vao guardar os eventos, os convidados e as entradas.
-- =====================================================================
-- Atencao, pessoal! Esta linha apaga o banco antigo, se ele existir.
-- Assim da para rodar tudo de novo sem dor de cabeca. So nao rode
-- em um banco com dados de verdade, ta?
DROP DATABASE IF EXISTS sistema_festas;
CREATE DATABASE sistema_festas;
USE sistema_festas;

-- Primeiro, quem da a festa. Cada um tem seu e-mail, sem repeticao.
CREATE TABLE organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    telefone       VARCHAR(20)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    data_cadastro  DATE         NOT NULL
);

-- Vai ser o que? Aniversario, casamento, formatura...
-- Se a gente parar de fazer um tipo, e so desativar, sem apagar a historia.
CREATE TABLE tipo_evento (
    id_tipo   INT AUTO_INCREMENT PRIMARY KEY,
    nome      VARCHAR(50)  NOT NULL UNIQUE,
    descricao VARCHAR(150) NOT NULL,
    ativo     BOOLEAN      NOT NULL DEFAULT TRUE
);

-- Onde a gente vai se encontrar. E tem que caber pelo menos uma pessoa, ne?
CREATE TABLE local_evento (
    id_local   INT AUTO_INCREMENT PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL,
    endereco   VARCHAR(150) NOT NULL,
    cidade     VARCHAR(60)  NOT NULL,
    capacidade INT          NOT NULL CHECK (capacidade > 0)
);

-- O pessoal que fica na porta, com um sorriso no rosto e o leitor na mao.
CREATE TABLE operador_portaria (
    id_operador INT AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    cpf         CHAR(11)     NOT NULL UNIQUE,
    turno       VARCHAR(10)  NOT NULL CHECK (turno IN ('Manha','Tarde','Noite'))
);

-- Aqui mora a festa! Quem organiza, que tipo e, onde e quando vai ser.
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

-- A famosa lista de convidados. Todo mundo entra como 'Pendente'
-- ate dar aquela resposta: vou ou nao vou.
CREATE TABLE convidado (
    id_convidado   INT AUTO_INCREMENT PRIMARY KEY,
    id_evento      INT          NOT NULL,
    nome_completo  VARCHAR(100) NOT NULL,
    documento      VARCHAR(20),  -- o porteiro confere na entrada
    telefone       VARCHAR(20),
    grupo_familiar VARCHAR(60),
    eh_titular     BOOLEAN      NOT NULL DEFAULT TRUE,
    status_rsvp    VARCHAR(12)  NOT NULL DEFAULT 'Pendente'
                   CHECK (status_rsvp IN ('Pendente','Confirmado','Recusado')),
    UNIQUE (id_convidado, id_evento),
    FOREIGN KEY (id_evento) REFERENCES evento (id_evento)
);

-- Um convite por pessoa, cada um com seu QR Code.
-- Nada de mandar print para o primo!
CREATE TABLE convite (
    id_convite     INT AUTO_INCREMENT PRIMARY KEY,
    id_convidado   INT         NOT NULL UNIQUE,
    id_evento      INT         NOT NULL,
    codigo_qr      VARCHAR(50) NOT NULL UNIQUE,
    status_convite VARCHAR(10) NOT NULL DEFAULT 'Ativo'
                   CHECK (status_convite IN ('Ativo','Utilizado','Cancelado')),
    data_emissao   DATE        NOT NULL,
    -- nao deixa o convite apontar para um evento diferente do evento do convidado
    FOREIGN KEY (id_convidado, id_evento) REFERENCES convidado (id_convidado, id_evento)
);

-- O caderninho da porta: quem chegou, que horas e quem deixou passar.
CREATE TABLE portaria (
    id_entrada        INT AUTO_INCREMENT PRIMARY KEY,
    id_convite        INT      NOT NULL UNIQUE,  -- cada convite so entra uma vez
    id_operador       INT      NOT NULL,
    data_hora_entrada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_convite)  REFERENCES convite (id_convite),
    FOREIGN KEY (id_operador) REFERENCES operador_portaria (id_operador)
);

-- =====================================================================
-- ETAPA 1 - EVOLUCAO DA ESTRUTURA
-- Ajustes que surgiram depois, conforme o sistema ganhou novas necessidades.
-- =====================================================================

-- A festa esta marcada, ja rolou ou foi cancelada? Agora da para saber.
-- Quem ja estava cadastrado vira 'Agendado' sozinho.
ALTER TABLE evento
    ADD COLUMN status_evento VARCHAR(10) NOT NULL DEFAULT 'Agendado'
    CHECK (status_evento IN ('Agendado','Realizado','Cancelado'));

-- Nome de festa de empresa e quase um textao,
-- entao demos mais espaco para ele.
ALTER TABLE evento
    MODIFY COLUMN nome_evento VARCHAR(150) NOT NULL;

-- Tem gente que nao pode comer gluten, lactose... O buffet precisa saber,
-- para ninguem passar mal nem ficar so olhando.
ALTER TABLE convidado
    ADD COLUMN restricao_alimentar VARCHAR(100) NOT NULL DEFAULT 'Nenhuma';

-- Antes de deixar entrar, o banco da uma conferida: convite cancelado
-- (ou ja usado) nao passa, nem com muita conversa.
DELIMITER $$
CREATE TRIGGER trg_confere_qr BEFORE INSERT ON portaria
FOR EACH ROW
BEGIN
    IF (SELECT status_convite FROM convite WHERE id_convite = NEW.id_convite) <> 'Ativo' THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Entrada negada: convite cancelado ou ja utilizado';
    END IF;
END$$
DELIMITER ;

-- Passou pela porta? O QR Code ja era: vira 'Utilizado' na hora.
CREATE TRIGGER trg_invalida_qr AFTER INSERT ON portaria
FOR EACH ROW
    UPDATE convite SET status_convite = 'Utilizado' WHERE id_convite = NEW.id_convite;

