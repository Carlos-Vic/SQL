WITH tb_sumario_dias AS (
    SELECT substr(DtCriacao, 1, 10) AS DtDia,
            count(DISTINCT IdTransacao) as qtdeTransacao
    FROM transacoes
    WHERE DtCriacao >= '2025-08-25'
    AND DtCriacao < '2025-08-30'
    GROUP BY DtDia
)

SELECT *,
        sum(qtdeTransacao) OVER (ORDER BY DtDia) AS qtdeTransacaoAcumulada
 FROM tb_sumario_dias