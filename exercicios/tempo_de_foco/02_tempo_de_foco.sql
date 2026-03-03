-- 1. Quantos clientes tem email cadastrado?
SELECT COUNT(CASE
                WHEN flEmail = 1 THEN flEmail
            END)AS MANEIRA1
FROM clientes;

SELECT SUM(flEmail) AS MANEIRA2
FROM clientes;

SELECT COUNT(*) AS MANEIRA3
FROM clientes
WHERE flEmail = 1;


-- 2. Qual cliente juntou mais pontos positivos em 2025-05?
SELECT IdCliente,      
        sum(CASE
                WHEN QtdePontos > 0 THEN QtdePontos
            END) AS MANEIRA1        
FROM transacoes
WHERE DtCriacao >= '2025-05-01'
AND DtCriacao < '2025-06-01'
GROUP BY IdCliente
ORDER BY sum(CASE
                WHEN QtdePontos > 0 THEN QtdePontos
            END) DESC
LIMIT 1;

SELECT IdCliente,
        sum(QtdePontos) AS MANEIRA2
FROM transacoes
WHERE DtCriacao >= '2025-05-01'
AND DtCriacao < '2025-06-01'
AND QtdePontos > 0
GROUP BY IdCliente
ORDER BY sum(QtdePontos) DESC
LIMIT 1;


-- 3. Qual cliente fez mais transações em 2024?
SELECT IdCliente, count(DISTINCT IdTransacao) AS MANEIRA1
FROM transacoes
WHERE DtCriacao >= '2024-01-01'
AND DtCriacao < '2025-01-01'
GROUP BY IdCliente
ORDER BY count(IdTransacao) DESC
LIMIT 1;

SELECT IdCliente, count(DISTINCT IdTransacao) AS MANEIRA2
FROM transacoes
WHERE strftime('%Y', substr(DtCriacao, 1, 19)) = '2024'
GROUP BY IdCliente
ORDER BY count(IdTransacao) DESC
LIMIT 1;

SELECT IdCliente, count(DISTINCT IdTransacao) AS MANEIRA3
FROM transacoes
WHERE substr(DtCriacao, 1, 4) = '2024'
GROUP BY IdCliente
ORDER BY count(IdTransacao) DESC
LIMIT 1;


-- 4. Quantos produtos são de rpg?
SELECT COUNT(DescCategoriaProduto) AS MANEIRA1
FROM produtos
WHERE DescCategoriaProduto = 'rpg';

SELECT DescCategoriaProduto,
        count(*) AS MANEIRA2
FROM produtos
GROUP BY DescCategoriaProduto;


-- 5. Qual o valor médio de pontos positivos por dia?
SELECT sum(QtdePontos) AS TotalPontos,
       count(DISTINCT substr(DtCriacao, 1, 10)) AS qtdeDiasUnicos,
       sum(QtdePontos) / count(DISTINCT substr(DtCriacao, 1, 10)) AS MediaPontosPorDia
FROM transacoes
WHERE QtdePontos > 0;

SELECT substr(DtCriacao, 1, 10) AS dtDia,
       avg(QtdePontos) AS MediaPontosPorDia

FROM transacoes
WHERE QtdePontos > 0
GROUP BY 1
ORDER BY 1;


-- 6. Qual dia da semana teve mais pedidos em 2025?
SELECT strftime('%w', datetime(substr(DtCriacao, 1, 19))) AS DiasSemana,
        count(DISTINCT IdTransacao) AS QtdeTransacoes

FROM transacoes
WHERE DtCriacao >= '2025-01-01'
AND DtCriacao < '2026-01-01'
GROUP BY 1
ORDER BY 2 DESC;


-- 7. Qual o produto mais transicionado?
SELECT IdProduto,
        sum(QtdeProduto) AS QtdeTotalProduto

FROM transacao_produto
GROUP BY IdProduto
ORDER BY sum(QtdeProduto) DESC
LIMIT 1;


-- 8. Qual o produto com mais pontos transacionados?
SELECT  IdProduto, 
        sum(vlProduto * QtdeProduto) AS ValorTotalProduto

FROM transacao_produto
GROUP BY IdProduto
ORDER BY sum(vlProduto * QtdeProduto) DESC
LIMIT 1;