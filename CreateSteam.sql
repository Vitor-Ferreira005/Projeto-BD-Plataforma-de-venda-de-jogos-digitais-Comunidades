CREATE TABLE Jogador (
    id SERIAL PRIMARY KEY,
    nickname VARCHAR(100) NOT NULL,
    nomeJogador VARCHAR(100) NOT NULL,
    dataCriacao DATE NOT NULL
);

CREATE TABLE Distribuidor (
    id SERIAL PRIMARY KEY,
    nomeDistribuidor VARCHAR(100) NOT NULL,
    dataCriacao DATE NOT NULL
);

CREATE TABLE Item (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    genero VARCHAR(100) NOT NULL,
    preco FLOAT,
    desconto INT,
    dataLancamento DATE NOT NULL,
    avaliacaoRecente VARCHAR(100) NOT NULL,
    avaliacaoHistorica VARCHAR(100) NOT NULL,
    distribuidor_id INT,
    FOREIGN KEY (distribuidor_id) REFERENCES Distribuidor(id)
);

CREATE TABLE Jogo (
    item_id INT PRIMARY KEY ,
    tipoLancamento VARCHAR(100),
    FOREIGN KEY (item_id) REFERENCES Item(id)
);

CREATE TABLE DLC (
    item_id INT PRIMARY KEY,
    jogo_id INT,
    FOREIGN KEY (jogo_id) REFERENCES Jogo(item_id),
    FOREIGN KEY (item_id) REFERENCES Item(id)
);

CREATE TABLE Comunidade (
    id SERIAL PRIMARY KEY,
    nomeComunidade VARCHAR(100) NOT NULL,
    jogo_id INT,
    FOREIGN KEY (jogo_id) REFERENCES Jogo(item_id)
);

CREATE TABLE Postagem (
    id SERIAL PRIMARY KEY,
    titulo VARCHAR(100) NOT NULL,
    dataPublicacao DATE NOT NULL,
    distribuidor_id INT,
    comunidade_id INT,
    nick_id INT,
    FOREIGN KEY (distribuidor_id) REFERENCES Distribuidor(id),
    FOREIGN KEY (comunidade_id) REFERENCES Comunidade(id),
    FOREIGN KEY (nick_id) REFERENCES Jogador(id)
);

CREATE TABLE Biblioteca (
    nick_id INT,
    item_id INT,
    PRIMARY KEY (nick_id, item_id),
    tempoJogo INT,
    dataUltima DATE,
    dataAquisicao DATE NOT NULL,
    FOREIGN KEY (nick_id) REFERENCES Jogador(id),
    FOREIGN KEY (item_id) REFERENCES Item(id)
);

CREATE TABLE Promocao (
    id SERIAL,
    item_id INT,
    PRIMARY KEY (id, item_id),
    tema VARCHAR(100),
    dataInicio DATE NOT NULL,
    dataFim DATE NOT NULL,
    FOREIGN KEY (item_id) REFERENCES Item(id)
);

CREATE TABLE Analise (
    id SERIAL PRIMARY KEY ,
    postagem_id INT,
    descricao VARCHAR(100),
    recomendacao BOOLEAN,
    FOREIGN KEY (postagem_id) REFERENCES Postagem(id)
);

CREATE TABLE Guia (
    postagem_id INT PRIMARY KEY,
    conteudo VARCHAR(100),
    FOREIGN KEY (postagem_id) REFERENCES Postagem(id)
);

CREATE TABLE Discussao (
    postagem_id INT PRIMARY KEY,
    topico VARCHAR(100),
    FOREIGN KEY (postagem_id) REFERENCES Postagem(id)
);

CREATE TABLE ConteudoInstalado (
    nick_id INT,
    conteudo_id INT,
    PRIMARY KEY (conteudo_id, nick_id),
    FOREIGN KEY (nick_id) REFERENCES Jogador(id),
    FOREIGN KEY (conteudo_id) REFERENCES Item(id)
);

CREATE TABLE Conquistas (
    id SERIAL PRIMARY KEY ,
    jogo_id INT,
    nick_id INT,
    FOREIGN KEY (nick_id) REFERENCES Jogador(id),
    FOREIGN KEY (jogo_id) REFERENCES Item(id)
);

CREATE TABLE Conjunto (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    preco NUMERIC(10,2) NOT NULL,
    desconto INT DEFAULT 0
);

CREATE TABLE ItemConjunto (
    conjunto_id INT,
    jogo_id INT,
    PRIMARY KEY (conjunto_id, jogo_id),
    FOREIGN KEY (conjunto_id) REFERENCES Conjunto(id),
    FOREIGN KEY (jogo_id) REFERENCES Jogo(item_id)
);

