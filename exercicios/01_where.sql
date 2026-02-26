-- Selecione todos os clientes com email cadastrado
SELECT *

FROM clientes

WHERE flEmail = 1;

-- Selecione todas transações de 50 pontos (exatos)

SELECT *

FROM transacoes

WHERE QtdePontos = 50;

-- Selecione todos clientes com mais de 500 pontos

SELECT *

FROM clientes

WHERE QtdePontos > 500;

-- Selecione todos os produtos com a descrição iniciando com "Espada"

SELECT *

FROM produtos

-- Maneira 1:
-- WHERE DescNomeProduto = 'Espada Longa' OR
-- DescNomeProduto = 'Espada Curta' OR
-- DescNomeProduto = 'Espada Bastarda' OR
-- .....

-- Maneira 2:    
-- WHERE DescNomeProduto IN ('Espada Longa', 'Espada Curta', 'Espada Bastarda', ...);

WHERE DescNomeProduto LIKE 'Espada%';