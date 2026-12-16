-- ExamenDB: script único. Se ejecuta completo en un servidor limpio.

IF DB_ID(N'ExamenDB') IS NULL
    CREATE DATABASE ExamenDB;
GO

USE ExamenDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

-- =========================================
-- TABLAS: TipoPersona, Persona, Rol, Usuario
-- =========================================

CREATE TABLE TipoPersona
(
    idTipoPersona INT IDENTITY(1,1) PRIMARY KEY,
    descripcion VARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE Persona
(
    idPersona INT IDENTITY(1,1) PRIMARY KEY,
    nombre VARCHAR(50) NOT NULL,
    telefono VARCHAR(15),
    idTipoPersona INT NOT NULL,

    FOREIGN KEY (idTipoPersona)
    REFERENCES TipoPersona(idTipoPersona)
);
GO

CREATE TABLE Rol
(
    idRol INT IDENTITY(1,1) PRIMARY KEY,
    descripcion VARCHAR(50) NOT NULL UNIQUE
);
GO

-- La clave se guarda como hash SHA-256 (64 caracteres hexadecimales), nunca en texto plano.
CREATE TABLE Usuario
(
    idUsuario INT IDENTITY(1,1) PRIMARY KEY,
    correo VARCHAR(100) NOT NULL UNIQUE,
    claveHash VARCHAR(255) NOT NULL,
    idPersona INT NOT NULL UNIQUE,
    idRol INT NOT NULL,

    FOREIGN KEY (idPersona) REFERENCES Persona(idPersona),
    FOREIGN KEY (idRol) REFERENCES Rol(idRol)
);
GO

-- =========================================
-- PROCEDIMIENTOS DE TIPO DE PERSONA
-- =========================================

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Consultar
    @Id int = NULL
AS
BEGIN
    SELECT idTipoPersona, descripcion, idTipoPersona AS Id, descripcion AS Nombre
    FROM dbo.TipoPersona
    WHERE @Id IS NULL OR idTipoPersona = @Id
    ORDER BY descripcion;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Agregar
    @Nombre nvarchar(max)
AS
BEGIN
    SET @Nombre = TRIM(@Nombre);

    IF @Nombre IS NULL OR @Nombre = '' OR LEN(@Nombre) > 30
        THROW 51005, 'El nombre debe tener entre 1 y 30 caracteres.', 1;

    IF EXISTS (SELECT 1 FROM dbo.TipoPersona WHERE descripcion = @Nombre)
        THROW 51001, 'Ese nombre ya existe.', 1;

    INSERT INTO dbo.TipoPersona (descripcion) VALUES (@Nombre);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Modificar
    @Id int,
    @Nombre nvarchar(max)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.TipoPersona WHERE idTipoPersona = @Id)
        THROW 51002, 'El registro no existe.', 1;

    SET @Nombre = TRIM(@Nombre);

    IF @Nombre IS NULL OR @Nombre = '' OR LEN(@Nombre) > 30
        THROW 51005, 'El nombre debe tener entre 1 y 30 caracteres.', 1;

    IF EXISTS (SELECT 1 FROM dbo.TipoPersona WHERE descripcion = @Nombre AND idTipoPersona <> @Id)
        THROW 51001, 'Ese nombre ya existe.', 1;

    UPDATE dbo.TipoPersona
    SET descripcion = @Nombre
    WHERE idTipoPersona = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Eliminar
    @Id int
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.TipoPersona WHERE idTipoPersona = @Id)
        THROW 51002, 'El registro no existe.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Persona WHERE idTipoPersona = @Id)
        THROW 51003, 'El tipo está asignado a una o más personas.', 1;

    DELETE FROM dbo.TipoPersona WHERE idTipoPersona = @Id;
END;
GO

-- =========================================
-- PROCEDIMIENTOS DE ROLES
-- =========================================

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Consultar
    @Id int = NULL
AS
BEGIN
    SELECT idRol, descripcion, idRol AS Id, descripcion AS Nombre,
           CAST(CASE WHEN descripcion = 'Administrador' THEN 1 ELSE 0 END AS bit) AS EsAdministrador
    FROM dbo.Rol
    WHERE @Id IS NULL OR idRol = @Id
    ORDER BY descripcion;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Agregar
    @Nombre nvarchar(max),
    @EsAdministrador bit = NULL
AS
BEGIN
    SET @Nombre = TRIM(@Nombre);

    IF @Nombre IS NULL OR @Nombre = '' OR LEN(@Nombre) > 50
        THROW 51005, 'El nombre debe tener entre 1 y 50 caracteres.', 1;

    IF (@EsAdministrador = 1 AND @Nombre <> 'Administrador')
       OR (@EsAdministrador = 0 AND @Nombre = 'Administrador')
        THROW 51005, 'Revise la casilla de administrador.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Rol WHERE descripcion = @Nombre)
        THROW 51001, 'Ese nombre ya existe.', 1;

    INSERT INTO dbo.Rol (descripcion) VALUES (@Nombre);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Modificar
    @Id int,
    @Nombre nvarchar(max),
    @EsAdministrador bit = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE idRol = @Id)
        THROW 51002, 'El registro no existe.', 1;

    SET @Nombre = TRIM(@Nombre);

    IF @Nombre IS NULL OR @Nombre = '' OR LEN(@Nombre) > 50
        THROW 51005, 'El nombre debe tener entre 1 y 50 caracteres.', 1;

    IF (@EsAdministrador = 1 AND @Nombre <> 'Administrador')
       OR (@EsAdministrador = 0 AND @Nombre = 'Administrador')
        THROW 51005, 'Revise la casilla de administrador.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Rol WHERE descripcion = @Nombre AND idRol <> @Id)
        THROW 51001, 'Ese nombre ya existe.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Rol WHERE idRol = @Id AND descripcion = 'Administrador') AND @Nombre <> 'Administrador'
        THROW 51004, 'Debe conservar el rol Administrador.', 1;

    UPDATE dbo.Rol
    SET descripcion = @Nombre
    WHERE idRol = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Eliminar
    @Id int
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Rol WHERE idRol = @Id)
        THROW 51002, 'El registro no existe.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Rol WHERE idRol = @Id AND descripcion = 'Administrador')
        THROW 51004, 'Debe conservar el rol Administrador.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Usuario WHERE idRol = @Id)
        THROW 51003, 'El rol está asignado a uno o más usuarios.', 1;

    DELETE FROM dbo.Rol WHERE idRol = @Id;
END;
GO

-- =========================================
-- PROCEDIMIENTOS DE PERSONA
-- =========================================

CREATE OR ALTER PROCEDURE sp_Persona_Listar
    @idPersona INT = NULL
AS
BEGIN
    SELECT p.idPersona, p.nombre, p.telefono,
           p.idTipoPersona, t.descripcion AS tipoPersona
    FROM Persona p
    INNER JOIN TipoPersona t
        ON p.idTipoPersona = t.idTipoPersona
    WHERE @idPersona IS NULL OR p.idPersona = @idPersona
    ORDER BY p.nombre;
END;
GO

CREATE OR ALTER PROCEDURE sp_Persona_Insertar
    @nombre VARCHAR(50),
    @telefono VARCHAR(15),
    @idTipoPersona INT
AS
BEGIN
    INSERT INTO Persona (nombre, telefono, idTipoPersona)
    VALUES (@nombre, NULLIF(@telefono, ''), @idTipoPersona);
END;
GO

CREATE OR ALTER PROCEDURE sp_Persona_Modificar
    @idPersona INT,
    @nombre VARCHAR(50),
    @telefono VARCHAR(15),
    @idTipoPersona INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Persona WHERE idPersona = @idPersona)
        THROW 51002, 'El registro no existe.', 1;

    UPDATE Persona
    SET nombre = @nombre,
        telefono = NULLIF(@telefono, ''),
        idTipoPersona = @idTipoPersona
    WHERE idPersona = @idPersona;
END;
GO

CREATE OR ALTER PROCEDURE sp_Persona_Eliminar
    @idPersona INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Persona WHERE idPersona = @idPersona)
        THROW 51002, 'El registro no existe.', 1;

    IF EXISTS (SELECT 1 FROM Usuario WHERE idPersona = @idPersona)
        THROW 51003, 'La persona tiene un usuario registrado.', 1;

    DELETE FROM Persona
    WHERE idPersona = @idPersona;
END;
GO

-- =========================================
-- PROCEDIMIENTOS DE USUARIO
-- =========================================

CREATE OR ALTER PROCEDURE sp_Usuario_Listar
    @idUsuario INT = NULL
AS
BEGIN
    SELECT u.idUsuario, u.correo, u.idPersona, u.idRol,
           p.nombre, r.descripcion AS rol,
           CAST(CASE WHEN r.descripcion = 'Administrador' THEN 1 ELSE 0 END AS bit) AS esAdministrador
    FROM Usuario u
    INNER JOIN Persona p ON p.idPersona = u.idPersona
    INNER JOIN Rol r ON r.idRol = u.idRol
    WHERE @idUsuario IS NULL OR u.idUsuario = @idUsuario
    ORDER BY u.correo;
END;
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Insertar
    @correo VARCHAR(100),
    @claveHash VARCHAR(255),
    @idPersona INT,
    @idRol INT
AS
BEGIN
    IF EXISTS (SELECT 1 FROM Usuario WHERE correo = @correo)
        THROW 52001, 'Ese correo ya está registrado.', 1;

    IF EXISTS (SELECT 1 FROM Usuario WHERE idPersona = @idPersona)
        THROW 52002, 'Esa persona ya tiene un usuario.', 1;

    INSERT INTO Usuario (correo, claveHash, idPersona, idRol)
    VALUES (@correo, @claveHash, @idPersona, @idRol);
END;
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Modificar
    @idUsuario INT,
    @correo VARCHAR(100),
    @claveHash VARCHAR(255),
    @idPersona INT,
    @idRol INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Usuario WHERE idUsuario = @idUsuario)
        THROW 51002, 'El registro no existe.', 1;

    IF EXISTS (SELECT 1 FROM Usuario WHERE correo = @correo AND idUsuario <> @idUsuario)
        THROW 52001, 'Ese correo ya está registrado.', 1;

    IF EXISTS (SELECT 1 FROM Usuario WHERE idPersona = @idPersona AND idUsuario <> @idUsuario)
        THROW 52002, 'Esa persona ya tiene un usuario.', 1;

    IF NOT EXISTS (SELECT 1 FROM Rol WHERE idRol = @idRol AND descripcion = 'Administrador')
       AND NOT EXISTS (SELECT 1 FROM Usuario u INNER JOIN Rol r ON r.idRol = u.idRol
                       WHERE r.descripcion = 'Administrador' AND u.idUsuario <> @idUsuario)
        THROW 52003, 'Debe existir al menos un usuario administrador.', 1;

    UPDATE Usuario
    SET correo = @correo,
        claveHash = ISNULL(NULLIF(@claveHash, ''), claveHash),
        idPersona = @idPersona,
        idRol = @idRol
    WHERE idUsuario = @idUsuario;
END;
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Eliminar
    @idUsuario INT
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Usuario WHERE idUsuario = @idUsuario)
        THROW 51002, 'El registro no existe.', 1;

    IF EXISTS (SELECT 1 FROM Intento WHERE idUsuario = @idUsuario)
        THROW 51003, 'El usuario tiene exámenes registrados.', 1;

    IF NOT EXISTS (SELECT 1 FROM Usuario u INNER JOIN Rol r ON r.idRol = u.idRol
                   WHERE r.descripcion = 'Administrador' AND u.idUsuario <> @idUsuario)
        THROW 52003, 'Debe existir al menos un usuario administrador.', 1;

    DELETE FROM Usuario
    WHERE idUsuario = @idUsuario;
END;
GO

CREATE OR ALTER PROCEDURE sp_Usuario_Login
    @correo VARCHAR(100),
    @claveHash VARCHAR(255)
AS
BEGIN
    SELECT u.idUsuario, u.correo, u.idPersona, u.idRol,
           p.nombre, r.descripcion AS rol,
           CAST(CASE WHEN r.descripcion = 'Administrador' THEN 1 ELSE 0 END AS bit) AS esAdministrador
    FROM Usuario u
    INNER JOIN Persona p ON p.idPersona = u.idPersona
    INNER JOIN Rol r ON r.idRol = u.idRol
    WHERE u.correo = @correo
      AND u.claveHash = @claveHash;
END;
GO

-- =========================================
-- DATOS INICIALES
-- =========================================

INSERT INTO TipoPersona (descripcion)
VALUES ('Estudiante'), ('Profesor'), ('Administrativo');

INSERT INTO Rol (descripcion)
VALUES ('Administrador'), ('Estudiante');

INSERT INTO Persona (nombre, telefono, idTipoPersona)
VALUES
('Juan Ramirez', '123456', 1),
('Sofia Perez', '888888', 2);

-- Claves: Sofia2026* y Juan2026*
INSERT INTO Usuario (correo, claveHash, idPersona, idRol)
VALUES
('sofia.perez@uh.com', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Sofia2026*'), 2), 2, 1),
('juan.ramirez@uh.com', CONVERT(VARCHAR(64), HASHBYTES('SHA2_256', 'Juan2026*'), 2), 1, 2);
GO

-- =========================================
-- PREGUNTAS, RESPUESTAS E INTENTOS
-- =========================================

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

    IF EXISTS (SELECT 1 FROM Pregunta WHERE descripcion = @descripcion AND activa = 1 AND idPregunta <> @idPregunta)
        THROW 50011, 'Ya existe una pregunta con ese texto.', 1;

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
    UPDATE Pregunta SET activa = 0 WHERE idPregunta = @idPregunta AND activa = 1;
    IF @@ROWCOUNT = 0
        THROW 50002, 'La pregunta no existe.', 1;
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
    IF NOT EXISTS (SELECT 1 FROM Usuario WHERE idUsuario = @idUsuario)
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
