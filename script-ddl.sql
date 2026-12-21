CREATE DATABASE IF NOT EXISTS sistema_festas;
USE sistema_festas;

-- Responsaveis pelos eventos
CREATE TABLE organizador (
    id_organizador INT AUTO_INCREMENT PRIMARY KEY,
    nome           VARCHAR(100) NOT NULL,
    telefone       VARCHAR(20)  NOT NULL,
    email          VARCHAR(100) NOT NULL UNIQUE,
    data_cadastro  DATE         NOT NULL
);

-- Os Tipos de evento sendo eles aniversário,casamento entre outros.
CREATE TABLE tipo_evento (
    id_tipo   INT AUTO_INCREMENT PRIMARY KEY,
    nome      VARCHAR(50)  NOT NULL UNIQUE,
    descricao VARCHAR(150) NOT NULL,
    ativo     BOOLEAN      NOT NULL DEFAULT TRUE
);

-- onde acontecem os eventos
CREATE TABLE local_evento (
    id_local   INT AUTO_INCREMENT PRIMARY KEY,
    nome       VARCHAR(100) NOT NULL,
    endereco   VARCHAR(150) NOT NULL,
    cidade     VARCHAR(60)  NOT NULL,
    capacidade INT          NOT NULL CHECK (capacidade > 0)
);


-- Equipe da recepção e chek-in do evento na portaria
CREATE TABLE operador_portaria (
    id_operador INT AUTO_INCREMENT PRIMARY KEY,
    nome        VARCHAR(100) NOT NULL,
    cpf         CHAR(11)     NOT NULL UNIQUE,
    turno       VARCHAR(10)  NOT NULL CHECK (turno IN ('Manha','Tarde','Noite'))
);

-- Eventos cadastrados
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

-- convidados do evento
CREATE TABLE convidado (
    id_convidado   INT AUTO_INCREMENT PRIMARY KEY,
    id_evento      INT          NOT NULL,
    nome_completo  VARCHAR(100) NOT NULL,
    telefone       VARCHAR(20),
    grupo_familiar VARCHAR(60),
    eh_titular     BOOLEAN      NOT NULL DEFAULT TRUE,
    status_rsvp    VARCHAR(12)  NOT NULL DEFAULT 'Pendente'
                   CHECK (status_rsvp IN ('Pendente','Confirmado','Recusado')),
    UNIQUE (id_convidado, id_evento),
    FOREIGN KEY (id_evento) REFERENCES evento (id_evento)
);

-- Convite com QR Code individual 
CREATE TABLE convite (
    id_convite     INT AUTO_INCREMENT PRIMARY KEY,
    id_convidado   INT         NOT NULL UNIQUE,
    id_evento      INT         NOT NULL,
    codigo_qr      VARCHAR(50) NOT NULL UNIQUE,
    status_convite VARCHAR(10) NOT NULL DEFAULT 'Ativo'
                   CHECK (status_convite IN ('Ativo','Utilizado','Cancelado')),
    data_emissao   DATE        NOT NULL,
    FOREIGN KEY (id_convidado, id_evento) REFERENCES convidado (id_convidado, id_evento)
);

-- Registro de entrada na portaria
CREATE TABLE portaria (
    id_entrada        INT AUTO_INCREMENT PRIMARY KEY,
    id_convite        INT      NOT NULL UNIQUE,
    id_operador       INT      NOT NULL,
    data_hora_entrada DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (id_convite)  REFERENCES convite (id_convite),
    FOREIGN KEY (id_operador) REFERENCES operador_portaria (id_operador)
);
USE sistema_festas;

-- Cenario 1 - Configuracao inicial: tipos de evento, locais e equipe de portaria.
INSERT INTO tipo_evento (id_tipo, nome, descricao) VALUES
    (1,'Aniversario','Festas de aniversario'),
    (2,'Casamento','Cerimonia e recepcao'),
    (3,'Corporativo','Eventos de empresas'),
    (4,'Formatura','Bailes e colacoes'),
    (5,'Cha de bebe','Recepcoes familiares');

INSERT INTO local_evento (id_local, nome, endereco, cidade, capacidade) VALUES
    (1,'Espaco Jardim','Rua das Acacias, 120','Natal',150),
    (2,'Buffet Mar Azul','Av. Beira Mar, 800','Natal',200),
    (3,'Centro Empresarial Potengi','Av. Central, 45','Parnamirim',300),
    (4,'Clube Serrano','Rua do Comercio, 10','Santa Cruz',250),
    (5,'Casa Villa Flor','Rua das Flores, 33','Sao Jose de Mipibu',80);

INSERT INTO operador_portaria (id_operador, nome, cpf, turno) VALUES
    (1,'Carlos Lima','11111111101','Noite'),
    (2,'Fernanda Rocha','11111111102','Noite'),
    (3,'Joao Batista','11111111103','Tarde'),
    (4,'Patricia Nunes','11111111104','Manha'),
    (5,'Rafael Souza','11111111105','Tarde');
