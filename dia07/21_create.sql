DROP TABLE IF EXISTS relatorio_diario;

CREATE TABLE IF NOT EXISTS relatorio_diario AS

WITH tb_diario AS (
        SELECT count(DISTINCT IdTransacao) AS qtdeTransacao,
                substr(DtCriacao, 1, 10) AS dtDia         
        FROM transacoes
        GROUP BY dtDia
        ORDER BY dtDia
),
tb_acumulada AS (
        SELECT *,
                sum(qtdeTransacao) OVER (ORDER BY dtDia) AS transacaoAcumulada
        FROM tb_diario
)

SELECT * 
FROM tb_acumulada;

SELECT * FROM relatorio_diario;