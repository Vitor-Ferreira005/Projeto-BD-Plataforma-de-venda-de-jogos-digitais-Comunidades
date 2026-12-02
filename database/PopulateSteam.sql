-- ======================================
-- JOGADOR
-- ======================================
INSERT INTO Jogador (nickname, nomeJogador, dataCriacao) VALUES
('shadow', 'Lucas Silva', '2018-01-15'),
('phoenix', 'Ana Costa', '2019-03-20'),
('hunter', 'Carlos Souza', '2017-05-10'),
('mage', 'Fernanda Lima', '2020-08-25'),
('wolf', 'Pedro Santos', '2016-12-01'),
('ghost', 'Mariana Alves', '2021-06-18'),
('sniper', 'João Oliveira', '2018-09-12'),
('dragon', 'Rafael Pereira', '2019-11-30'),
('falcon', 'Juliana Rocha', '2022-02-14'),
('viper', 'Bruno Martins', '2023-01-05');

-- ======================================
-- DISTRIBUIDOR
-- ======================================
INSERT INTO Distribuidor (nomeDistribuidor, dataCriacao) VALUES
('Valve', '1996-08-24'),
('Ubisoft', '1986-03-28'),
('EA Games', '1982-05-27'),
('Rockstar Games', '1998-12-01'),
('Bethesda', '1986-06-28'),
('CD Projekt', '1994-05-01'),
('Capcom', '1979-05-30'),
('Bandai Namco', '1955-06-05'),
('Square Enix', '2003-04-01'),
('Sega', '1960-06-03');

-- ======================================
-- ITEM
-- (1-10 Jogos / 11-20 DLCs)
-- ======================================
INSERT INTO Item
(titulo, genero, preco, desconto, dataLancamento, avaliacaoRecente, avaliacaoHistorica, distribuidor_id)
VALUES
('Counter-Strike 2','FPS',0,0,'2023-09-27','Muito Positiva','Muito Positiva',1),
('Assassin''s Creed Mirage','Ação',249.90,20,'2023-10-05','Positiva','Muito Positiva',2),
('EA Sports FC 25','Esporte',299.90,10,'2024-09-20','Mista','Positiva',3),
('GTA V','Ação',99.90,50,'2015-04-14','Muito Positiva','Extremamente Positiva',4),
('Skyrim','RPG',79.90,70,'2011-11-11','Muito Positiva','Extremamente Positiva',5),
('The Witcher 3','RPG',129.90,80,'2015-05-18','Extremamente Positiva','Extremamente Positiva',6),
('Resident Evil 4','Terror',199.90,30,'2023-03-24','Muito Positiva','Muito Positiva',7),
('Elden Ring','RPG',229.90,25,'2022-02-25','Extremamente Positiva','Extremamente Positiva',8),
('Final Fantasy XVI','RPG',349.90,15,'2023-06-22','Muito Positiva','Muito Positiva',9),
('Sonic Frontiers','Aventura',199.90,40,'2022-11-08','Positiva','Positiva',10),

('Prime Status','FPS',79.90,0,'2023-10-10','Muito Positiva','Muito Positiva',1),
('Mirage Deluxe Pack','Ação',39.90,15,'2023-10-06','Positiva','Positiva',2),
('Ultimate Team Pack','Esporte',59.90,5,'2024-09-22','Mista','Positiva',3),
('GTA Criminal Enterprise','Ação',89.90,20,'2017-12-12','Muito Positiva','Muito Positiva',4),
('Dragonborn','RPG',49.90,60,'2012-12-04','Muito Positiva','Muito Positiva',5),
('Blood and Wine','RPG',39.90,50,'2016-05-31','Extremamente Positiva','Extremamente Positiva',6),
('Separate Ways','Terror',49.90,25,'2023-09-21','Muito Positiva','Muito Positiva',7),
('Shadow of the Erdtree','RPG',159.90,0,'2024-06-21','Muito Positiva','Muito Positiva',8),
('Echoes of the Fallen','RPG',79.90,10,'2023-12-08','Positiva','Positiva',9),
('Monster Hunter Pack','Aventura',29.90,30,'2023-02-10','Positiva','Positiva',10);

-- ======================================
-- JOGO
-- ======================================
INSERT INTO Jogo VALUES
(1,'Lançamento'),
(2,'Lançamento'),
(3,'Lançamento'),
(4,'Clássico'),
(5,'Clássico'),
(6,'Clássico'),
(7,'Remake'),
(8,'Lançamento'),
(9,'Lançamento'),
(10,'Lançamento');

-- ======================================
-- DLC
-- ======================================
INSERT INTO DLC VALUES
(11,1),
(12,2),
(13,3),
(14,4),
(15,5),
(16,6),
(17,7),
(18,8),
(19,9),
(20,10);

-- ======================================
-- COMUNIDADE
-- ======================================
INSERT INTO Comunidade (nomeComunidade, jogo_id) VALUES
('CS2 Brasil',1),
('Mirage Fans',2),
('FC Brasil',3),
('GTA Online BR',4),
('Skyrim Mods',5),
('Witcher BR',6),
('Resident Evil BR',7),
('Elden Ring PT',8),
('FFXVI Brasil',9),
('Sonic Zone',10);

-- ======================================
-- POSTAGEM
-- ======================================
INSERT INTO Postagem (titulo,dataPublicacao,distribuidor_id,comunidade_id,nick_id)
VALUES
('Atualização CS2','2024-01-01',1,NULL,NULL),
('Evento Mirage','2024-02-02',2,NULL,NULL),
('Primeiras Impressões','2024-03-01',NULL,1,1),
('Melhor Build','2024-03-05',NULL,5,2),
('Guia Completo','2024-03-10',NULL,6,3),
('Discussão GTA','2024-03-12',NULL,4,4),
('Review Elden','2024-03-15',NULL,8,5),
('Patch Notes','2024-04-01',7,NULL,NULL),
('Dicas Sonic','2024-04-10',NULL,10,6),
('Comunidade FF','2024-04-15',NULL,9,7);

-- ======================================
-- BIBLIOTECA
-- ======================================
INSERT INTO Biblioteca VALUES
(1,1,500,'2025-01-10','2023-09-27'),
(2,2,40,'2025-02-01','2023-10-05'),
(3,3,120,'2025-03-01','2024-09-20'),
(4,4,900,'2025-02-15','2018-05-10'),
(5,5,300,'2025-01-20','2015-11-11'),
(6,6,200,'2025-02-28','2016-06-01'),
(7,7,90,'2025-03-12','2023-03-24'),
(8,8,150,'2025-04-01','2022-02-25'),
(9,9,60,'2025-03-18','2023-06-22'),
(10,10,45,'2025-04-10','2022-11-08');

-- ======================================
-- PROMOCAO
-- ======================================
INSERT INTO Promocao (item_id,tema,dataInicio,dataFim)
VALUES
(1,'Promoção FPS','2025-06-01','2025-06-15'),
(2,'Semana Ubisoft','2025-06-01','2025-06-10'),
(3,'Esportes','2025-07-01','2025-07-10'),
(4,'Rockstar Sale','2025-05-01','2025-05-20'),
(5,'RPG Fest','2025-08-01','2025-08-15'),
(6,'RPG Fest','2025-08-01','2025-08-15'),
(7,'Terror','2025-10-20','2025-10-31'),
(8,'Summer Sale','2025-12-01','2025-12-15'),
(9,'JRPG Week','2025-09-01','2025-09-10'),
(10,'Aventura','2025-11-01','2025-11-10');

-- ======================================
-- ANALISE
-- (postagens 1-10)
-- ======================================
INSERT INTO Analise (postagem_id,descricao,recomendacao)
VALUES
(1,'Excelente atualização',TRUE),
(2,'Evento divertido',TRUE),
(3,'Ótimo jogo',TRUE),
(4,'Build eficiente',TRUE),
(5,'Guia útil',TRUE),
(6,'Discussão interessante',TRUE),
(7,'Jogo desafiador',TRUE),
(8,'Patch melhorou desempenho',TRUE),
(9,'Bom conteúdo',TRUE),
(10,'Comunidade ativa',TRUE);

-- ======================================
-- GUIA
-- ======================================
INSERT INTO Guia VALUES
(1,'Como iniciar'),
(2,'Missões principais'),
(3,'Configurações ideais'),
(4,'Melhores armas'),
(5,'Melhores habilidades'),
(6,'Como ganhar dinheiro'),
(7,'Chefes principais'),
(8,'Novidades do patch'),
(9,'Dicas para iniciantes'),
(10,'Guia completo');

-- ======================================
-- DISCUSSAO
-- ======================================
INSERT INTO Discussao VALUES
(1,'Atualização'),
(2,'Evento'),
(3,'Gameplay'),
(4,'Mods'),
(5,'Lore'),
(6,'Online'),
(7,'Chefes'),
(8,'Balanceamento'),
(9,'Exploração'),
(10,'Comunidade');

-- ======================================
-- CONTEUDOINSTALADO
-- (DLCs instaladas)
-- ======================================
INSERT INTO ConteudoInstalado VALUES
(1,11),
(2,12),
(3,13),
(4,14),
(5,15),
(6,16),
(7,17),
(8,18),
(9,19),
(10,20);

-- ======================================
-- CONQUISTAS
-- ======================================
INSERT INTO Conquistas (jogo_id,nick_id)
VALUES
(1,1),
(2,2),
(3,3),
(4,4),
(5,5),
(6,6),
(7,7),
(8,8),
(9,9),
(10,10);

-- ======================================
-- CONJUNTO
-- ======================================
INSERT INTO Conjunto
(nome, preco, desconto)
VALUES
('Pacote RPG Essentials', 199.90, 30),
('Pacote Rockstar Collection', 149.90, 40),
('Pacote Ultimate Gaming', 399.90, 25);

INSERT INTO ItemConjunto
(conjunto_id, jogo_id)
VALUES
(1, 5),
(1, 6),
(1, 8),
(2, 4),
(3, 3),
(3, 7),
(3, 9);
