-- 1. Lista de transações com apenas 1 ponto;
SELECT IdTransacao, QtdePontos
FROM transacoes
WHERE QtdePontos = 1;


-- 2. Lista de pedidos realizados no fim de semana;
SELECT IdTransacao, DtCriacao,
        strftime('%w', datetime(substr(DtCriacao, 1, 19))) AS DiaSemana
FROM transacoes
WHERE strftime('%w', datetime(substr(DtCriacao, 1, 19))) IN ('0', '6'); -- 0 é domingo e 6 é sábado
-- Usando o alias criado, nem todo banco de dados aceita
-- WHERE DiaSemana IN ('0', '6'); -- 0 é domingo e 6 é sábado


-- 3. Lista de clientes com 0 (zero) pontos;
SELECT IdCliente, QtdePontos
FROM clientes
WHERE QtdePontos = 0;


-- 4. Lista de clientes com 100 a 200 pontos (inclusive ambos);
SELECT IdCliente, QtdePontos
FROM clientes
WHERE QtdePontos >= 100 AND QtdePontos <= 200;
-- Outra maneira de fazer, usando between que inclui ambos extremos
-- WHERE QtdePontos BETWEEN 100 AND 200


-- 5. Lista de produtos com nome que começa com “Venda de”;
SELECT *
FROM produtos
WHERE DescNomeProduto LIKE 'Venda de%';


-- 6. Lista de produtos com nome que termina com “Lover”;
SELECT *
FROM produtos
WHERE DescNomeProduto LIKE '%lover';


-- 7. Lista de produtos que são “chapéu”;
SELECT *
FROM produtos
WHERE DescNomeProduto LIKE '%Chapéu%';


-- 8. Lista de transações com o produto “Resgatar Ponei”;
SELECT *
FROM transacao_produto
WHERE IdProduto = 15;

-- 9. Listar todas as transações adicionando uma coluna nova sinalizando “alto”, “médio” e “baixo” para o valor dos pontos [<10 ; <500; >=500]
SELECT *,
CASE
        WHEN QtdePontos < 10 THEN 'baixo'
        WHEN QtdePontos < 500 THEN 'médio'
        ELSE 'alto'
END AS CategoriaPontos

FROM transacoes
ORDER BY QtdePontos DESC;