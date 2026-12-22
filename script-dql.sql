-- =====================================================================
-- script-dql.sql | Investigacoes e relatorios
-- As investigacoes foram executadas apos o DDL e os INSERTs, ANTES dos
-- UPDATEs/DELETEs. Os relatorios foram executados DEPOIS do saneamento.
-- =====================================================================
USE sistema_festas;

-- INVESTIGACAO PARA SANEAMENTO (UPDATES)

-- Eventos ja ocorridos que continuam como Agendado (2 ajustes). O evento de 18/12 aguarda o fechamento da equipe.
SELECT id_evento, nome_evento, data_hora, status_evento FROM evento
WHERE data_hora < '2026-12-01' AND status_evento = 'Agendado';
-- Resultado encontrado:
-- +-----------+-----------------------------------+---------------------+---------------+
-- | id_evento | nome_evento                       | data_hora           | status_evento |
-- +-----------+-----------------------------------+---------------------+---------------+
-- |         1 | Aniversario de 30 anos da Mariana | 2026-08-15 19:00:00 | Agendado      |
-- |         2 | Casamento de Pedro e Ana          | 2026-10-10 17:00:00 | Agendado      |
-- +-----------+-----------------------------------+---------------------+---------------+

-- RSVP ainda pendente em evento ja ocorrido.
SELECT c.id_convidado, c.nome_completo, c.status_rsvp, e.data_hora FROM convidado c
INNER JOIN evento e ON e.id_evento = c.id_evento
WHERE c.status_rsvp = 'Pendente' AND e.data_hora < '2026-12-01';
-- Resultado encontrado:
-- +--------------+---------------+-------------+---------------------+
-- | id_convidado | nome_completo | status_rsvp | data_hora           |
-- +--------------+---------------+-------------+---------------------+
-- |            3 | Camila Dantas | Pendente    | 2026-08-15 19:00:00 |
-- +--------------+---------------+-------------+---------------------+

-- Convite ainda Ativo em evento ja ocorrido.
SELECT v.id_convite, v.codigo_qr, v.status_convite FROM convite v
INNER JOIN evento e ON e.id_evento = v.id_evento
WHERE v.status_convite = 'Ativo' AND e.data_hora < '2026-12-01';
-- Resultado encontrado:
-- +------------+-------------+----------------+
-- | id_convite | codigo_qr   | status_convite |
-- +------------+-------------+----------------+
-- |          3 | QR-EV1-0003 | Ativo          |
-- +------------+-------------+----------------+

-- Isabela Ramos informou restricao a gluten.
SELECT id_convidado, nome_completo, restricao_alimentar FROM convidado
WHERE nome_completo = 'Isabela Ramos';
-- Resultado encontrado:
-- +--------------+---------------+---------------------+
-- | id_convidado | nome_completo | restricao_alimentar |
-- +--------------+---------------+---------------------+
-- |            9 | Isabela Ramos | Nenhuma             |
-- +--------------+---------------+---------------------+

-- Larissa Moura trocou de telefone.
SELECT id_convidado, nome_completo, telefone FROM convidado
WHERE nome_completo = 'Larissa Moura';
-- Resultado encontrado:
-- +--------------+---------------+-------------+
-- | id_convidado | nome_completo | telefone    |
-- +--------------+---------------+-------------+
-- |           11 | Larissa Moura | 84981000011 |
-- +--------------+---------------+-------------+

-- Pedro Alves trocou de telefone.
SELECT id_organizador, nome, telefone FROM organizador
WHERE email = 'pedro@example.com';
-- Resultado encontrado:
-- +----------------+-------------+-------------+
-- | id_organizador | nome        | telefone    |
-- +----------------+-------------+-------------+
-- |              2 | Pedro Alves | 84990000002 |
-- +----------------+-------------+-------------+

-- A Casa Villa Flor foi ampliada.
SELECT id_local, nome, capacidade FROM local_evento
WHERE nome = 'Casa Villa Flor';
-- Resultado encontrado:
-- +----------+-----------------+------------+
-- | id_local | nome            | capacidade |
-- +----------+-----------------+------------+
-- |        5 | Casa Villa Flor |         80 |
-- +----------+-----------------+------------+

-- INVESTIGACAO PARA EXPURGO (DELETES)

-- Convidados duplicados no mesmo evento (mantem o mais antigo).
SELECT c.id_convidado, c.nome_completo, c.id_evento, c.status_rsvp FROM convidado c
INNER JOIN convidado o ON o.id_evento = c.id_evento AND o.nome_completo = c.nome_completo
  AND o.telefone = c.telefone AND o.id_convidado < c.id_convidado;
-- Resultado encontrado:
-- +--------------+----------------+-----------+-------------+
-- | id_convidado | nome_completo  | id_evento | status_rsvp |
-- +--------------+----------------+-----------+-------------+
-- |           14 | Jorge Medeiros |         4 | Pendente    |
-- +--------------+----------------+-----------+-------------+

-- Dependencias do duplicado: convite (filha) e check-in (neta). Excluir o convite antes do convidado.
SELECT v.id_convite, v.id_convidado, v.status_convite, p.id_entrada FROM convite v
LEFT JOIN portaria p ON p.id_convite = v.id_convite
WHERE v.id_convidado = 14;
-- Resultado encontrado:
-- +------------+--------------+----------------+------------+
-- | id_convite | id_convidado | status_convite | id_entrada |
-- +------------+--------------+----------------+------------+
-- |         14 |           14 | Cancelado      |       NULL |
-- +------------+--------------+----------------+------------+

-- Cadastro de teste esquecido e checagem de eventos vinculados (NULL = sem dependencia).
SELECT o.id_organizador, o.nome, o.email, e.id_evento FROM organizador o
LEFT JOIN evento e ON e.id_organizador = o.id_organizador
WHERE o.nome LIKE '%TESTE%';
-- Resultado encontrado:
-- +----------------+---------------+-----------------+-----------+
-- | id_organizador | nome          | email           | id_evento |
-- +----------------+---------------+-----------------+-----------+
-- |              6 | TESTE SISTEMA | teste@teste.com |      NULL |
-- +----------------+---------------+-----------------+-----------+

-- =====================================================================
-- ETAPA 3 - RELATORIOS GERENCIAIS
-- =====================================================================

-- 3.1 - Quem entrou em cada evento, em qual local e quem liberou a entrada?
SELECT e.nome_evento, c.nome_completo, v.codigo_qr, o.nome AS operador, p.data_hora_entrada
FROM portaria p
INNER JOIN convite v ON v.id_convite = p.id_convite
INNER JOIN convidado c ON c.id_convidado = v.id_convidado
INNER JOIN evento e ON e.id_evento = v.id_evento
INNER JOIN operador_portaria o ON o.id_operador = p.id_operador
ORDER BY e.data_hora DESC, p.data_hora_entrada ASC;
-- Resultado encontrado:
-- +-----------------------------------+-------------------+-------------+----------------+---------------------+
-- | nome_evento                       | nome_completo     | codigo_qr   | operador       | data_hora_entrada   |
-- +-----------------------------------+-------------------+-------------+----------------+---------------------+
-- | Confraternizacao TechNorte 2026   | Gabriela Melo     | QR-EV3-0007 | Joao Batista   | 2026-12-18 18:10:00 |
-- | Confraternizacao TechNorte 2026   | Henrique Pinto    | QR-EV3-0008 | Rafael Souza   | 2026-12-18 18:22:00 |
-- | Casamento de Pedro e Ana          | Diego Fernandes   | QR-EV2-0004 | Fernanda Rocha | 2026-10-10 16:50:00 |
-- | Casamento de Pedro e Ana          | Elisa Fernandes   | QR-EV2-0005 | Fernanda Rocha | 2026-10-10 16:51:00 |
-- | Aniversario de 30 anos da Mariana | Ana Beatriz Silva | QR-EV1-0001 | Carlos Lima    | 2026-08-15 19:05:00 |
-- | Aniversario de 30 anos da Mariana | Bruno Silva       | QR-EV1-0002 | Carlos Lima    | 2026-08-15 19:06:00 |
-- +-----------------------------------+-------------------+-------------+----------------+---------------------+

-- 3.2 - Quais convidados ainda nao tem nenhum check-in registrado?
SELECT c.nome_completo, e.nome_evento, c.status_rsvp, v.status_convite
FROM convidado c
LEFT JOIN evento e ON e.id_evento = c.id_evento
LEFT JOIN convite v ON v.id_convidado = c.id_convidado
LEFT JOIN portaria p ON p.id_convite = v.id_convite
WHERE p.id_entrada IS NULL
ORDER BY c.nome_completo;
-- Resultado encontrado:
-- +----------------+-----------------------------------+-------------+----------------+
-- | nome_completo  | nome_evento                       | status_rsvp | status_convite |
-- +----------------+-----------------------------------+-------------+----------------+
-- | Camila Dantas  | Aniversario de 30 anos da Mariana | Recusado    | Cancelado      |
-- | Fabio Gomes    | Casamento de Pedro e Ana          | Recusado    | Cancelado      |
-- | Isabela Ramos  | Confraternizacao TechNorte 2026   | Confirmado  | Ativo          |
-- | Jorge Medeiros | Formatura de Juliana              | Confirmado  | Ativo          |
-- | Larissa Moura  | Formatura de Juliana              | Pendente    | NULL           |
-- | Marcos Vieira  | Cha de bebe da Helena             | Confirmado  | Ativo          |
-- | Natalia Vieira | Cha de bebe da Helena             | Pendente    | NULL           |
-- +----------------+-----------------------------------+-------------+----------------+

-- 3.3 - Qual o comparecimento de cada evento? (inclui eventos futuros, ainda sem entradas)
SELECT e.nome_evento, t.nome AS tipo, COUNT(c.id_convidado) AS convidados,
       SUM(c.status_rsvp = 'Confirmado') AS confirmados,
       COUNT(p.id_entrada) AS presentes
FROM evento e
INNER JOIN tipo_evento t ON t.id_tipo = e.id_tipo
INNER JOIN convidado c ON c.id_evento = e.id_evento
LEFT JOIN convite v ON v.id_convidado = c.id_convidado
LEFT JOIN portaria p ON p.id_convite = v.id_convite
GROUP BY e.id_evento, e.nome_evento, t.nome
ORDER BY presentes DESC, confirmados DESC, e.nome_evento;
-- Resultado encontrado:
-- +-----------------------------------+-------------+------------+-------------+-----------+
-- | nome_evento                       | tipo        | convidados | confirmados | presentes |
-- +-----------------------------------+-------------+------------+-------------+-----------+
-- | Confraternizacao TechNorte 2026   | Corporativo |          3 |           3 |         2 |
-- | Aniversario de 30 anos da Mariana | Aniversario |          3 |           2 |         2 |
-- | Casamento de Pedro e Ana          | Casamento   |          3 |           2 |         2 |
-- | Cha de bebe da Helena             | Cha de bebe |          2 |           1 |         0 |
-- | Formatura de Juliana              | Formatura   |          2 |           1 |         0 |
-- +-----------------------------------+-------------+------------+-------------+-----------+
