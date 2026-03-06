-- 1. Quais clientes mais perderam pontos por Lover?
SELECT t1.IdCliente, 
        SUM(t1.qtdePontos)

FROM transacoes AS t1
LEFT JOIN transacao_produto AS t2
ON t1.IdTransacao = t2.IdTransacao
LEFT JOIN produtos AS t3
ON t2.IdProduto = t3.IdProduto
WHERE t3.DescCategoriaProduto = 'lovers'
GROUP BY t1.IdCliente
ORDER BY SUM(t1.qtdePontos) ASC
LIMIT 5;


-- 2. Quais clientes assinaram a lista de presença no dia 25/08/2025?
SELECT t1.IdCliente,
        t1.DtCriacao,
        t3.DescNomeProduto

FROM transacoes AS t1
LEFT JOIN transacao_produto AS t2
ON t1.IdTransacao = t2.IdTransacao
LEFT JOIN produtos AS t3
ON t2.IdProduto = t3.IdProduto
WHERE t3.DescNomeProduto = 'Lista de presença'
AND substr(t1.DtCriacao, 1, 10) = '2025-08-25';


-- 3. Do início ao fim do nosso curso (2025/08/25 a 2025/08/29), quantos clientes assinaram a lista de presença?
SELECT COUNT(DISTINCT t1.IdCliente) AS QtdeClientes

FROM transacoes AS t1
LEFT JOIN transacao_produto AS t2
ON t1.IdTransacao = t2.IdTransacao
LEFT JOIN produtos AS t3
ON t2.IdProduto = t3.IdProduto
WHERE t3.DescNomeProduto = 'Lista de presença'
AND substr(t1.DtCriacao, 1, 10) >= '2025-08-25'
AND substr(t1.DtCriacao, 1, 10) <= '2025-08-29'
ORDER BY t1.DtCriacao DESC;


-- 4. Clientes mais antigos, tem mais frequência de transação?
SELECT t1.IdCliente,
        CAST(julianday('now') - julianday(substr(t1.DtCriacao, 1, 19)) AS INT) AS idadeBase,
        COUNT(t2.IdTransacao) AS QtdeTransacoes


FROM clientes AS t1
LEFT JOIN transacoes AS t2
ON t1.IdCliente = t2.IdCliente
GROUP BY t1.IdCliente, idadeBase;
-- Precisa visualizar os dados em outro lugar (excel, sheets, python) para entender a relação entre idadeBase e QtdeTransacoes


-- 9. Dos clientes que começaram SQL no primeiro dia, quantos chegaram ao 5º dia?
WITH tb_cliente_primeiro_dia AS (
    SELECT DISTINCT idCliente
    FROM transacoes
    WHERE substr(DtCriacao, 1, 10) = '2025-08-25'
),

tb_cliente_ultimo_dia AS (
    SELECT DISTINCT idCliente
    FROM transacoes
    WHERE substr(DtCriacao, 1, 10) = '2025-08-29'
),

tb_join AS (
    SELECT t1.IdCliente AS primCliente,
            t2.IdCliente AS ultCliente 
    FROM tb_cliente_primeiro_dia AS t1
    LEFT JOIN tb_cliente_ultimo_dia AS t2
    ON t1.idCliente = t2.idCliente
)

SELECT count(primCliente),
        count(ultCliente),
        1. * count(ultCliente) / count(primCliente)
FROM tb_join;


-- 11. 
-- quem participou da primeira aula
WITH tb_primeiro_dia AS (
    SELECT DISTINCT idCliente
    FROM transacoes
    WHERE substr(DtCriacao, 1, 10) = '2025-08-25'
),

-- quem participou do curso todo
tb_dias_curso AS (
    SELECT DISTINCT IdCliente, 
            substr(DtCriacao, 1, 10) AS presenteDia
    FROM transacoes
    WHERE substr(DtCriacao, 1, 10) >= '2025-08-25'
    AND substr(DtCriacao, 1, 10) <= '2025-08-29'
    ORDER BY idCliente, substr(DtCriacao, 1, 10)
),

-- contando quem participou do primeiro dia e voltou nos outros dias
tb_cliente_dias AS (
    SELECT t1.IdCliente,
            count(DISTINCT t2.presenteDia) AS QtdeDiasPresente

    FROM tb_primeiro_dia AS t1
    LEFT JOIN tb_dias_curso AS t2
    ON t1.IdCliente = t2.IdCliente
    GROUP BY t1.IdCliente
)

-- calculando a média
SELECT avg(QtdeDiasPresente) 
FROM tb_cliente_dias;