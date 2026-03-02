SELECT round(avg(qtdePontos), 2) AS medicaCarteira,
        1. * sum(qtdePontos) / count(QtdePontos) AS mediaCarteiraRoots,
        min(QtdePontos) AS minCarteira,
        max(QtdePontos) AS maxCarteira,
        sum(flTwitch),
        sum(flEmail)

FROM clientes