USE master
GO
IF DB_ID('ArenaGG') IS NOT NULL
BEGIN
    ALTER DATABASE ArenaGG SET SINGLE_USER WITH ROLLBACK IMMEDIATE
    DROP DATABASE ArenaGG
END
GO


CREATE DATABASE ArenaGG
GO

USE ArenaGG
GO

--Tabla VIDEOJUEGOS
CREATE TABLE VIDEOJUEGOS (
    idVideojuego      INT NOT NULL,
    titulo            VARCHAR(60) NOT NULL,
    genero            VARCHAR(20) NOT NULL,
    desarrolladora    VARCHAR(50) NOT NULL,
    PEGI              TINYINT NOT NULL,
    fecha_lanzamiento DATE,
    idPrecuela        INT,

    CONSTRAINT PK_VIDEOJUEGOS PRIMARY KEY (idVideojuego),
    CONSTRAINT AK_VIDEOJUEGOS_titulo UNIQUE (titulo),
    CONSTRAINT FK_VIDEOJUEGOS_VIDEOJUEGOS FOREIGN KEY (idPrecuela)
        REFERENCES VIDEOJUEGOS(idVideojuego),
    CONSTRAINT CK_VIDEOJUEGOS_genero CHECK (genero IN ('MOBA', 'FPS', 'Battle Royale', 'Deportes', 'Lucha', 'Estrategia')),
    CONSTRAINT CK_VIDEOJUEGOS_PEGI CHECK (PEGI IN (3, 7, 12, 16, 18)),
    CONSTRAINT CK_VIDEOJUEGOS_secuela CHECK (idVideojuego <> idPrecuela)
)
GO

--Tabla EQUIPOS
CREATE TABLE EQUIPOS (
    idEquipo          INT IDENTITY(100, 1) NOT NULL,
    nombre            VARCHAR(40) NOT NULL,
    tag               CHAR(3) NOT NULL,
    pais              VARCHAR(30) NOT NULL,
    fecha_fundacion   DATE NOT NULL DEFAULT GETDATE(),

    CONSTRAINT PK_EQUIPOS PRIMARY KEY (idEquipo),
    CONSTRAINT AK_EQUIPOS_nombre UNIQUE (nombre),
    CONSTRAINT AK_EQUIPOS_tag UNIQUE (tag),
    CONSTRAINT CK_EQUIPOS_tag CHECK (tag LIKE '[A-Z][A-Z0-9][A-Z0-9]')
)
GO

CREATE TABLE PATROCINADORES (
    idPatrocinador INT NOT NULL,
    nombre         VARCHAR(50) NOT NULL,
    web            VARCHAR(100),

    CONSTRAINT PK_PATROCINADORES PRIMARY KEY (idPatrocinador),
    CONSTRAINT AK_PATROCINADORES_nombre UNIQUE (nombre)
)
GO

--Tabla CASTERS
CREATE TABLE CASTERS (
    idCaster    INT NOT NULL,
    alias       VARCHAR(30) NOT NULL,
    tarifa_hora DECIMAL(5, 2) NOT NULL,

    CONSTRAINT PK_CASTERS PRIMARY KEY (idCaster),
    CONSTRAINT AK_CASTERS_alias UNIQUE (alias),
    CONSTRAINT CK_CASTERS_tarifa CHECK (tarifa_hora > 0)
)
GO

DROP TABLE CASTERS;
GO

--Tabla JUGADORES
CREATE TABLE JUGADORES (
    idJugador         UNIQUEIDENTIFIER DEFAULT NEWSEQUENTIALID() NOT NULL,
    nickname          VARCHAR(20) NOT NULL,
    nombre            VARCHAR(40) NOT NULL,
    apellidos         VARCHAR(60),
    email             VARCHAR(80) NOT NULL,
    fecha_nacimiento  DATE NOT NULL,
    nivel             TINYINT,
    idEquipo          INT,

    CONSTRAINT PK_JUGADORES PRIMARY KEY (idJugador),
    CONSTRAINT AK_JUGADORES_nickname UNIQUE (nickname),
    CONSTRAINT AK_JUGADORES_email UNIQUE (email),
    CONSTRAINT FK_JUGADORES_EQUIPOS FOREIGN KEY (idEquipo)
        REFERENCES EQUIPOS(idEquipo),
    CONSTRAINT CK_JUGADORES_nivel CHECK (nivel BETWEEN 1 AND 100)
)
GO

--Tabla TORNEOS
CREATE TABLE TORNEOS (
    idTorneo      INT IDENTITY(1, 1) NOT NULL,
    nombre        VARCHAR(60) NOT NULL,
    idVideojuego  INT NOT NULL,
    fecha_inicio  DATE NOT NULL,
    fecha_fin     DATE NOT NULL,
    premio        DECIMAL(8, 2) NOT NULL DEFAULT 0,
    modalidad     VARCHAR(10) NOT NULL,
    max_equipos   TINYINT NOT NULL,

    CONSTRAINT PK_TORNEOS PRIMARY KEY (idTorneo),
    CONSTRAINT AK_TORNEOS_nom_fecha UNIQUE (nombre, fecha_inicio),
    CONSTRAINT FK_TORNEOS_VIDEOJUEGOS FOREIGN KEY (idVideojuego)
        REFERENCES VIDEOJUEGOS(idVideojuego),
    CONSTRAINT CK_TORNEOS_fechafin CHECK (fecha_fin >= fecha_inicio),
    CONSTRAINT CK_TORNEOS_premio CHECK (premio >= 0),
    CONSTRAINT CK_TORNEOS_modalidad CHECK (modalidad IN ('Online', 'Presencial')),
    CONSTRAINT CK_TORNEOS_max_equipos CHECK (max_equipos IN (4, 8, 16, 32))
)
GO

--Tabla INSCRIPCIONES
CREATE TABLE INSCRIPCIONES (
    idTorneo          INT NOT NULL,
    idEquipo          INT NOT NULL,
    fecha_inscripcion DATETIME2(0) NOT NULL,
    posicion_final    TINYINT,

    CONSTRAINT PK_INSCRIPCIONES PRIMARY KEY (idTorneo, idEquipo),
    CONSTRAINT FK_INSCRIPCIONES_TORNEOS FOREIGN KEY (idTorneo)
        REFERENCES TORNEOS(idTorneo) ON DELETE CASCADE,
    CONSTRAINT FK_INSCRIPCIONES_EQUIPOS FOREIGN KEY (idEquipo)
        REFERENCES EQUIPOS(idEquipo),
    CONSTRAINT CK_INSCRIPCIONES_posicion_final CHECK (posicion_final IS NULL OR posicion_final BETWEEN 1 AND 32)
)
GO


--Tabla PARTIDAS
CREATE TABLE PARTIDAS (
    idPartida         INT IDENTITY(1, 1) NOT NULL,
    idTorneo          INT NOT NULL,
    idEquipoLocal     INT NOT NULL,
    idEquipoVisitante INT NOT NULL,
    fase              VARCHAR(15) NOT NULL,
    inicio            DATE NOT NULL,
    puntos_local      TINYINT,
    puntos_visitante  TINYINT,

    CONSTRAINT PK_PARTIDAS PRIMARY KEY (idPartida),
    CONSTRAINT FK_PARTIDAS_TORNEOS FOREIGN KEY (idTorneo)
        REFERENCES TORNEOS(idTorneo),
    CONSTRAINT FK_PARTIDAS_EQUIPOS_local FOREIGN KEY (idEquipoLocal)
        REFERENCES EQUIPOS(idEquipo),
    CONSTRAINT FK_PARTIDAS_EQUIPOS_visitante FOREIGN KEY (idEquipoVisitante)
        REFERENCES EQUIPOS(idEquipo),
    CONSTRAINT CK_PARTIDAS_fase CHECK (fase IN ('Grupos', 'Cuartos', 'Semifinal', 'Final')),
    CONSTRAINT CK_PARTIDAS_equipos CHECK (idEquipoLocal <> idEquipoVisitante)
)
GO

--Tabla PATROCINIOS
CREATE TABLE PATROCINIOS (
    idPatrocinador INT NOT NULL,
    idEquipo       INT NOT NULL,
    idTorneo       INT NOT NULL,
    importe        DECIMAL(9, 2) NOT NULL,

    CONSTRAINT PK_PATROCINIOS PRIMARY KEY (idPatrocinador, idEquipo, idTorneo),
    CONSTRAINT FK_PATROCINIOS_PATROCINADORES FOREIGN KEY (idPatrocinador)
        REFERENCES PATROCINADORES(idPatrocinador),
    CONSTRAINT FK_PATROCINIOS_EQUIPOS FOREIGN KEY (idEquipo)
        REFERENCES EQUIPOS(idEquipo),
    CONSTRAINT FK_PATROCINIOS_TORNEOS FOREIGN KEY (idTorneo)
        REFERENCES TORNEOS(idTorneo),
    CONSTRAINT CK_PATROCINIOS_importe CHECK (importe > 0)
)
GO

ALTER TABLE EQUIPOS
ADD idCapitan UNIQUEIDENTIFIER
GO

ALTER TABLE JUGADORES
ADD canal_twitch VARCHAR(50)
GO

ALTER TABLE TORNEOS
ADD streaming BIT NOT NULL
GO

ALTER TABLE PARTIDAS
ADD duracion_min SMALLINT,
    idMvp UNIQUEIDENTIFIER
GO

ALTER TABLE EQUIPOS
ADD CONSTRAINT FK_EQUIPOS_JUGADORES_capitan FOREIGN KEY (idCapitan)
    REFERENCES JUGADORES(idJugador)
GO

ALTER TABLE PARTIDAS
ADD CONSTRAINT FK_PARTIDAS_JUGADORES_idmvp FOREIGN KEY (idMvp)
    REFERENCES JUGADORES(idJugador)
GO

ALTER TABLE PARTIDAS
ADD CONSTRAINT CK_PARTIDAS_resultado CHECK (
    (puntos_local IS NULL AND puntos_visitante IS NULL)
    OR (puntos_local IS NOT NULL AND puntos_visitante IS NOT NULL)
)
GO

ALTER TABLE JUGADORES
ADD CONSTRAINT AK_JUGADORES_canal_twitch UNIQUE (canal_twitch)
GO

ALTER TABLE JUGADORES
ALTER COLUMN nickname VARCHAR(30) NOT NULL;
GO

ALTER TABLE JUGADORES
ALTER COLUMN apellidos VARCHAR(60) NOT NULL;
GO

ALTER TABLE PARTIDAS
ALTER COLUMN inicio DATETIME2(0) NOT NULL;
GO

ALTER TABLE VIDEOJUEGOS
ALTER COLUMN desarrolladora VARCHAR(80) NOT NULL;
GO

ALTER TABLE TORNEOS
DROP CONSTRAINT CK_TORNEOS_premio;
GO

ALTER TABLE TORNEOS
ALTER COLUMN premio DECIMAL(10, 2) NOT NULL;
GO

ALTER TABLE TORNEOS
ADD CONSTRAINT CK_TORNEOS_premio CHECK (premio >= 0);
GO

ALTER TABLE VIDEOJUEGOS
DROP CONSTRAINT CK_VIDEOJUEGOS_genero;
GO

ALTER TABLE VIDEOJUEGOS
ADD CONSTRAINT CK_VIDEOJUEGOS_genero CHECK (genero IN ('MOBA', 'FPS', 'Battle Royale', 'Deportes', 'Lucha', 'Estrategia', 'Carreras'));
GO

ALTER TABLE JUGADORES
DROP CONSTRAINT AK_JUGADORES_canal_twitch;
GO

CREATE INDEX IX_JUGADORES_ape_nom
ON JUGADORES (apellidos, nombre);
GO

CREATE INDEX IX_JUGADORES_idEquipo
ON JUGADORES (idEquipo);
GO

CREATE INDEX IX_PARTIDAS_idTorneo
ON PARTIDAS (idTorneo);
GO