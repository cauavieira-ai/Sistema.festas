-- =====================================================================
-- script-dml.sql | Povoamento orientado a cenarios
--
-- Agora vamos dar vida ao banco! Os dados seguem uma historinha, na ordem
-- em que as coisas aconteceriam no dia a dia.
-- =====================================================================
USE sistema_festas;

-- Cenario 1 - Antes da primeira festa, a gente arruma a casa:
-- que festas fazemos, onde elas acontecem e quem fica na porta.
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

-- Cenario 2 - Olha o pessoal chegando para se cadastrar!
-- (E tem um 'TESTE SISTEMA' ali que alguem esqueceu. Quem nunca?)
INSERT INTO organizador (id_organizador, nome, telefone, email, data_cadastro) VALUES
    (1,'Mariana Costa','84990000001','mariana@example.com','2026-06-01'),
    (2,'Pedro Alves','84990000002','pedro@example.com','2026-06-05'),
    (3,'Empresa TechNorte','84990000003','eventos@technorte.example.com','2026-07-10'),
    (4,'Juliana Freitas','84990000004','juliana@example.com','2026-08-02'),
    (5,'Lucas Martins','84990000005','lucas@example.com','2026-09-15'),
    (6,'TESTE SISTEMA','00000000000','teste@teste.com','2026-09-20');

-- Cenario 3 - Agenda aberta, bora marcar as festas.
INSERT INTO evento (id_evento, id_organizador, id_tipo, id_local, nome_evento, data_hora, capacidade_maxima) VALUES
    (1,1,1,1,'Aniversario de 30 anos da Mariana','2026-08-15 19:00:00',100),
    (2,2,2,2,'Casamento de Pedro e Ana','2026-10-10 17:00:00',180),
    (3,3,3,3,'Confraternizacao TechNorte 2026','2026-12-18 18:00:00',250),
    (4,4,4,4,'Formatura de Juliana','2027-01-23 21:00:00',200),
    (5,5,5,5,'Cha de bebe da Helena','2027-02-14 15:00:00',60);

-- Cenario 4 - Chamando a galera! Uns ja confirmaram, outros recusaram
-- e alguns ainda estao naquele 'vou ver e te aviso'.
INSERT INTO convidado (id_convidado, id_evento, nome_completo, telefone, grupo_familiar, eh_titular, status_rsvp) VALUES
    (1, 1, 'Ana Beatriz Silva', '84981000001', 'Silva', 1, 'Confirmado'),
    (2, 1, 'Bruno Silva', NULL, 'Silva', 0, 'Confirmado'),
    (3, 1, 'Camila Dantas', '84981000003', NULL, 1, 'Pendente'),
    (4, 2, 'Diego Fernandes', '84981000004', 'Fernandes', 1, 'Confirmado'),
    (5, 2, 'Elisa Fernandes', NULL, 'Fernandes', 0, 'Confirmado'),
    (6, 2, 'Fabio Gomes', '84981000006', NULL, 1, 'Recusado'),
    (7, 3, 'Gabriela Melo', '84981000007', NULL, 1, 'Confirmado'),
    (8, 3, 'Henrique Pinto', '84981000008', NULL, 1, 'Confirmado'),
    (9, 3, 'Isabela Ramos', '84981000009', NULL, 1, 'Confirmado'),
    (10, 4, 'Jorge Medeiros', '84981000010', NULL, 1, 'Confirmado'),
    (11, 4, 'Larissa Moura', '84981000011', NULL, 1, 'Pendente'),
    (12, 5, 'Marcos Vieira', '84981000012', NULL, 1, 'Confirmado'),
    (13, 5, 'Natalia Vieira', NULL, 'Vieira', 0, 'Pendente'),
    (14, 4, 'Jorge Medeiros', '84981000010', NULL, 1, 'Pendente');
-- Ops: o Jorge (14) entrou duas vezes na lista. Vamos resolver mais adiante.

-- Cenario 5 - Convites saindo do forno, cada um com seu QR Code.
-- (Larissa e Natalia ainda nao receberam, por isso faltam os ids 11 e 13.)
INSERT INTO convite (id_convite, id_convidado, id_evento, codigo_qr, status_convite, data_emissao) VALUES
    (1, 1, 1, 'QR-EV1-0001', 'Ativo', '2026-08-01'),
    (2, 2, 1, 'QR-EV1-0002', 'Ativo', '2026-08-01'),
    (3, 3, 1, 'QR-EV1-0003', 'Ativo', '2026-08-01'),
    (4, 4, 2, 'QR-EV2-0004', 'Ativo', '2026-09-20'),
    (5, 5, 2, 'QR-EV2-0005', 'Ativo', '2026-09-20'),
    (6, 6, 2, 'QR-EV2-0006', 'Cancelado', '2026-09-20'),
    (7, 7, 3, 'QR-EV3-0007', 'Ativo', '2026-11-30'),
    (8, 8, 3, 'QR-EV3-0008', 'Ativo', '2026-11-30'),
    (9, 9, 3, 'QR-EV3-0009', 'Ativo', '2026-11-30'),
    (10, 10, 4, 'QR-EV4-0010', 'Ativo', '2026-12-01'),
    (12, 12, 5, 'QR-EV5-0012', 'Ativo', '2026-12-10'),
    (14, 14, 4, 'QR-EV4-0014', 'Cancelado', '2026-12-01');

-- Cenario 6 - Chegou o dia! A fila anda e o QR Code vai sendo lido.
INSERT INTO portaria (id_entrada, id_convite, id_operador, data_hora_entrada) VALUES
    (1,1,1,'2026-08-15 19:05:00'),
    (2,2,1,'2026-08-15 19:06:00'),
    (3,4,2,'2026-10-10 16:50:00'),
    (4,5,2,'2026-10-10 16:51:00'),
    (5,7,3,'2026-12-18 18:10:00'),
    (6,8,5,'2026-12-18 18:22:00');

-- =====================================================================
-- ETAPA 2 - SANEAMENTO (a faxina do banco)
-- Os IDs usados aqui foram descobertos nas investigacoes do script-dql.sql.
-- =====================================================================

-- Cenario 7 - Hora de colocar a vida em dia.
-- Essas duas festas ja foram (e deixaram saudade), entao: 'Realizado'.
UPDATE evento SET status_evento = 'Realizado' WHERE id_evento = 1;
UPDATE evento SET status_evento = 'Realizado' WHERE id_evento = 2;
-- A Camila nao respondeu e a festa passou. Fica como recusado, sem convite.
UPDATE convidado SET status_rsvp = 'Recusado' WHERE id_convidado = 3;
UPDATE convite SET status_convite = 'Cancelado' WHERE id_convite = 3;
-- A Isabela avisou: nada de gluten para ela.
UPDATE convidado SET restricao_alimentar = 'Sem gluten' WHERE id_convidado = 9;
-- Larissa e Pedro trocaram de numero. Anotado!
UPDATE convidado SET telefone = '84982000011' WHERE id_convidado = 11;
UPDATE organizador SET telefone = '84992000002' WHERE id_organizador = 2;
-- A Casa Villa Flor fez uma reforma e agora cabe mais gente.
UPDATE local_evento SET capacidade = 90 WHERE id_local = 5;

-- Cenario 8 - Faxina final. Tchau, Jorge repetido (o primeiro continua).
-- Sai o convite antes, porque ele depende do cadastro do convidado.
DELETE FROM convite WHERE id_convite = 14;
DELETE FROM convidado WHERE id_convidado = 14;
-- E o cadastro de teste tambem vai embora. Ate nunca mais!
DELETE FROM organizador WHERE id_organizador = 6;
