SELECT IdCliente,
       QtdePontos,
       QtdePontos + 10 AS QtdePontosMais10,
       QtdePontos * 2 AS QtdePontosDouble,
        
        DtCriacao,
        
        -- substr fatia strings, com extremos inclusos
        substr(DtCriacao, 1, 19) AS DtSubString,
        
        -- datetime pra transformar em data hora
        datetime(substr(DtCriacao, 1, 19)) AS DtCriacaoNova,
        
        -- strftime retorna valores de acordo com o argumento '%' passado
        strftime('%w', datetime(substr(DtCriacao, 1, 19))) AS DiaSemana

FROM clientes