-- Qual o saldo de pontos total do sistema?
SELECT sum(qtdePontos) AS SaldoTotalPontos
    
FROM transacoes;


-- Quantos pontos já foram subtraídos dos clientes?
SELECT sum(CASE
                WHEN qtdePontos < 0 THEN QtdePontos
            END) AS PontosSubtraidos

FROM transacoes;


-- Quantos clientes tem Twitch?
SELECT COUNT(CASE
                WHEN flTwitch = 1 THEN flTwitch
            END)AS TemTwitch

FROM clientes;


-- Qual a média de saldo em carteira?
SELECT avg(qtdePontos) AS mediaPontos

FROM clientes;