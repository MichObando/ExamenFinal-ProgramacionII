-- Pregunta, Respuesta, Intento y RespuestaIntento. Va después de crear Usuario.

USE ExamenDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Pregunta
(
    idPregunta  INT IDENTITY PRIMARY KEY,
    descripcion NVARCHAR(300) NOT NULL,
    activa      BIT NOT NULL DEFAULT 1
);
GO

CREATE TABLE Respuesta
(
    idRespuesta INT IDENTITY PRIMARY KEY,
    idPregunta  INT NOT NULL FOREIGN KEY REFERENCES Pregunta(idPregunta),
    descripcion NVARCHAR(200) NOT NULL,
    correcta    BIT NOT NULL DEFAULT 0
);
GO

-- Solo una respuesta correcta por pregunta.
CREATE UNIQUE INDEX UX_Respuesta_UnaCorrecta ON Respuesta(idPregunta) WHERE correcta = 1;
GO

CREATE TABLE Intento
(
    idIntento  INT IDENTITY PRIMARY KEY,
    idUsuario  INT NOT NULL FOREIGN KEY REFERENCES Usuario(idUsuario),
    fecha      DATETIME NOT NULL DEFAULT GETDATE(),
    fechaFin   DATETIME NULL,
    nota       DECIMAL(5,2) NULL CHECK (nota >= 0 AND nota <= 100),
    finalizado BIT NOT NULL DEFAULT 0
);
GO

-- El orden de las preguntas se guarda al iniciar el intento.
CREATE TABLE RespuestaIntento
(
    idIntento   INT NOT NULL FOREIGN KEY REFERENCES Intento(idIntento),
    idPregunta  INT NOT NULL FOREIGN KEY REFERENCES Pregunta(idPregunta),
    orden       INT NOT NULL,
    idRespuesta INT NULL FOREIGN KEY REFERENCES Respuesta(idRespuesta),
    PRIMARY KEY (idIntento, idPregunta),
    UNIQUE (idIntento, orden)
);
GO

CREATE OR ALTER PROCEDURE sp_PreguntaListar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idPregunta, descripcion
    FROM Pregunta
    WHERE activa = 1
    ORDER BY idPregunta;
END;
GO

CREATE OR ALTER PROCEDURE sp_PreguntaGuardar
    @idPregunta  INT,
    @descripcion NVARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;
    SET @descripcion = LTRIM(RTRIM(@descripcion));
    IF @descripcion IS NULL OR @descripcion = N''
        THROW 50001, 'La pregunta es obligatoria.', 1;

    IF @idPregunta = 0
    BEGIN
        INSERT INTO Pregunta (descripcion) VALUES (@descripcion);
        SET @idPregunta = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE Pregunta SET descripcion = @descripcion
        WHERE idPregunta = @idPregunta AND activa = 1;
        IF @@ROWCOUNT = 0
            THROW 50002, 'La pregunta no existe.', 1;
    END

    SELECT @idPregunta;
END;
GO

-- Solo se oculta para no dañar los intentos anteriores.
CREATE OR ALTER PROCEDURE sp_PreguntaEliminar
    @idPregunta INT
AS
BEGIN
    SET NOCOUNT ON;
    UPDATE Pregunta SET activa = 0 WHERE idPregunta = @idPregunta;
END;
GO

CREATE OR ALTER PROCEDURE sp_RespuestaListar
    @idPregunta INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idRespuesta, idPregunta, descripcion, correcta
    FROM Respuesta
    WHERE idPregunta = @idPregunta
    ORDER BY idRespuesta;
END;
GO

CREATE OR ALTER PROCEDURE sp_RespuestaGuardar
    @idRespuesta INT,
    @idPregunta  INT,
    @descripcion NVARCHAR(200),
    @correcta    BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    SET @descripcion = LTRIM(RTRIM(@descripcion));
    IF @descripcion IS NULL OR @descripcion = N''
        THROW 50003, 'La respuesta es obligatoria.', 1;
    IF NOT EXISTS (SELECT 1 FROM Pregunta WHERE idPregunta = @idPregunta AND activa = 1)
        THROW 50002, 'La pregunta no existe.', 1;

    BEGIN TRANSACTION;

    IF @correcta = 1
        UPDATE Respuesta SET correcta = 0
        WHERE idPregunta = @idPregunta AND idRespuesta <> @idRespuesta;

    IF @idRespuesta = 0
        INSERT INTO Respuesta (idPregunta, descripcion, correcta)
        VALUES (@idPregunta, @descripcion, @correcta);
    ELSE
    BEGIN
        UPDATE Respuesta SET descripcion = @descripcion, correcta = @correcta
        WHERE idRespuesta = @idRespuesta AND idPregunta = @idPregunta;
        IF @@ROWCOUNT = 0
            THROW 50004, 'La respuesta no existe.', 1;
    END

    COMMIT;
END;
GO

CREATE OR ALTER PROCEDURE sp_RespuestaEliminar
    @idRespuesta INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM RespuestaIntento WHERE idRespuesta = @idRespuesta)
        THROW 50005, 'Esa respuesta ya fue elegida en un examen; se puede editar pero no eliminar.', 1;

    DELETE FROM Respuesta WHERE idRespuesta = @idRespuesta;
END;
GO

CREATE OR ALTER PROCEDURE sp_IntentoIniciar
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    IF NOT EXISTS (SELECT 1 FROM Usuario WHERE idUsuario = @idUsuario AND activo = 1)
        THROW 50006, 'El usuario no existe.', 1;

    DECLARE @idIntento INT;

    BEGIN TRANSACTION;

    INSERT INTO Intento (idUsuario) VALUES (@idUsuario);
    SET @idIntento = SCOPE_IDENTITY();

    INSERT INTO RespuestaIntento (idIntento, idPregunta, orden)
    SELECT @idIntento, p.idPregunta, ROW_NUMBER() OVER (ORDER BY NEWID())
    FROM Pregunta p
    WHERE p.activa = 1
      AND EXISTS (SELECT 1 FROM Respuesta r WHERE r.idPregunta = p.idPregunta AND r.correcta = 1)
      AND (SELECT COUNT(*) FROM Respuesta r WHERE r.idPregunta = p.idPregunta) >= 2;

    COMMIT;

    SELECT @idIntento;
END;
GO

CREATE OR ALTER PROCEDURE sp_IntentoPreguntas
    @idIntento INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ri.idPregunta, p.descripcion, ri.idRespuesta
    FROM RespuestaIntento ri
    INNER JOIN Pregunta p ON p.idPregunta = ri.idPregunta
    WHERE ri.idIntento = @idIntento
    ORDER BY ri.orden;
END;
GO

CREATE OR ALTER PROCEDURE sp_RespuestaIntentoGuardar
    @idIntento   INT,
    @idPregunta  INT,
    @idRespuesta INT
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Intento WHERE idIntento = @idIntento AND finalizado = 0)
        THROW 50007, 'El examen ya fue finalizado.', 1;
    IF NOT EXISTS (SELECT 1 FROM Respuesta WHERE idRespuesta = @idRespuesta AND idPregunta = @idPregunta)
        THROW 50008, 'La respuesta no pertenece a esa pregunta.', 1;

    UPDATE RespuestaIntento SET idRespuesta = @idRespuesta
    WHERE idIntento = @idIntento AND idPregunta = @idPregunta;
    IF @@ROWCOUNT = 0
        THROW 50009, 'Esa pregunta no es parte del examen.', 1;
END;
GO

-- Si no recibe la nota, la calcula. Un intento finalizado ya no cambia.
CREATE OR ALTER PROCEDURE sp_IntentoFinalizar
    @idIntento INT,
    @nota      DECIMAL(5,2) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    IF NOT EXISTS (SELECT 1 FROM Intento WHERE idIntento = @idIntento AND finalizado = 0)
        RETURN;

    IF @nota IS NULL
        SELECT @nota = CAST(100.0 * SUM(CASE WHEN r.correcta = 1 THEN 1 ELSE 0 END) / COUNT(*) AS DECIMAL(5,2))
        FROM RespuestaIntento ri
        LEFT JOIN Respuesta r ON r.idRespuesta = ri.idRespuesta
        WHERE ri.idIntento = @idIntento;

    IF @nota < 0 OR @nota > 100
        THROW 50010, 'La nota debe estar entre 0 y 100.', 1;

    UPDATE Intento
    SET nota = ISNULL(@nota, 0), finalizado = 1, fechaFin = GETDATE()
    WHERE idIntento = @idIntento AND finalizado = 0;
END;
GO

CREATE OR ALTER PROCEDURE sp_IntentoResultado
    @idIntento INT,
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT i.fecha,
           i.nota,
           p.descripcion AS pregunta,
           ISNULL(elegida.descripcion, N'(Sin contestar)') AS suRespuesta,
           correcta.descripcion AS respuestaCorrecta,
           CAST(CASE WHEN elegida.correcta = 1 THEN 1 ELSE 0 END AS BIT) AS acerto
    FROM Intento i
    INNER JOIN RespuestaIntento ri ON ri.idIntento = i.idIntento
    INNER JOIN Pregunta p ON p.idPregunta = ri.idPregunta
    LEFT JOIN Respuesta elegida ON elegida.idRespuesta = ri.idRespuesta
    LEFT JOIN Respuesta correcta ON correcta.idPregunta = ri.idPregunta AND correcta.correcta = 1
    WHERE i.idIntento = @idIntento
      AND i.finalizado = 1
      AND (i.idUsuario = @idUsuario
           OR EXISTS (SELECT 1 FROM Usuario u
                      INNER JOIN Rol r ON r.idRol = u.idRol
                      WHERE u.idUsuario = @idUsuario AND r.descripcion = N'Administrador'))
    ORDER BY ri.orden;
END;
GO

CREATE OR ALTER PROCEDURE sp_IntentoHistorial
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    DECLARE @esAdmin BIT = 0;
    IF EXISTS (SELECT 1 FROM Usuario u
               INNER JOIN Rol r ON r.idRol = u.idRol
               WHERE u.idUsuario = @idUsuario AND r.descripcion = N'Administrador')
        SET @esAdmin = 1;

    SELECT i.idIntento, i.fecha, i.nota, u.correo
    FROM Intento i
    INNER JOIN Usuario u ON u.idUsuario = i.idUsuario
    WHERE i.finalizado = 1
      AND (i.idUsuario = @idUsuario OR @esAdmin = 1)
    ORDER BY i.fecha DESC;
END;
GO

-- Banco de 20 preguntas

DECLARE @p INT;

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál ciclo se ejecuta al menos una vez aunque la condición sea falsa?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'for', 0), (@p, N'while', 0), (@p, N'do while', 1), (@p, N'foreach', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'En programación orientada a objetos, ¿qué es la herencia?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Ocultar los atributos de una clase', 0), (@p, N'Que una clase reutilice los miembros de otra clase', 1),
(@p, N'Tener varios métodos con el mismo nombre', 0), (@p, N'Crear muchos objetos de una clase', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Qué es una llave primaria (primary key)?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Una columna que relaciona dos tablas', 0), (@p, N'La contraseña de la base de datos', 0),
(@p, N'Una columna que identifica de forma única cada fila', 1), (@p, N'Un índice para ordenar los datos', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es una ventaja de usar procedimientos almacenados con parámetros?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Hacen que la base de datos ocupe menos espacio', 0), (@p, N'Evitan la inyección de SQL', 1),
(@p, N'Eliminan la necesidad de tablas', 0), (@p, N'Permiten guardar imágenes', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'En ASP.NET Web Forms, ¿qué objeto guarda información de un usuario mientras navega entre páginas?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Session', 1), (@p, N'Request', 0), (@p, N'Response', 0), (@p, N'Server', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el planeta más grande del sistema solar?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Saturno', 0), (@p, N'Júpiter', 1), (@p, N'Neptuno', 0), (@p, N'Marte', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el símbolo químico del oro?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Ag', 0), (@p, N'Or', 0), (@p, N'Au', 1), (@p, N'Go', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el animal terrestre más rápido?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'León', 0), (@p, N'Caballo', 0), (@p, N'Antílope', 0), (@p, N'Guepardo', 1);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el océano más grande del mundo?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Pacífico', 1), (@p, N'Atlántico', 0), (@p, N'Índico', 0), (@p, N'Ártico', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Quién pintó la Mona Lisa?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Miguel Ángel', 0), (@p, N'Rafael', 0), (@p, N'Leonardo da Vinci', 1), (@p, N'Pablo Picasso', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el país más grande del mundo por territorio?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Canadá', 0), (@p, N'Rusia', 1), (@p, N'China', 0), (@p, N'Estados Unidos', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuántos huesos tiene el cuerpo humano?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'186', 0), (@p, N'226', 0), (@p, N'256', 0), (@p, N'206', 1);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuántos minutos tiene una hora?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'60', 1), (@p, N'30', 0), (@p, N'100', 0), (@p, N'120', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el hueso más largo del cuerpo humano?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Tibia', 0), (@p, N'Húmero', 0), (@p, N'Fémur', 1), (@p, N'Peroné', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es la raíz cuadrada de 144?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'14', 0), (@p, N'12', 1), (@p, N'11', 0), (@p, N'16', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el continente con más población?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'África', 0), (@p, N'Europa', 0), (@p, N'América', 0), (@p, N'Asia', 1);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es la montaña más alta del mundo?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Everest', 1), (@p, N'K2', 0), (@p, N'Aconcagua', 0), (@p, N'Kilimanjaro', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Cuál es el número primo más pequeño?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'2', 1), (@p, N'1', 0), (@p, N'0', 0), (@p, N'3', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Qué órgano del cuerpo humano produce la insulina?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Hígado', 0), (@p, N'Páncreas', 1), (@p, N'Riñón', 0), (@p, N'Estómago', 0);

INSERT INTO Pregunta (descripcion) VALUES (N'¿Qué instrumento se usa para medir la presión atmosférica?');
SET @p = SCOPE_IDENTITY();
INSERT INTO Respuesta (idPregunta, descripcion, correcta) VALUES
(@p, N'Termómetro', 0), (@p, N'Anemómetro', 0), (@p, N'Barómetro', 1), (@p, N'Higrómetro', 0);
GO
