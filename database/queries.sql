-- =============================================================================
-- CONSULTA 1 — INDICADORES GERAIS DO BANCO DE DADOS
-- =============================================================================
-- Descrição:
-- Apresenta um panorama quantitativo da base de dados, contabilizando o total
-- de jogadores, jogos, DLCs, distribuidoras e itens cadastrados. Fornece
-- indicadores gerais sobre o conteúdo armazenado no sistema.

SELECT
    (SELECT COUNT(*) FROM Jogador) AS total_jogadores,
    (SELECT COUNT(*) FROM Jogo) AS total_jogos,
    (SELECT COUNT(*) FROM DLC) AS total_dlcs,
    (SELECT COUNT(*) FROM Distribuidor) AS total_distribuidoras,
    (SELECT COUNT(*) FROM Item) AS total_itens;


-- =============================================================================
-- CONSULTA 2 — ESTATÍSTICAS DE PREÇOS E DESCONTOS
-- =============================================================================
-- Descrição:
-- Analisa os preços e descontos dos itens cadastrados, identificando o menor
-- e o maior preço, o preço médio, o preço médio considerando os descontos
-- aplicados e o percentual médio de desconto. Permite avaliar as condições
-- comerciais do catálogo.
--
-- COALESCE(desconto, 0) considera descontos nulos como zero nos cálculos.

SELECT
    COUNT(*) AS total_itens,
    COUNT(preco) AS itens_com_preco,
    ROUND(MIN(preco)::numeric, 2) AS menor_preco,
    ROUND(MAX(preco)::numeric, 2) AS maior_preco,
    ROUND(AVG(preco)::numeric, 2) AS preco_medio,
    ROUND(AVG(
        preco * (1 - COALESCE(desconto, 0) / 100.0)
    )::numeric, 2) AS preco_medio_com_desconto,
    ROUND(AVG(COALESCE(desconto, 0))::numeric, 2) AS desconto_medio
FROM Item;


-- =============================================================================
-- CONSULTA 3 — JOGOS, DISTRIBUIDORAS E TEMPO DE JOGO
-- =============================================================================
-- Descrição:
-- Relaciona os jogos às respectivas distribuidoras e às bibliotecas dos
-- jogadores, apresentando a quantidade de jogadores que possuem cada jogo
-- e o tempo médio dedicado a ele. Permite observar a popularidade dos jogos
-- e o nível de engajamento dos jogadores.
--
-- LEFT JOIN mantém no resultado jogos que ainda não aparecem em bibliotecas.
-- COUNT(DISTINCT ...) contabiliza jogadores distintos.

SELECT
    i.id AS jogo_id,
    i.titulo AS jogo,
    d.nomeDistribuidor AS distribuidora,
    COUNT(DISTINCT b.nick_id) AS total_jogadores,
    ROUND(AVG(b.tempojogo)::numeric, 2) AS tempo_medio_horas
FROM Jogo j
JOIN Item i
    ON i.id = j.item_id
LEFT JOIN Distribuidor d
    ON d.id = i.distribuidor_id
LEFT JOIN Biblioteca b
    ON b.item_id = j.item_id
GROUP BY
    i.id,
    i.titulo,
    d.nomeDistribuidor
ORDER BY
    total_jogadores DESC,
    i.titulo;


-- =============================================================================
-- CONSULTA 4 — DISTRIBUIÇÃO DE JOGOS POR GÊNERO
-- =============================================================================
-- Descrição:
-- Agrupa os jogos de acordo com seus gêneros, apresentando a quantidade de
-- jogos em cada categoria, além dos preços e descontos médios. Possibilita
-- identificar os gêneros predominantes e comparar suas características
-- comerciais.
--
-- A consulta considera somente jogos, excluindo DLCs.

SELECT
    i.genero,
    COUNT(j.item_id) AS total_jogos,
    ROUND(AVG(i.preco)::numeric, 2) AS preco_medio,
    ROUND(AVG(i.desconto)::numeric, 2) AS desconto_medio
FROM Jogo j
JOIN Item i
    ON i.id = j.item_id
GROUP BY
    i.genero
ORDER BY
    total_jogos DESC,
    i.genero;


-- =============================================================================
-- CONSULTA 5 — CATÁLOGO POR DISTRIBUIDORA
-- =============================================================================
-- Descrição:
-- Apresenta a quantidade de jogos associada a cada distribuidora, bem como
-- o preço e o desconto médios de seu catálogo. Permite comparar a participação
-- das distribuidoras e as características dos jogos oferecidos.
--
-- O relacionamento com Jogo garante que apenas jogos sejam contabilizados,
-- sem misturar DLCs presentes na tabela Item.

SELECT
    d.id AS distribuidora_id,
    d.nomeDistribuidor AS distribuidora,
    COUNT(j.item_id) AS total_jogos,
    ROUND(AVG(i.preco)::numeric, 2) AS preco_medio,
    ROUND(AVG(i.desconto)::numeric, 2) AS desconto_medio
FROM Distribuidor d
JOIN Item i
    ON i.distribuidor_id = d.id
JOIN Jogo j
    ON j.item_id = i.id
GROUP BY
    d.id,
    d.nomeDistribuidor
ORDER BY
    total_jogos DESC,
    d.nomeDistribuidor;


-- =============================================================================
-- CONSULTA 6 — BIBLIOTECAS E ATIVIDADE DOS JOGADORES
-- =============================================================================
-- Descrição:
-- Analisa as bibliotecas individuais dos jogadores, contabilizando a
-- quantidade total de itens, jogos e DLCs, além de somar o tempo de jogo
-- registrado. Permite identificar os jogadores mais ativos e comparar o
-- tamanho de suas bibliotecas.
--
-- LEFT JOIN mantém jogadores sem itens na biblioteca.
-- FILTER separa a contagem de jogos e DLCs.
-- COALESCE transforma a soma nula em zero.
--
-- A classificação de jogo ou DLC é verificada pelas respectivas tabelas.

SELECT
    j.id AS jogador_id,
    j.nickname,
    COUNT(b.item_id) AS total_itens_biblioteca,
    COUNT(DISTINCT b.item_id) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM Jogo jo
            WHERE jo.item_id = b.item_id
        )
    ) AS total_jogos,
    COUNT(DISTINCT b.item_id) FILTER (
        WHERE EXISTS (
            SELECT 1
            FROM DLC dlc
            WHERE dlc.item_id = b.item_id
        )
    ) AS total_dlcs,
    COALESCE(SUM(b.tempojogo), 0) AS tempo_total
FROM Jogador j
LEFT JOIN Biblioteca b
    ON b.nick_id = j.id
GROUP BY
    j.id,
    j.nickname
ORDER BY
    tempo_total DESC;


-- =============================================================================
-- CONSULTA 7 — RANKING DE JOGOS POR TEMPO DE UTILIZAÇÃO
-- =============================================================================
-- Descrição:
-- Organiza os jogos de acordo com o tempo total acumulado nas bibliotecas dos
-- jogadores. Também apresenta a quantidade de jogadores que possuem cada jogo,
-- o tempo médio de utilização e o maior tempo individual registrado. Tem como
-- objetivo identificar os jogos com maior engajamento.
--
-- LEFT JOIN inclui jogos sem registros em bibliotecas.
-- SUM, AVG e MAX calculam indicadores de utilização.

SELECT
    i.titulo AS jogo,
    COUNT(DISTINCT b.nick_id) AS total_jogadores,
    COALESCE(SUM(b.tempojogo), 0) AS horas_totais,
    ROUND(AVG(b.tempojogo)::numeric, 2) AS horas_medias,
    MAX(b.tempojogo) AS maior_tempo_individual
FROM Jogo j
JOIN Item i
    ON i.id = j.item_id
LEFT JOIN Biblioteca b
    ON b.item_id = j.item_id
GROUP BY
    i.id,
    i.titulo
ORDER BY
    horas_totais DESC,
    i.titulo;


-- =============================================================================
-- CONSULTA 8 — ATIVIDADE DAS COMUNIDADES
-- =============================================================================
-- Descrição:
-- Relaciona as comunidades aos seus respectivos jogos e às postagens
-- realizadas, apresentando a quantidade total de publicações, o número de
-- jogadores distintos participantes e a data da postagem mais recente.
-- A consulta também inclui comunidades sem publicações, permitindo identificar
-- quais espaços possuem atividade e quais ainda não registraram interações.
--
-- LEFT JOIN mantém comunidades sem postagens.
-- COUNT(p.id) retorna zero quando não há postagens.
-- COUNT(DISTINCT p.nick_id) conta jogadores participantes sem duplicidade.
-- MAX(p.datapublicacao) identifica a data mais recente; sem postagens, retorna
-- NULL.

SELECT
    c.id AS comunidade_id,
    c.nomecomunidade AS comunidade,
    i.titulo AS jogo,
    COUNT(p.id) AS total_postagens,
    COUNT(DISTINCT p.nick_id) AS jogadores_ativos,
    MAX(p.datapublicacao) AS postagem_mais_recente
FROM Comunidade c
JOIN Jogo j
    ON j.item_id = c.jogo_id
JOIN Item i
    ON i.id = j.item_id
LEFT JOIN Postagem p
    ON p.comunidade_id = c.id
GROUP BY
    c.id,
    c.nomecomunidade,
    i.titulo
ORDER BY
    total_postagens DESC,
    c.nomecomunidade;
