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
('Sega', '1960-06-03'),
('Nintendo', '1889-09-23'),
('Microsoft Gaming', '2000-03-01'),
('Devolver Digital', '2009-06-25'),
('Paradox Interactive', '1999-03-01'),
('Focus Entertainment', '1996-01-01');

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
('Monster Hunter Pack','Aventura',29.90,30,'2023-02-10','Positiva','Positiva',10),

('Cyberpunk 2077','RPG',199.90,45,'2020-12-10','Muito Positiva','Muito Positiva',6),
('Red Dead Redemption 2','Ação',299.90,60,'2019-12-05','Extremamente Positiva','Extremamente Positiva',4),
('Apex Legends','FPS',0,0,'2020-11-04','Muito Positiva','Muito Positiva',3),
('Street Fighter 6','Luta',249.90,20,'2023-06-02','Muito Positiva','Muito Positiva',7),
('Hades','Roguelike',73.99,30,'2020-09-17','Extremamente Positiva','Extremamente Positiva',13),
('Stardew Valley','Simulação',24.99,0,'2016-02-26','Extremamente Positiva','Extremamente Positiva',1),
('Forza Horizon 5','Corrida',249.90,35,'2021-11-09','Muito Positiva','Muito Positiva',12),
('Hollow Knight','Metroidvania',46.99,25,'2017-02-24','Extremamente Positiva','Extremamente Positiva',13),
('The Sims 4','Simulação',0,0,'2014-09-02','Muito Positiva','Muito Positiva',3),
('Civilization VI','Estratégia',129.90,75,'2016-10-21','Muito Positiva','Muito Positiva',14),

('Phantom Liberty','RPG',99.90,10,'2023-09-26','Muito Positiva','Muito Positiva',6),
('Red Dead Online Bonus','Ação',39.90,0,'2019-12-05','Positiva','Positiva',4),
('Champion Edition Upgrade','FPS',49.90,15,'2021-03-09','Positiva','Positiva',3),
('Year 1 Character Pass','Luta',99.90,10,'2023-06-02','Positiva','Positiva',7),
('Hades Original Soundtrack','Roguelike',29.90,0,'2020-09-17','Extremamente Positiva','Extremamente Positiva',13),
('Stardew Valley Soundtrack','Simulação',19.90,0,'2016-02-26','Extremamente Positiva','Extremamente Positiva',1),
('Hot Wheels Expansion','Corrida',89.90,20,'2022-07-19','Muito Positiva','Muito Positiva',12),
('Godmaster','Metroidvania',0,0,'2018-08-23','Extremamente Positiva','Extremamente Positiva',13),
('Vida na Cidade','Simulação',89.90,15,'2016-11-01','Positiva','Positiva',3),
('Gathering Storm','Estratégia',79.90,50,'2019-02-14','Muito Positiva','Muito Positiva',14);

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
(10,'Lançamento'),
(21,'Lançamento'),
(22,'Clássico'),
(23,'Lançamento'),
(24,'Lançamento'),
(25,'Clássico'),
(26,'Clássico'),
(27,'Lançamento'),
(28,'Clássico'),
(29,'Clássico'),
(30,'Clássico');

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
(20,10),
(31,21),
(32,22),
(33,23),
(34,24),
(35,25),
(36,26),
(37,27),
(38,28),
(39,29),
(40,30);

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
('Sonic Zone',10),
('Cyberpunk Night City',21),
('Red Dead Brasil',22),
('Apex Legends BR',23),
('Street Fighter Arena',24),
('Hades Underworld',25),
('Stardew Valley Brasil',26),
('Forza Horizon Club',27),
('Hollow Knight Hallownest',28),
('The Sims Criadores',29),
('Civilization Estratégia',30);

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
('Comunidade FF','2024-04-15',NULL,9,7),
('Novidades de Night City','2024-05-01',NULL,11,8),
('Dicas de Red Dead','2024-05-03',NULL,12,9),
('Temporada Apex','2024-05-05',3,NULL,NULL),
('Torneio Street Fighter','2024-05-08',NULL,14,10),
('Estratégias para Hades','2024-05-10',NULL,15,1),
('Fazenda eficiente','2024-05-12',NULL,16,2),
('Melhores carros Forza','2024-05-15',NULL,17,3),
('Segredos de Hallownest','2024-05-18',NULL,18,4),
('Construções no The Sims','2024-05-20',NULL,19,5),
('Civilization: primeiras eras','2024-05-22',NULL,20,6);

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
(10,10,45,'2025-04-10','2022-11-08'),
(1,5,75,'2025-04-12','2015-11-11'),
(1,8,32,'2025-04-13','2022-03-10'),
(2,6,110,'2025-04-14','2016-02-26'),
(2,21,55,'2025-04-15','2020-12-10'),
(3,1,210,'2025-04-16','2023-10-01'),
(3,8,48,'2025-04-17','2022-03-05'),
(4,2,65,'2025-04-18','2019-12-05'),
(4,22,130,'2025-04-19','2019-12-05'),
(5,6,95,'2025-04-20','2016-02-26'),
(5,25,42,'2025-04-21','2020-09-17'),
(6,4,80,'2025-04-22','2014-09-02'),
(6,26,150,'2025-04-23','2016-02-26'),
(7,3,60,'2025-04-24','2023-06-02'),
(7,24,35,'2025-04-25','2023-06-02'),
(8,5,90,'2025-04-26','2016-10-21'),
(8,27,72,'2025-04-27','2021-11-09'),
(9,1,180,'2025-04-28','2020-11-04'),
(9,23,115,'2025-04-29','2020-11-04'),
(10,6,44,'2025-04-30','2017-02-24'),
(10,28,88,'2025-05-01','2017-02-24');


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
(10,'Aventura','2025-11-01','2025-11-10'),
(21,'RPG Week','2025-06-10','2025-06-20'),
(22,'Rockstar Sale','2025-07-05','2025-07-20'),
(23,'FPS Festival','2025-08-01','2025-08-12'),
(24,'Luta em Oferta','2025-08-15','2025-08-25'),
(25,'Indie Fest','2025-09-01','2025-09-15'),
(26,'Indie Fest','2025-09-01','2025-09-15'),
(27,'Corrida Total','2025-10-01','2025-10-15'),
(28,'Indie Fest','2025-09-01','2025-09-15'),
(29,'Simulação','2025-11-05','2025-11-20'),
(30,'Estratégia','2025-12-01','2025-12-15'),
(31,'DLC em Oferta','2025-06-10','2025-06-20'),
(37,'Expansões','2025-10-01','2025-10-15');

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
(10,'Comunidade ativa',TRUE),
(11,'Atualização amplia as possibilidades do jogo',TRUE),
(12,'Guia útil para explorar o mapa',TRUE),
(13,'Temporada trouxe conteúdo interessante',TRUE),
(14,'Boa discussão sobre técnicas de combate',TRUE),
(15,'Estratégias variadas para diferentes estilos',TRUE),
(16,'Dicas úteis para organizar a fazenda',TRUE),
(17,'Comparação interessante entre veículos',TRUE),
(18,'Localização de segredos bem explicada',TRUE),
(19,'Ideias criativas para construções',TRUE),
(20,'Explicação clara das primeiras eras',TRUE);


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
(10,'Guia completo'),
(11,'Explorando Night City'),
(12,'Sobrevivência no Velho Oeste'),
(13,'Personagens e habilidades'),
(14,'Combos para iniciantes'),
(15,'Armas e melhorias'),
(16,'Planejamento da fazenda'),
(17,'Ajustes de carros'),
(18,'Rotas e amuletos'),
(19,'Construção e decoração'),
(20,'Evolução tecnológica');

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
(10,'Comunidade'),
(11,'Atualizações'),
(12,'Exploração'),
(13,'Competitivo'),
(14,'Torneios'),
(15,'Dificuldade'),
(16,'Agricultura'),
(17,'Personalização'),
(18,'História'),
(19,'Expansões'),
(20,'Estratégia');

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
(10,20),
(1,31),
(2,36),
(3,34),
(4,32),
(5,35),
(6,39),
(7,33),
(8,40),
(9,38),
(10,37);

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
(10,10),
(1,2),
(1,3),
(5,1),
(5,8),
(6,2),
(6,5),
(8,3),
(8,7),
(21,1),
(21,4),
(22,4),
(22,9),
(23,3),
(23,9),
(24,7),
(24,10),
(25,2),
(25,5),
(26,2),
(26,6),
(27,3),
(27,8),
(28,6),
(28,10),
(29,4),
(29,9),
(30,5),
(30,10);


-- ======================================
-- CONJUNTO
-- ======================================
INSERT INTO Conjunto
(nome, preco, desconto)
VALUES
('Pacote RPG Essentials', 199.90, 30),
('Pacote Rockstar Collection', 149.90, 40),
('Pacote Ultimate Gaming', 399.90, 25),
('Pacote Indie Favorites', 119.90, 20),
('Pacote Ação e Aventura', 279.90, 35),
('Pacote Estratégia e Simulação', 159.90, 25);


INSERT INTO ItemConjunto
(conjunto_id, jogo_id)
VALUES
(1, 5),
(1, 6),
(1, 8),
(2, 4),
(3, 3),
(3, 7),
(3, 9),
(1,21),
(1,25),
(1,28),
(7,25),
(7,26),
(7,28),
(8,4),
(8,22),
(8,21),
(9,26),
(9,29),
(9,30),
(9,5);
