# salao-estetica-bd
Projeto para a disciplina 3PBD - FAETERJ


# Modelo físico - Sistema de reserva de serviços (salão de beleza e estética)

## Conteúdo
- modelo_fisico.sql: criação das 13 tabelas em MySQL 8.0.16+, com chaves primárias, estrangeiras, chave única, CHECK e índice.
- crud_cliente.sql: comandos INSERT, SELECT, UPDATE e DELETE da tabela cliente.

## Como executar
1. Abra um MySQL 8.0.16 ou superior e selecione o banco.
2. Rode o arquivo modelo_fisico.sql.
3. Confira com SHOW TABLES; (devem aparecer 13 tabelas).
4. Rode o arquivo crud_cliente.sql uma única vez. Para repetir o teste, rode o modelo_fisico.sql antes.
