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


-- 5. Quantidade de transações acumuladas ao longo do tempo? Que dia atingiu 100000 transações?
WITH tb_transacoes AS (
        SELECT count(DISTINCT IdTransacao) AS qtdeTransacao,
                substr(DtCriacao, 1, 10) AS dtDia         
        FROM transacoes
        GROUP BY dtDia
),
tb_acumulada AS (
        SELECT *,
                sum(qtdeTransacao) OVER (ORDER BY dtDia) AS transacaoAcumulada
        FROM tb_transacoes
)

SELECT * 
FROM tb_acumulada
WHERE transacaoAcumulada > 100000
LIMIT 1;


-- 6. Quantidade de usuários cadastrados (absoluto e acumulado) ao longo do tempo?
WITH tb_clientes AS (
        SELECT count(DISTINCT idCliente) AS qtdeClientes,
                substr(DtCriacao, 1, 10) AS DtDia
        FROM clientes
        GROUP BY DtDia
        ORDER BY DtDia
)

SELECT *,
        sum(qtdeClientes) OVER (ORDER BY DtDia) AS qtdeClientesAcumulada
FROM tb_clientes;


-- 7. Qual dia da semana mais ativo de cada usuário?
WITH tb_dias_semana AS (
        SELECT DISTINCT IdCliente,
                count(DISTINCT IdTransacao) AS qtdeTransacao,
                strftime('%w',datetime(substr(DtCriacao, 1, 19))) AS DiaSemana
        FROM transacoes
        GROUP BY IdCliente, DiaSemana      
),
tb_rn AS (
        SELECT *,
                row_number() OVER (PARTITION BY IdCliente ORDER BY qtdeTransacao DESC) AS rn
        FROM tb_dias_semana
)
SELECT idCliente,
        qtdeTransacao,
        CASE
                WHEN DiaSemana = '0' THEN 'Domingo'
                WHEN DiaSemana = '1' THEN 'Segunda'
                WHEN DiaSemana = '2' THEN 'Terça'
                WHEN DiaSemana = '3' THEN 'Quarta'
                WHEN DiaSemana = '4' THEN 'Quinta'
                WHEN DiaSemana = '5' THEN 'Sexta'
                WHEN DiaSemana = '6' THEN 'Sábado'
        END AS DescDiaSemana
FROM tb_rn
WHERE rn = 1;


-- 8. Qual o saldo de pontos acumulados de cada usuário?
WITH tb_pontos AS (
        SELECT IdCliente,
                substr(DtCriacao, 1, 10) AS DtDia,
                sum(qtdePontos) AS totalPontos
        FROM transacoes
        GROUP BY idCliente, DtDia
)
SELECT *,
        sum(totalPontos) OVER (PARTITION BY idCliente ORDER BY DtDia) AS pontosAcumulados,
        ROW_NUMBER() OVER (PARTITION BY idCliente ORDER BY DtDia) AS rn
FROM tb_pontos;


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


-- 10. Como foi a curva de Churn do Curso de SQL?
WITH tb_clientes_d1 AS(
        SELECT DISTINCT idCliente
        FROM transacoes
        WHERE DtCriacao >= '2025-08-25'
        AND DtCriacao < '2025-08-26'
)

SELECT  substr(t2.DtCriacao, 1, 10) AS DtDia,
        count(DISTINCT t1.IdCliente) AS QtdeClientes,
        1. * count(DISTINCT t1.IdCliente) / (SELECT count(*) FROM tb_clientes_d1) AS pctRetencao,
        1 - (1. * count(DISTINCT t1.IdCliente) / (SELECT count(*) FROM tb_clientes_d1)) AS pctChurn

FROM tb_clientes_d1 AS t1
LEFT JOIN transacoes AS t2
ON t1.IdCliente = t2.IdCliente
WHERE t2.DtCriacao >= '2025-08-25'
AND t2.DtCriacao < '2025-08-30'
GROUP BY DtDia;


-- 11. Quem iniciou o curso no primeiro dia, em média assistiu quantas aulas?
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


--12. Dentre os clientes de janeiro/2025, quantos assistiram o curso de SQL?
WITH tb_clientes_janeiro AS(
        SELECT DISTINCT IdCliente AS clientesJaneiro
        FROM transacoes
        WHERE DtCriacao >= '2025-01-01'
        AND DtCriacao < '2025-02-01'
),

tb_dias_curso AS(
        SELECT DISTINCT IdCliente AS clientesCurso
        FROM transacoes
        WHERE DtCriacao >= '2025-08-25'
        AND DtCriacao < '2025-08-30'
)

SELECT count(t1.clientesJaneiro) AS qtdeClientesJaneiro,
        count(t2.clientesCurso) AS qtdeClientesCurso
FROM tb_clientes_janeiro AS t1
LEFT JOIN tb_dias_curso AS t2
ON t1.clientesJaneiro = t2.clientesCurso;


-- 13. Qual o dia com maior engajamento de cada aluno que iniciou o curso no dia 01?
WITH tb_alunos_dia01 AS (
        SELECT DISTINCT IdCliente
        FROM transacoes
        WHERE substr(DtCriacao, 1, 10) = '2025-08-25'
),
tb_dia_cliente AS (
        SELECT t1.IdCliente,
                substr(t2.DtCriacao, 1, 10) AS DtDia,
                count(*) AS qtdInteracoes
        FROM tb_alunos_dia01 AS t1
        LEFT JOIN transacoes AS t2
        ON t1.IdCliente = t2.IdCliente
        AND t2.DtCriacao >= '2025-08-25'
        AND t2.DtCriacao < '2025-08-30'
        GROUP BY t1.IdCliente, DtDia
        ORDER BY t1.IdCliente, DtDia
),
tb_rn AS (
        SELECT *,
                row_number() OVER (PARTITION BY IdCliente ORDER BY qtdInteracoes DESC, DtDia) AS rn
        FROM tb_dia_cliente
)

SELECT *
FROM tb_rn
WHERE rn = 1;