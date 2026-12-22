-- =====================================================================
-- script-dql.sql | Investigacoes e relatorios
--
-- Primeiro a gente faz o papel de detetive e procura o que esta errado
-- (logo depois do DDL e dos INSERTs, ANTES dos UPDATEs/DELETEs).
-- Os relatorios, la no final, foram rodados DEPOIS da faxina.
-- =====================================================================
USE sistema_festas;

-- INVESTIGACAO 1: o que precisa ser corrigido? (UPDATES)

-- Tem festa que ja acabou e ninguem avisou o sistema? Vamos cacar.
-- (A de 18/12 fica de fora: a equipe ainda vai fechar.)
SELECT id_evento, nome_evento, data_hora, status_evento FROM evento
WHERE data_hora < '2026-12-01' AND status_evento = 'Agendado';
-- Resultado encontrado:
-- +-----------+-----------------------------------+---------------------+---------------+
-- | id_evento | nome_evento                       | data_hora           | status_evento |
-- +-----------+-----------------------------------+---------------------+---------------+
-- |         1 | Aniversario de 30 anos da Mariana | 2026-08-15 19:00:00 | Agendado      |
-- |         2 | Casamento de Pedro e Ana          | 2026-10-10 17:00:00 | Agendado      |
-- +-----------+-----------------------------------+---------------------+---------------+

-- Quem deixou a gente no vacuo numa festa que ja passou?
SELECT c.id_convidado, c.nome_completo, c.status_rsvp, e.data_hora FROM convidado c
INNER JOIN evento e ON e.id_evento = c.id_evento
WHERE c.status_rsvp = 'Pendente' AND e.data_hora < '2026-12-01';
-- Resultado encontrado:
-- +--------------+---------------+-------------+---------------------+
-- | id_convidado | nome_completo | status_rsvp | data_hora           |
-- +--------------+---------------+-------------+---------------------+
-- |            3 | Camila Dantas | Pendente    | 2026-08-15 19:00:00 |
-- +--------------+---------------+-------------+---------------------+

-- Sobrou convite 'Ativo' de festa antiga? Isso e porta aberta, melhor fechar.
SELECT v.id_convite, v.codigo_qr, v.status_convite FROM convite v
INNER JOIN evento e ON e.id_evento = v.id_evento
WHERE v.status_convite = 'Ativo' AND e.data_hora < '2026-12-01';
-- Resultado encontrado:
-- +------------+-------------+----------------+
-- | id_convite | codigo_qr   | status_convite |
-- +------------+-------------+----------------+
-- |          3 | QR-EV1-0003 | Ativo          |
-- +------------+-------------+----------------+

-- A Isabela falou do gluten. Sera que o cadastro dela ja sabe disso?
SELECT id_convidado, nome_completo, restricao_alimentar FROM convidado
WHERE nome_completo = 'Isabela Ramos';
-- Resultado encontrado:
-- +--------------+---------------+---------------------+
-- | id_convidado | nome_completo | restricao_alimentar |
-- +--------------+---------------+---------------------+
-- |            9 | Isabela Ramos | Nenhuma             |
-- +--------------+---------------+---------------------+

-- Larissa de numero novo. Antes de trocar, espiamos o antigo.
SELECT id_convidado, nome_completo, telefone FROM convidado
WHERE nome_completo = 'Larissa Moura';
-- Resultado encontrado:
-- +--------------+---------------+-------------+
-- | id_convidado | nome_completo | telefone    |
-- +--------------+---------------+-------------+
-- |           11 | Larissa Moura | 84981000011 |
-- +--------------+---------------+-------------+

-- O Pedro tambem trocou de numero. Procuramos pelo e-mail, que nao repete.
SELECT id_organizador, nome, telefone FROM organizador
WHERE email = 'pedro@example.com';
-- Resultado encontrado:
-- +----------------+-------------+-------------+
-- | id_organizador | nome        | telefone    |
-- +----------------+-------------+-------------+
-- |              2 | Pedro Alves | 84990000002 |
-- +----------------+-------------+-------------+

-- A Casa Villa Flor cresceu! Quanto o sistema acha que cabe la?
SELECT id_local, nome, capacidade FROM local_evento
WHERE nome = 'Casa Villa Flor';
-- Resultado encontrado:
-- +----------+-----------------+------------+
-- | id_local | nome            | capacidade |
-- +----------+-----------------+------------+
-- |        5 | Casa Villa Flor |         80 |
-- +----------+-----------------+------------+

-- INVESTIGACAO 2: o que precisa ser apagado? (DELETES)

-- Tem convidado em dobro na mesma festa? Mostramos so a copia.
-- (o <=> compara telefones mesmo quando os dois estao vazios)
SELECT c.id_convidado, c.nome_completo, c.id_evento, c.status_rsvp FROM convidado c
INNER JOIN convidado o ON o.id_evento = c.id_evento AND o.nome_completo = c.nome_completo
  AND o.telefone <=> c.telefone AND o.id_convidado < c.id_convidado;
-- Resultado encontrado:
-- +--------------+----------------+-----------+-------------+
-- | id_convidado | nome_completo  | id_evento | status_rsvp |
-- +--------------+----------------+-----------+-------------+
-- |           14 | Jorge Medeiros |         4 | Pendente    |
-- +--------------+----------------+-----------+-------------+

-- Antes de apagar, olhamos o que esta pendurado no duplicado:
-- tem convite? Chegou a entrar na festa?
SELECT v.id_convite, v.id_convidado, v.status_convite, p.id_entrada FROM convite v
LEFT JOIN portaria p ON p.id_convite = v.id_convite
WHERE v.id_convidado = 14;
-- Resultado encontrado:
-- +------------+--------------+----------------+------------+
-- | id_convite | id_convidado | status_convite | id_entrada |
-- +------------+--------------+----------------+------------+
-- |         14 |           14 | Cancelado      |       NULL |
-- +------------+--------------+----------------+------------+

-- Cade o cadastro de teste? Se nao tiver festa (NULL), pode apagar sem medo.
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
-- Com a casa arrumada, respondemos as perguntas de quem gerencia.
-- =====================================================================

-- 3.1 - Quem entrou em cada festa, onde foi, a que horas e quem abriu a porta?
SELECT e.nome_evento, l.nome AS local_festa, c.nome_completo, v.codigo_qr, o.nome AS operador, p.data_hora_entrada
FROM portaria p
INNER JOIN convite v ON v.id_convite = p.id_convite
INNER JOIN convidado c ON c.id_convidado = v.id_convidado
INNER JOIN evento e ON e.id_evento = v.id_evento
INNER JOIN local_evento l ON l.id_local = e.id_local
INNER JOIN operador_portaria o ON o.id_operador = p.id_operador
ORDER BY e.data_hora DESC, p.data_hora_entrada ASC;
-- Resultado encontrado:
-- +-----------------------------------+----------------------------+-------------------+-------------+----------------+---------------------+
-- | nome_evento                       | local_festa                | nome_completo     | codigo_qr   | operador       | data_hora_entrada   |
-- +-----------------------------------+----------------------------+-------------------+-------------+----------------+---------------------+
-- | Confraternizacao TechNorte 2026   | Centro Empresarial Potengi | Gabriela Melo     | QR-EV3-0007 | Joao Batista   | 2026-12-18 18:10:00 |
-- | Confraternizacao TechNorte 2026   | Centro Empresarial Potengi | Henrique Pinto    | QR-EV3-0008 | Rafael Souza   | 2026-12-18 18:22:00 |
-- | Casamento de Pedro e Ana          | Buffet Mar Azul            | Diego Fernandes   | QR-EV2-0004 | Fernanda Rocha | 2026-10-10 16:50:00 |
-- | Casamento de Pedro e Ana          | Buffet Mar Azul            | Elisa Fernandes   | QR-EV2-0005 | Fernanda Rocha | 2026-10-10 16:51:00 |
-- | Aniversario de 30 anos da Mariana | Espaco Jardim              | Ana Beatriz Silva | QR-EV1-0001 | Carlos Lima    | 2026-08-15 19:05:00 |
-- | Aniversario de 30 anos da Mariana | Espaco Jardim              | Bruno Silva       | QR-EV1-0002 | Carlos Lima    | 2026-08-15 19:06:00 |
-- +-----------------------------------+----------------------------+-------------------+-------------+----------------+---------------------+

-- 3.2 - Quem esta na lista, mas ainda nao deu as caras na portaria?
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

-- 3.3 - E ai, a festa bombou? Quem foi chamado, quem prometeu e quem apareceu.
-- Festa sem convidado ou que ainda nao rolou tambem aparece, com zero.
SELECT e.nome_evento, t.nome AS tipo, COUNT(c.id_convidado) AS convidados,
       COALESCE(SUM(c.status_rsvp = 'Confirmado'), 0) AS confirmados,
       COUNT(p.id_entrada) AS presentes
FROM evento e
INNER JOIN tipo_evento t ON t.id_tipo = e.id_tipo
LEFT JOIN convidado c ON c.id_evento = e.id_evento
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
