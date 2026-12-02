// =============================================================================
// Consultas da Parte 1 reescritas como aggregation pipelines (MongoDB)
// Requer MongoDB 4.4+ (usa $isNumber; $round exige 4.2+). 
// =============================================================================

const consultas = [];
function consulta(n, titulo, colecao, pipeline) {
  consultas.push({ n, titulo, colecao, pipeline });
}

// ---- CONSULTA 1 - INDICADORES GERAIS DO BANCO DE DADOS ----
// Panorama quantitativo: total de jogadores, jogos, DLCs, distribuidoras e itens.
// Os subselects COUNT(*) viram um $group em itens (contando por tipo) mais dois $lookup com sub-pipeline $count para as coleções jogadores e distribuidores.
consulta(1, "Indicadores gerais do banco de dados", "itens", [
  { $group: {
      _id: null,
      total_itens: { $sum: 1 },
      total_jogos: { $sum: { $cond: [{ $eq: ["$tipo", "jogo"] }, 1, 0] } },
      total_dlcs:  { $sum: { $cond: [{ $eq: ["$tipo", "dlc"] }, 1, 0] } }
  } },
  { $lookup: { from: "jogadores", pipeline: [{ $count: "n" }], as: "jog" } },
  { $lookup: { from: "distribuidores", pipeline: [{ $count: "n" }], as: "dist" } },
  { $project: {
      _id: 0,
      total_jogadores: { $ifNull: [{ $arrayElemAt: ["$jog.n", 0] }, 0] },
      total_jogos: 1,
      total_dlcs: 1,
      total_distribuidoras: { $ifNull: [{ $arrayElemAt: ["$dist.n", 0] }, 0] },
      total_itens: 1
  } }
]);

// ---- CONSULTA 2 - ESTATÍSTICAS DE PREÇOS E DESCONTOS ----
// Menor e maior preço, preço médio, preço médio com desconto e desconto médio de todos os itens.
// COUNT(preco) vira $isNumber (ignora nulos/ausentes); COALESCE(desconto, 0) vira $ifNull. $min, $max e $avg já ignoram valores nulos, como no SQL.
consulta(2, "Estatísticas de preços e descontos", "itens", [
  { $group: {
      _id: null,
      total_itens: { $sum: 1 },
      itens_com_preco: { $sum: { $cond: [{ $isNumber: "$preco" }, 1, 0] } },
      menor_preco: { $min: "$preco" },
      maior_preco: { $max: "$preco" },
      preco_medio: { $avg: "$preco" },
      preco_medio_com_desconto: { $avg: { $multiply: [
        "$preco",
        { $subtract: [1, { $divide: [{ $ifNull: ["$desconto", 0] }, 100] }] }
      ] } },
      desconto_medio: { $avg: { $ifNull: ["$desconto", 0] } }
  } },
  { $project: {
      _id: 0,
      total_itens: 1,
      itens_com_preco: 1,
      menor_preco: { $round: ["$menor_preco", 2] },
      maior_preco: { $round: ["$maior_preco", 2] },
      preco_medio: { $round: ["$preco_medio", 2] },
      preco_medio_com_desconto: { $round: ["$preco_medio_com_desconto", 2] },
      desconto_medio: { $round: ["$desconto_medio", 2] }
  } }
]);

// ---- CONSULTA 3 - JOGOS, DISTRIBUIDORAS E TEMPO DE JOGO ----
// Para cada jogo: distribuidora, quantidade de jogadores que o possuem e tempo médio de jogo. Jogos que ninguém possui continuam no resultado (LEFT JOIN).
// Parte-se de itens (tipo = jogo) para preservar o LEFT JOIN. A biblioteca está embutida em jogadores, então o segundo $lookup usa sub-pipeline com $unwind para achar os donos do jogo.
consulta(3, "Jogos, distribuidoras e tempo de jogo", "itens", [
  { $match: { tipo: "jogo" } },
  { $lookup: { from: "distribuidores", localField: "distribuidor_id",
               foreignField: "_id", as: "dist" } },
  { $lookup: {
      from: "jogadores",
      let: { itemId: "$_id" },
      pipeline: [
        { $unwind: "$biblioteca" },
        { $match: { $expr: { $eq: ["$biblioteca.item_id", "$$itemId"] } } },
        { $project: { _id: 1, tempoJogo: "$biblioteca.tempoJogo" } }
      ],
      as: "donos"
  } },
  { $project: {
      _id: 0,
      jogo_id: "$_id",
      jogo: "$titulo",
      distribuidora: { $arrayElemAt: ["$dist.nomeDistribuidor", 0] },
      total_jogadores: { $size: { $setUnion: ["$donos._id", []] } },
      tempo_medio_horas: { $round: [{ $avg: "$donos.tempoJogo" }, 2] }
  } },
  { $sort: { total_jogadores: -1, jogo: 1 } }
]);

// ---- CONSULTA 4 - DISTRIBUIÇÃO DE JOGOS POR GÊNERO ----
// Quantidade de jogos por gênero, com preço médio e desconto médio. DLCs não entram.
// O JOIN com Jogo vira o filtro tipo = "jogo"; o GROUP BY vira $group.
consulta(4, "Distribuição de jogos por gênero", "itens", [
  { $match: { tipo: "jogo" } },
  { $group: {
      _id: "$genero",
      total_jogos: { $sum: 1 },
      preco_medio: { $avg: "$preco" },
      desconto_medio: { $avg: "$desconto" }
  } },
  { $project: {
      _id: 0,
      genero: "$_id",
      total_jogos: 1,
      preco_medio: { $round: ["$preco_medio", 2] },
      desconto_medio: { $round: ["$desconto_medio", 2] }
  } },
  { $sort: { total_jogos: -1, genero: 1 } }
]);

// ---- CONSULTA 5 - CATÁLOGO POR DISTRIBUIDORA ----
// Quantidade de jogos, preço médio e desconto médio por distribuidora (somente jogos).
// $match exige distribuidor_id não nulo e tipo = "jogo"; depois do $group, o $lookup + $unwind reproduz o JOIN interno com Distribuidor.
consulta(5, "Catálogo por distribuidora", "itens", [
  { $match: { tipo: "jogo", distribuidor_id: { $ne: null } } },
  { $group: {
      _id: "$distribuidor_id",
      total_jogos: { $sum: 1 },
      preco_medio: { $avg: "$preco" },
      desconto_medio: { $avg: "$desconto" }
  } },
  { $lookup: { from: "distribuidores", localField: "_id",
               foreignField: "_id", as: "d" } },
  { $unwind: "$d" },
  { $project: {
      _id: 0,
      distribuidora_id: "$_id",
      distribuidora: "$d.nomeDistribuidor",
      total_jogos: 1,
      preco_medio: { $round: ["$preco_medio", 2] },
      desconto_medio: { $round: ["$desconto_medio", 2] }
  } },
  { $sort: { total_jogos: -1, distribuidora: 1 } }
]);

// ---- CONSULTA 6 - BIBLIOTECAS E ATIVIDADE DOS JOGADORES ----
// Por jogador: total de itens na biblioteca, quantos são jogos, quantos são DLCs e o tempo total de jogo. Jogadores sem biblioteca aparecem com zeros.
// Como a biblioteca está embutida, o total de itens é $size e o tempo total é $sum sobre o array. O $lookup com localField em array descobre o tipo (jogo/dlc) de cada item; $filter faz o papel do FILTER do SQL.
consulta(6, "Bibliotecas e atividade dos jogadores", "jogadores", [
  { $lookup: { from: "itens", localField: "biblioteca.item_id",
               foreignField: "_id", as: "itens_bib" } },
  { $project: {
      _id: 0,
      jogador_id: "$_id",
      nickname: 1,
      total_itens_biblioteca: { $size: "$biblioteca" },
      total_jogos: { $size: { $filter: { input: "$itens_bib", as: "i",
                      cond: { $eq: ["$$i.tipo", "jogo"] } } } },
      total_dlcs: { $size: { $filter: { input: "$itens_bib", as: "i",
                      cond: { $eq: ["$$i.tipo", "dlc"] } } } },
      tempo_total: { $sum: "$biblioteca.tempoJogo" }
  } },
  { $sort: { tempo_total: -1, nickname: 1 } }
]);

// ---- CONSULTA 7 - RANKING DE JOGOS POR TEMPO DE UTILIZAÇÃO ----
// Para cada jogo: jogadores, horas totais, horas médias e maior tempo individual, ordenados por horas totais. Jogos sem registros em bibliotecas aparecem com zero horas.
// Mesma estratégia da consulta 3 (partir de itens e buscar os donos em jogadores); SUM, AVG e MAX viram $sum, $avg e $max sobre o array "donos".
consulta(7, "Ranking de jogos por tempo de utilização", "itens", [
  { $match: { tipo: "jogo" } },
  { $lookup: {
      from: "jogadores",
      let: { itemId: "$_id" },
      pipeline: [
        { $unwind: "$biblioteca" },
        { $match: { $expr: { $eq: ["$biblioteca.item_id", "$$itemId"] } } },
        { $project: { _id: 1, tempoJogo: "$biblioteca.tempoJogo" } }
      ],
      as: "donos"
  } },
  { $project: {
      _id: 0,
      jogo: "$titulo",
      total_jogadores: { $size: { $setUnion: ["$donos._id", []] } },
      horas_totais: { $sum: "$donos.tempoJogo" },
      horas_medias: { $round: [{ $avg: "$donos.tempoJogo" }, 2] },
      maior_tempo_individual: { $max: "$donos.tempoJogo" }
  } },
  { $sort: { horas_totais: -1, jogo: 1 } }
]);

// ---- CONSULTA 8 - ATIVIDADE DAS COMUNIDADES ----
// Por comunidade: jogo associado, total de postagens, jogadores distintos que postaram e data da postagem mais recente. Comunidades sem postagens continuam no resultado.
// O LEFT JOIN com Postagem vira $lookup (que mantém comunidades sem postagens, com array vazio). COUNT(DISTINCT nick_id) vira $setUnion + $size; MAX(data) vira $max.
consulta(8, "Atividade das comunidades", "comunidades", [
  { $lookup: { from: "itens", localField: "jogo_id", foreignField: "_id", as: "jogo" } },
  { $unwind: "$jogo" },
  { $match: { "jogo.tipo": "jogo" } },
  { $lookup: { from: "postagens", localField: "_id",
               foreignField: "comunidade_id", as: "posts" } },
  { $project: {
      _id: 0,
      comunidade_id: "$_id",
      comunidade: "$nomeComunidade",
      jogo: "$jogo.titulo",
      total_postagens: { $size: "$posts" },
      jogadores_ativos: { $size: { $setUnion: ["$posts.nick_id", []] } },
      postagem_mais_recente: { $max: "$posts.dataPublicacao" }
  } },
  { $sort: { total_postagens: -1, comunidade: 1 } }
]);

for (const c of consultas) {
  print(`\n=== CONSULTA ${c.n} - ${c.titulo} ===`);
  db.getCollection(c.colecao).aggregate(c.pipeline).forEach(d => printjson(d));
}
