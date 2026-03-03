-- Qual categoria tem mais produtos vendidos?
SELECT t2.DescCategoriaProduto,
        count(DISTINCT t1.IdTransacao)
FROM transacao_produto AS t1
LEFT JOIN produtos AS t2
ON t1.IdProduto = t2.IdProduto
GROUP BY t2.DescCategoriaProduto
ORDER BY count(DISTINCT t1.IdTransacao) DESC;


-- Em 2024, quantas transações de Lovers tivemos?
SELECT  t3.DescCategoriaProduto,
        count(DISTINCT t1.IdTransacao)
FROM transacoes AS t1
LEFT JOIN transacao_produto AS t2
ON t1.IdTransacao = t2.IdTransacao
LEFT JOIN produtos as T3
ON t2.IdProduto = t3.IdProduto
WHERE t1.DtCriacao >= '2024-01-01' AND t1.DtCriacao < '2025-01-01'
GROUP BY t3.DescCategoriaProduto;



-- Qual mês tivemos mais lista de presença assinada?
SELECT substr(t1.DtCriacao, 1, 7) AS AnoMes,
        count(DISTINCT t1.IdTransacao) AS QtdeTransacoes
FROM transacoes AS t1
LEFT JOIN transacao_produto AS t2
ON t1.IdTransacao = t2.IdTransacao
LEFT JOIN produtos as t3
ON t2.IdProduto = t3.IdProduto
WHERE t3.DescNomeProduto = 'Lista de presença'
GROUP BY substr(t1.DtCriacao, 1, 7)
ORDER BY count(DISTINCT t1.IdTransacao) DESC;