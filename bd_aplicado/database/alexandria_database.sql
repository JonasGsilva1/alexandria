/*
================================================================================
  SISTEMA DE BIBLIOTECA ALEXANDRIA
  Script SQL Server (T-SQL) — Completo para Produção
  Gerado em: 2026-06-14
================================================================================

=== DICIONÁRIO DE DADOS ===

┌─────────────────────────────────────────────────────────────────────────────┐
│ TABELA: usuarios                                                            │
├──────────────────────┬──────────────────┬───────────────────────────────────┤
│ Coluna               │ Tipo             │ Descrição                         │
├──────────────────────┼──────────────────┼───────────────────────────────────┤
│ id                   │ INT IDENTITY     │ PK. Identificador único (auto).   │
│ nome                 │ VARCHAR(150)     │ Nome completo do usuário.         │
│ email                │ VARCHAR(200)     │ E-mail do usuário (UNIQUE).       │
│ senha                │ VARCHAR(255)     │ Senha criptografada do usuário.   │
│ tipo                 │ VARCHAR(15)      │ 'LEITOR' ou 'BIBLIOTECARIO'.      │
│ data_cadastro        │ DATETIME         │ Data/hora do cadastro (DEFAULT).  │
└──────────────────────┴──────────────────┴───────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│ TABELA: leitores  (herança de usuarios)                                     │
├──────────────────────┬──────────────────┬───────────────────────────────────┤
│ Coluna               │ Tipo             │ Descrição                         │
├──────────────────────┼──────────────────┼───────────────────────────────────┤
│ id_usuario           │ INT              │ PK/FK → usuarios.id (CASCADE).    │
│ cpf                  │ CHAR(11)         │ CPF sem pontuação (UNIQUE).       │
│ possui_multa         │ DECIMAL(10,2)    │ Valor de multa acumulada (DEF 0). │
│ emprestimos_ativos   │ INT              │ Nº empréstimos em aberto (DEF 0). │
└──────────────────────┴──────────────────┴───────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│ TABELA: bibliotecarios  (herança de usuarios)                               │
├──────────────────────┬──────────────────┬───────────────────────────────────┤
│ Coluna               │ Tipo             │ Descrição                         │
├──────────────────────┼──────────────────┼───────────────────────────────────┤
│ id_usuario           │ INT              │ PK/FK → usuarios.id (CASCADE).    │
│ matricula            │ VARCHAR(20)      │ Matrícula funcional (UNIQUE).     │
└──────────────────────┴──────────────────┴───────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│ TABELA: livros                                                              │
├──────────────────────┬──────────────────┬───────────────────────────────────┤
│ Coluna               │ Tipo             │ Descrição                         │
├──────────────────────┼──────────────────┼───────────────────────────────────┤
│ id                   │ INT IDENTITY     │ PK. Identificador único (auto).   │
│ titulo               │ VARCHAR(300)     │ Título completo da obra.          │
│ autor                │ VARCHAR(200)     │ Nome do(s) autor(es).             │
│ isbn                 │ VARCHAR(13)      │ ISBN-13 do livro (UNIQUE).        │
│ ano_publicacao       │ INT              │ Ano de publicação da obra.        │
│ quantidade_total     │ INT              │ Total de exemplares no acervo.    │
│ quantidade_disponivel│ INT              │ Exemplares disponíveis agora.     │
└──────────────────────┴──────────────────┴───────────────────────────────────┘

┌─────────────────────────────────────────────────────────────────────────────┐
│ TABELA: emprestimos                                                         │
├──────────────────────┬──────────────────┬───────────────────────────────────┤
│ Coluna               │ Tipo             │ Descrição                         │
├──────────────────────┼──────────────────┼───────────────────────────────────┤
│ id                   │ INT IDENTITY     │ PK. Identificador único (auto).   │
│ id_leitor            │ INT              │ FK → leitores.id_usuario.         │
│ id_livro             │ INT              │ FK → livros.id.                   │
│ data_emprestimo      │ DATETIME         │ Data/hora da retirada do livro.   │
│ data_prevista_devol. │ DATETIME         │ Data limite para devolução.       │
│ data_devolucao_real  │ DATETIME (NULL)  │ Data/hora efetiva da devolução.   │
│ status               │ VARCHAR(10)      │ 'ATIVO', 'DEVOLVIDO', 'ATRASADO'. │
└──────────────────────┴──────────────────┴───────────────────────────────────┘

=== OBJETOS PROGRAMÁVEIS ===

┌─────────────────────────────────────────────────────────────────────────────┐
│ Objeto                  │ Tipo              │ Descrição                      │
├─────────────────────────┼───────────────────┼────────────────────────────────┤
│ IDX_livros_titulo       │ NONCLUSTERED INDEX│ Índice no título para buscas.  │
│ fn_calcular_dias_atraso │ SCALAR FUNCTION   │ Retorna dias de atraso (INT).  │
│ trg_abater_estoque      │ AFTER INSERT TRIG.│ Abate estoque ao emprestar.    │
│ sp_registrar_devolucao  │ STORED PROCEDURE  │ Registra devolução e repõe.    │
└─────────────────────────┴───────────────────┴────────────────────────────────┘

================================================================================
*/


-- ============================================================================
-- 1. CRIAÇÃO DO BANCO DE DADOS
-- ============================================================================

IF DB_ID('Alexandria') IS NOT NULL
BEGIN
    ALTER DATABASE Alexandria SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE Alexandria;
END
GO

CREATE DATABASE Alexandria;
GO

USE Alexandria;
GO


-- ============================================================================
-- 2. MODELO FÍSICO (DDL) — TABELAS EM ORDEM DE DEPENDÊNCIA
-- ============================================================================

-- --------------------------------------------------------------------------
-- TABELA: usuarios  (tabela-pai para herança)
-- --------------------------------------------------------------------------
CREATE TABLE usuarios (
    -- [REQUISITO: IDENTITY(1000,10)] Chave primária autonumerada
    id              INT             IDENTITY(1000, 10)  NOT NULL,

    -- [REQUISITO: NOT NULL] Campos obrigatórios
    nome            VARCHAR(150)    NOT NULL,
    email           VARCHAR(200)    NOT NULL,
    senha           VARCHAR(255)    NOT NULL,
    tipo            VARCHAR(15)     NOT NULL,

    -- [REQUISITO: DEFAULT] Valor padrão para data de cadastro
    data_cadastro   DATETIME        NOT NULL    DEFAULT GETDATE(),

    -- [REQUISITO: PK] Chave primária com nome amigável
    CONSTRAINT PK_usuarios PRIMARY KEY (id),

    -- [REQUISITO: UNIQUE] E-mail deve ser único no sistema
    CONSTRAINT UQ_usuarios_email UNIQUE (email),

    -- [REQUISITO: CHECK] Tipo restrito a domínio válido
    CONSTRAINT CK_usuarios_tipo CHECK (tipo IN ('LEITOR', 'BIBLIOTECARIO'))
);
GO


-- --------------------------------------------------------------------------
-- TABELA: leitores  (herança de usuarios)
-- --------------------------------------------------------------------------
CREATE TABLE leitores (
    -- [REQUISITO: NOT NULL] Campo obrigatório
    id_usuario          INT             NOT NULL,
    cpf                 CHAR(11)        NOT NULL,

    -- [REQUISITO: DEFAULT] Multa e empréstimos ativos iniciam em 0
    possui_multa        DECIMAL(10, 2)  NOT NULL    DEFAULT 0,
    emprestimos_ativos  INT             NOT NULL    DEFAULT 0,

    -- [REQUISITO: PK] Chave primária com nome amigável
    CONSTRAINT PK_leitores PRIMARY KEY (id_usuario),

    -- [REQUISITO: FK + ON DELETE CASCADE] Herança com exclusão em cascata
    CONSTRAINT FK_leitores_usuarios FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id) ON DELETE CASCADE,

    -- [REQUISITO: UNIQUE] CPF deve ser único
    CONSTRAINT UQ_leitores_cpf UNIQUE (cpf)
);
GO


-- --------------------------------------------------------------------------
-- TABELA: bibliotecarios  (herança de usuarios)
-- --------------------------------------------------------------------------
CREATE TABLE bibliotecarios (
    -- [REQUISITO: NOT NULL] Campo obrigatório
    id_usuario  INT             NOT NULL,
    matricula   VARCHAR(20)     NOT NULL,

    -- [REQUISITO: PK] Chave primária com nome amigável
    CONSTRAINT PK_bibliotecarios PRIMARY KEY (id_usuario),

    -- [REQUISITO: FK + ON DELETE CASCADE] Herança com exclusão em cascata
    CONSTRAINT FK_bibliotecarios_usuarios FOREIGN KEY (id_usuario)
        REFERENCES usuarios (id) ON DELETE CASCADE,

    -- [REQUISITO: UNIQUE] Matrícula funcional deve ser única
    CONSTRAINT UQ_bibliotecarios_matricula UNIQUE (matricula)
);
GO


-- --------------------------------------------------------------------------
-- TABELA: livros
-- --------------------------------------------------------------------------
CREATE TABLE livros (
    -- [REQUISITO: IDENTITY(1000,10)] Chave primária autonumerada
    id                      INT             IDENTITY(1000, 10)  NOT NULL,

    -- [REQUISITO: NOT NULL] Campos obrigatórios
    titulo                  VARCHAR(300)    NOT NULL,
    autor                   VARCHAR(200)    NOT NULL,
    isbn                    VARCHAR(13)     NOT NULL,
    ano_publicacao          INT             NOT NULL,
    quantidade_total        INT             NOT NULL,
    quantidade_disponivel   INT             NOT NULL,

    -- [REQUISITO: PK] Chave primária com nome amigável
    CONSTRAINT PK_livros PRIMARY KEY (id),

    -- [REQUISITO: UNIQUE] ISBN deve ser único
    CONSTRAINT UQ_livros_isbn UNIQUE (isbn),

    -- [REQUISITO: CHECK] Quantidades não podem ser negativas
    CONSTRAINT CK_livros_qtd_total CHECK (quantidade_total >= 0),
    CONSTRAINT CK_livros_qtd_disponivel CHECK (quantidade_disponivel >= 0)
);
GO


-- --------------------------------------------------------------------------
-- TABELA: emprestimos
-- --------------------------------------------------------------------------
CREATE TABLE emprestimos (
    -- [REQUISITO: IDENTITY(1000,10)] Chave primária autonumerada
    id                          INT             IDENTITY(1000, 10)  NOT NULL,

    -- [REQUISITO: NOT NULL] Campos obrigatórios
    id_leitor                   INT             NOT NULL,
    id_livro                    INT             NOT NULL,

    -- [REQUISITO: DEFAULT] Data do empréstimo padrão = agora
    data_emprestimo             DATETIME        NOT NULL    DEFAULT GETDATE(),
    data_prevista_devolucao     DATETIME        NOT NULL,

    -- Data da devolução real é NULL enquanto o livro não for devolvido
    data_devolucao_real         DATETIME        NULL,

    -- [REQUISITO: DEFAULT] Status padrão = 'ATIVO'
    status                      VARCHAR(10)     NOT NULL    DEFAULT 'ATIVO',

    -- [REQUISITO: PK] Chave primária com nome amigável
    CONSTRAINT PK_emprestimos PRIMARY KEY (id),

    -- [REQUISITO: FK] Chaves estrangeiras com nomes amigáveis
    CONSTRAINT FK_emprestimos_leitores FOREIGN KEY (id_leitor)
        REFERENCES leitores (id_usuario),

    CONSTRAINT FK_emprestimos_livros FOREIGN KEY (id_livro)
        REFERENCES livros (id),

    -- [REQUISITO: CHECK] Status restrito a domínio válido
    CONSTRAINT CK_emprestimos_status CHECK (status IN ('ATIVO', 'DEVOLVIDO', 'ATRASADO'))
);
GO


-- ============================================================================
-- 3. AUTOMAÇÃO E PERFORMANCE
-- ============================================================================

-- --------------------------------------------------------------------------
-- [REQUISITO: INDEX] Índice não-clusterizado no título do livro
-- Justificativa: buscas por título são extremamente frequentes em bibliotecas.
-- --------------------------------------------------------------------------
CREATE NONCLUSTERED INDEX IDX_livros_titulo
    ON livros (titulo);
GO


-- --------------------------------------------------------------------------
-- [REQUISITO: FUNCTION] Função escalar para calcular dias de atraso
-- Retorna o número de dias de atraso de um empréstimo.
-- Se não houver atraso, retorna 0.
-- --------------------------------------------------------------------------
CREATE FUNCTION fn_calcular_dias_atraso (
    @id_emprestimo INT
)
RETURNS INT
AS
BEGIN
    DECLARE @dias_atraso INT;

    SELECT @dias_atraso = DATEDIFF(
        DAY,
        e.data_prevista_devolucao,
        ISNULL(e.data_devolucao_real, GETDATE())
    )
    FROM emprestimos AS e
    WHERE e.id = @id_emprestimo;

    -- Se não encontrar o empréstimo ou não houver atraso, retorna 0
    IF @dias_atraso IS NULL OR @dias_atraso < 0
        SET @dias_atraso = 0;

    RETURN @dias_atraso;
END;
GO


-- --------------------------------------------------------------------------
-- [REQUISITO: TRIGGER] Trigger AFTER INSERT em emprestimos
-- Ação: abate 1 unidade de quantidade_disponivel na tabela livros
--        e incrementa emprestimos_ativos na tabela leitores.
-- --------------------------------------------------------------------------
CREATE TRIGGER trg_abater_estoque
ON emprestimos
AFTER INSERT
AS
BEGIN
    SET NOCOUNT ON;

    -- Abater estoque do livro emprestado
    UPDATE l
    SET l.quantidade_disponivel = l.quantidade_disponivel - 1
    FROM livros AS l
    INNER JOIN inserted AS i ON l.id = i.id_livro;

    -- Incrementar contador de empréstimos ativos do leitor
    UPDATE lt
    SET lt.emprestimos_ativos = lt.emprestimos_ativos + 1
    FROM leitores AS lt
    INNER JOIN inserted AS i ON lt.id_usuario = i.id_leitor;
END;
GO


-- --------------------------------------------------------------------------
-- [REQUISITO: STORED PROCEDURE] Procedure para registrar devolução
-- Parâmetros: @id_emprestimo — ID do empréstimo a ser devolvido.
-- Ação: marca o empréstimo como 'DEVOLVIDO', registra a data de devolução,
--        repõe o estoque e decrementa emprestimos_ativos do leitor.
-- --------------------------------------------------------------------------
CREATE PROCEDURE sp_registrar_devolucao (
    @id_emprestimo INT
)
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @id_livro   INT;
    DECLARE @id_leitor  INT;
    DECLARE @status_atual VARCHAR(10);

    -- Buscar dados do empréstimo
    SELECT
        @id_livro     = e.id_livro,
        @id_leitor    = e.id_leitor,
        @status_atual = e.status
    FROM emprestimos AS e
    WHERE e.id = @id_emprestimo;

    -- Validação: verificar se o empréstimo existe
    IF @id_livro IS NULL
    BEGIN
        RAISERROR('Empréstimo não encontrado (ID: %d).', 16, 1, @id_emprestimo);
        RETURN;
    END

    -- Validação: verificar se já foi devolvido
    IF @status_atual = 'DEVOLVIDO'
    BEGIN
        RAISERROR('Este empréstimo já foi devolvido (ID: %d).', 16, 1, @id_emprestimo);
        RETURN;
    END

    -- 1. Atualizar o empréstimo: status e data de devolução real
    UPDATE emprestimos
    SET status              = 'DEVOLVIDO',
        data_devolucao_real = GETDATE()
    WHERE id = @id_emprestimo;

    -- 2. Repor o estoque do livro
    UPDATE livros
    SET quantidade_disponivel = quantidade_disponivel + 1
    WHERE id = @id_livro;

    -- 3. Decrementar empréstimos ativos do leitor
    UPDATE leitores
    SET emprestimos_ativos = emprestimos_ativos - 1
    WHERE id_usuario = @id_leitor;

    PRINT 'Devolução registrada com sucesso para o empréstimo ID: '
          + CAST(@id_emprestimo AS VARCHAR(10));
END;
GO


-- ============================================================================
-- 4. INSERÇÃO DE DADOS (DML) — MÍNIMO 3 REGISTROS POR TABELA
-- ============================================================================

-- --------------------------------------------------------------------------
-- Usuários: 3 leitores + 3 bibliotecários = 6 registros
-- --------------------------------------------------------------------------
INSERT INTO usuarios (nome, email, senha, tipo) VALUES
    ('Ana Carolina Souza',    'ana.souza@email.com',      'hash_ana_2024',      'LEITOR'),
    ('Bruno Mendes Ferreira', 'bruno.mendes@email.com',   'hash_bruno_2024',    'LEITOR'),
    ('Camila Rocha Lima',     'camila.rocha@email.com',   'hash_camila_2024',   'LEITOR'),
    ('Daniel Alves Costa',    'daniel.alves@email.com',   'hash_daniel_2024',   'BIBLIOTECARIO'),
    ('Elena Martins Dias',    'elena.martins@email.com',  'hash_elena_2024',    'BIBLIOTECARIO'),
    ('Fernando Oliveira',     'fernando.oli@email.com',   'hash_fernando_2024', 'BIBLIOTECARIO');
GO

-- Capturar IDs gerados para referenciar nas tabelas-filhas
-- Com IDENTITY(1000,10), os IDs serão: 1000, 1010, 1020, 1030, 1040, 1050

-- --------------------------------------------------------------------------
-- Leitores: 3 registros (IDs 1000, 1010, 1020)
-- --------------------------------------------------------------------------
INSERT INTO leitores (id_usuario, cpf, possui_multa, emprestimos_ativos) VALUES
    (1000, '12345678901', 0.00, 0),
    (1010, '23456789012', 0.00, 0),
    (1020, '34567890123', 0.00, 0);
GO

-- --------------------------------------------------------------------------
-- Bibliotecários: 3 registros (IDs 1030, 1040, 1050)
-- --------------------------------------------------------------------------
INSERT INTO bibliotecarios (id_usuario, matricula) VALUES
    (1030, 'BIB-2024-001'),
    (1040, 'BIB-2024-002'),
    (1050, 'BIB-2024-003');
GO

-- --------------------------------------------------------------------------
-- Livros: 5 registros (diversidade para consultas agregadas)
-- --------------------------------------------------------------------------
INSERT INTO livros (titulo, autor, isbn, ano_publicacao, quantidade_total, quantidade_disponivel) VALUES
    ('Dom Casmurro',                         'Machado de Assis',         '9788535910663', 1899,  5, 5),
    ('Grande Sertão: Veredas',               'João Guimarães Rosa',      '9788520932452', 1956,  3, 3),
    ('O Cortiço',                            'Aluísio Azevedo',          '9788544001820', 1890,  4, 4),
    ('Memórias Póstumas de Brás Cubas',      'Machado de Assis',         '9788535911121', 1881,  6, 6),
    ('Capitães da Areia',                    'Jorge Amado',              '9788503012088', 1937,  3, 3);
GO

-- --------------------------------------------------------------------------
-- Empréstimos: 4 registros (a trigger trg_abater_estoque será disparada)
-- Nota: os IDs de livros serão 1000, 1010, 1020, 1030, 1040
-- --------------------------------------------------------------------------

-- Empréstimo 1: Ana pegou "Dom Casmurro" — ativo, dentro do prazo
INSERT INTO emprestimos (id_leitor, id_livro, data_emprestimo, data_prevista_devolucao, status)
VALUES (1000, 1000, '2026-06-01', '2026-06-15', 'ATIVO');
GO

-- Empréstimo 2: Bruno pegou "Grande Sertão: Veredas" — ativo, atrasado
INSERT INTO emprestimos (id_leitor, id_livro, data_emprestimo, data_prevista_devolucao, status)
VALUES (1010, 1010, '2026-05-10', '2026-05-24', 'ATRASADO');
GO

-- Empréstimo 3: Camila pegou "O Cortiço" — já devolvido
INSERT INTO emprestimos (id_leitor, id_livro, data_emprestimo, data_prevista_devolucao, data_devolucao_real, status)
VALUES (1020, 1020, '2026-05-01', '2026-05-15', '2026-05-14', 'DEVOLVIDO');
GO

-- Empréstimo 4: Ana pegou "Capitães da Areia" — ativo, dentro do prazo
INSERT INTO emprestimos (id_leitor, id_livro, data_emprestimo, data_prevista_devolucao, status)
VALUES (1000, 1040, '2026-06-10', '2026-06-24', 'ATIVO');
GO

-- Corrigir estoque do empréstimo já devolvido (trigger abateu, mas já está devolvido)
-- A trigger desconta para todos os INSERTs, então repomos manualmente o devolvido.
UPDATE livros SET quantidade_disponivel = quantidade_disponivel + 1 WHERE id = 1020;
UPDATE leitores SET emprestimos_ativos = emprestimos_ativos - 1 WHERE id_usuario = 1020;
GO


-- ============================================================================
-- 5. CONSULTAS (DQL)
-- ============================================================================

-- --------------------------------------------------------------------------
-- [REQUISITO: ALIAS + 2 JOINS] Consulta com pelo menos 2 JOINs
-- Detalhes completos dos empréstimos cruzando 4 tabelas:
-- emprestimos → leitores → usuarios → livros
-- --------------------------------------------------------------------------
SELECT
    emp.id                          AS [ID Empréstimo],
    usr.nome                        AS [Nome do Leitor],
    ltr.cpf                         AS [CPF],
    lvr.titulo                      AS [Título do Livro],
    lvr.autor                       AS [Autor],
    emp.data_emprestimo             AS [Data Empréstimo],
    emp.data_prevista_devolucao     AS [Devolução Prevista],
    emp.data_devolucao_real         AS [Devolução Real],
    emp.status                      AS [Status],
    -- [REQUISITO: FUNCTION] Uso da função escalar criada
    dbo.fn_calcular_dias_atraso(emp.id) AS [Dias de Atraso]
FROM emprestimos                    AS emp
    -- [REQUISITO: JOIN 1] emprestimos → leitores
    INNER JOIN leitores             AS ltr  ON emp.id_leitor = ltr.id_usuario
    -- [REQUISITO: JOIN 2] leitores → usuarios
    INNER JOIN usuarios             AS usr  ON ltr.id_usuario = usr.id
    -- [REQUISITO: JOIN 3] emprestimos → livros
    INNER JOIN livros               AS lvr  ON emp.id_livro = lvr.id
ORDER BY emp.data_emprestimo DESC;
GO


-- --------------------------------------------------------------------------
-- [REQUISITO: AGREGAÇÕES] Painel/Dashboard com SUM, COUNT, AVG, MAX, MIN
-- Métricas consolidadas sobre o acervo de livros.
-- [REQUISITO: CAST para DECIMAL no AVG]
-- --------------------------------------------------------------------------
SELECT
    -- [REQUISITO: COUNT] Total de títulos cadastrados no acervo
    COUNT(lvr.id)                                               AS [Total de Títulos],

    -- [REQUISITO: SUM] Soma de todos os exemplares do acervo
    SUM(lvr.quantidade_total)                                   AS [Total de Exemplares],

    -- [REQUISITO: AVG + CAST] Média de exemplares por título (com precisão decimal)
    CAST(AVG(CAST(lvr.quantidade_total AS DECIMAL(10, 2))) AS DECIMAL(10, 2))
                                                                AS [Média de Exemplares por Título],

    -- [REQUISITO: MAX] Livro com maior quantidade de exemplares
    MAX(lvr.quantidade_total)                                   AS [Maior Qtd. Exemplares],

    -- [REQUISITO: MIN] Livro com menor quantidade de exemplares
    MIN(lvr.quantidade_total)                                   AS [Menor Qtd. Exemplares],

    -- Métrica extra: total de exemplares disponíveis agora
    SUM(lvr.quantidade_disponivel)                              AS [Exemplares Disponíveis Agora]
FROM livros AS lvr;
GO


-- --------------------------------------------------------------------------
-- TESTE DA STORED PROCEDURE: Devolver o empréstimo da Ana ("Dom Casmurro")
-- O empréstimo ID será 1000 (primeiro inserido com IDENTITY(1000,10))
-- --------------------------------------------------------------------------
PRINT '=== TESTE: Registrando devolução do empréstimo ID 1000 ===';
EXEC sp_registrar_devolucao @id_emprestimo = 1000;
GO

-- Verificar resultado da devolução
SELECT
    emp.id              AS [ID Empréstimo],
    usr.nome            AS [Leitor],
    lvr.titulo          AS [Livro],
    emp.status          AS [Status],
    emp.data_devolucao_real AS [Data Devolução]
FROM emprestimos        AS emp
    INNER JOIN leitores AS ltr ON emp.id_leitor = ltr.id_usuario
    INNER JOIN usuarios AS usr ON ltr.id_usuario = usr.id
    INNER JOIN livros   AS lvr ON emp.id_livro = lvr.id
WHERE emp.id = 1000;
GO


-- ============================================================================
-- FIM DO SCRIPT — SISTEMA ALEXANDRIA
-- ============================================================================
