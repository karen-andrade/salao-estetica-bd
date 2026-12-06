-- INSERT

INSERT INTO cliente (nome, cpf, email, telefone)
VALUES ('Ana Souza', '11111111111', 'ana@email.com', '11980000001');

INSERT INTO cliente (nome, cpf, email, telefone) VALUES
    ('Bia Lima',   '22222222222', 'BIA@EMAIL.COM',    '11980000002'),
    ('Carla Dias', '33333333333', 'carla@email.com',  '11980000003'),
    ('Diana Reis', '44444444444', 'diana@email.com',  '11980000004');

INSERT INTO cliente (nome, cpf)
VALUES ('Elisa Nunes', '55555555555');

INSERT INTO reserva (id_cliente, canal, data_atendimento, valor_total)
VALUES (1, 'site', '2026-12-10', 80.00);


-- SELECT

SELECT id_cliente, nome, cpf, email, telefone
FROM cliente;

SELECT id_cliente, nome, cpf, email, telefone
FROM cliente
WHERE id_cliente = 1;

SELECT id_cliente, nome, email
FROM cliente
WHERE nome LIKE 'C%';

SELECT id_cliente, nome, email
FROM cliente
WHERE id_cliente BETWEEN 2 AND 4;

SELECT id_cliente, nome, email
FROM cliente
WHERE email IS NULL;

SELECT id_cliente, nome
FROM cliente
ORDER BY nome DESC
LIMIT 3;

SELECT COUNT(*) AS total_clientes
FROM cliente;

SELECT c.nome AS cliente, r.id_reserva, r.canal, r.data_atendimento, r.valor_total, r.status
FROM cliente c
JOIN reserva r ON r.id_cliente = c.id_cliente
ORDER BY c.nome;

SELECT c.nome AS cliente, COUNT(r.id_reserva) AS qtd_reservas
FROM cliente c
LEFT JOIN reserva r ON r.id_cliente = c.id_cliente
GROUP BY c.id_cliente, c.nome
ORDER BY qtd_reservas DESC, c.nome;


-- UPDATE

UPDATE cliente
SET telefone = '11999990000'
WHERE id_cliente = 2;

UPDATE cliente
SET nome = 'Bia Lima Santos', email = 'bia.santos@email.com'
WHERE id_cliente = 2;

UPDATE cliente
SET email = LOWER(email)
WHERE email IS NOT NULL;

SELECT id_cliente, nome, email, telefone
FROM cliente
ORDER BY id_cliente;


-- DELETE

DELETE FROM cliente
WHERE id_cliente = 4;

DELETE FROM cliente
WHERE email IS NULL
  AND id_cliente NOT IN (SELECT id_cliente FROM reserva);

SELECT id_cliente, nome
FROM cliente
ORDER BY id_cliente;


-- TRANSACAO (ROLLBACK desfaz, COMMIT confirma)

START TRANSACTION;

INSERT INTO cliente (nome, cpf)
VALUES ('Fernanda Rocha', '66666666666');

UPDATE cliente
SET email = 'fernanda@email.com'
WHERE cpf = '66666666666';

SELECT id_cliente, nome, email
FROM cliente
WHERE cpf = '66666666666';

ROLLBACK;

SELECT COUNT(*) AS fernanda_existe
FROM cliente
WHERE cpf = '66666666666';

START TRANSACTION;

INSERT INTO cliente (nome, cpf, email)
VALUES ('Fernanda Rocha', '66666666666', 'fernanda@email.com');

COMMIT;

SELECT id_cliente, nome, email
FROM cliente
WHERE cpf = '66666666666';


-- PREPARED STATEMENTS

PREPARE stmt_insert FROM
    'INSERT INTO cliente (nome, cpf, email, telefone) VALUES (?, ?, ?, ?)';
SET @nome = 'Gabi Alves', @cpf = '77777777777', @email = 'gabi@email.com', @tel = '11980000007';
EXECUTE stmt_insert USING @nome, @cpf, @email, @tel;
DEALLOCATE PREPARE stmt_insert;

PREPARE stmt_select FROM
    'SELECT id_cliente, nome, cpf, email FROM cliente WHERE cpf = ?';
SET @cpf = '77777777777';
EXECUTE stmt_select USING @cpf;
DEALLOCATE PREPARE stmt_select;

PREPARE stmt_update FROM
    'UPDATE cliente SET telefone = ? WHERE cpf = ?';
SET @tel = '11977770000', @cpf = '77777777777';
EXECUTE stmt_update USING @tel, @cpf;
DEALLOCATE PREPARE stmt_update;

PREPARE stmt_delete FROM
    'DELETE FROM cliente WHERE cpf = ?';
SET @cpf = '77777777777';
EXECUTE stmt_delete USING @cpf;
DEALLOCATE PREPARE stmt_delete;
