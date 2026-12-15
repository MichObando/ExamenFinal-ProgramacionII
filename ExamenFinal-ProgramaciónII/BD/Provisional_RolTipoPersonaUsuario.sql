-- Provisional: Rol, Tipo, Persona y Usuario.

IF DB_ID('ExamenDB') IS NULL
    CREATE DATABASE ExamenDB;
GO

USE ExamenDB;
GO

SET ANSI_NULLS ON;
SET QUOTED_IDENTIFIER ON;
GO

CREATE TABLE Rol
(
    idRol       INT IDENTITY PRIMARY KEY,
    descripcion NVARCHAR(30) NOT NULL UNIQUE
);
GO

CREATE TABLE Tipo
(
    idTipo      INT IDENTITY PRIMARY KEY,
    descripcion NVARCHAR(50) NOT NULL UNIQUE
);
GO

CREATE TABLE Persona
(
    idPersona INT IDENTITY PRIMARY KEY,
    nombre    NVARCHAR(100) NOT NULL,
    telefono  NVARCHAR(15) NULL,
    idTipo    INT NOT NULL FOREIGN KEY REFERENCES Tipo(idTipo)
);
GO

-- La clave se guarda con hash SHA2_256 y sal.
CREATE TABLE Usuario
(
    idUsuario INT IDENTITY PRIMARY KEY,
    correo    NVARCHAR(100) NOT NULL UNIQUE,
    claveHash VARBINARY(32) NOT NULL,
    sal       VARBINARY(16) NOT NULL,
    idPersona INT NOT NULL UNIQUE FOREIGN KEY REFERENCES Persona(idPersona),
    idRol     INT NOT NULL FOREIGN KEY REFERENCES Rol(idRol),
    activo    BIT NOT NULL DEFAULT 1
);
GO

CREATE OR ALTER PROCEDURE sp_RolListar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idRol, descripcion FROM Rol ORDER BY descripcion;
END;
GO

CREATE OR ALTER PROCEDURE sp_RolGuardar
    @idRol       INT,
    @descripcion NVARCHAR(30)
AS
BEGIN
    SET NOCOUNT ON;
    SET @descripcion = LTRIM(RTRIM(@descripcion));
    IF @descripcion IS NULL OR @descripcion = N''
        THROW 50101, 'El nombre del rol es obligatorio.', 1;
    IF EXISTS (SELECT 1 FROM Rol WHERE descripcion = @descripcion AND idRol <> @idRol)
        THROW 50102, 'Ya existe un rol con ese nombre.', 1;

    IF @idRol = 0
    BEGIN
        INSERT INTO Rol (descripcion) VALUES (@descripcion);
        SET @idRol = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE Rol SET descripcion = @descripcion WHERE idRol = @idRol;
        IF @@ROWCOUNT = 0
            THROW 50103, 'El rol no existe.', 1;
    END

    SELECT @idRol;
END;
GO

CREATE OR ALTER PROCEDURE sp_RolEliminar
    @idRol INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Usuario WHERE idRol = @idRol)
        THROW 50104, 'El rol está asignado a usuarios; no se puede eliminar.', 1;

    DELETE FROM Rol WHERE idRol = @idRol;
END;
GO

CREATE OR ALTER PROCEDURE sp_TipoListar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT idTipo, descripcion FROM Tipo ORDER BY descripcion;
END;
GO

CREATE OR ALTER PROCEDURE sp_TipoGuardar
    @idTipo      INT,
    @descripcion NVARCHAR(50)
AS
BEGIN
    SET NOCOUNT ON;
    SET @descripcion = LTRIM(RTRIM(@descripcion));
    IF @descripcion IS NULL OR @descripcion = N''
        THROW 50111, 'El nombre del tipo es obligatorio.', 1;
    IF EXISTS (SELECT 1 FROM Tipo WHERE descripcion = @descripcion AND idTipo <> @idTipo)
        THROW 50112, 'Ya existe un tipo con ese nombre.', 1;

    IF @idTipo = 0
    BEGIN
        INSERT INTO Tipo (descripcion) VALUES (@descripcion);
        SET @idTipo = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE Tipo SET descripcion = @descripcion WHERE idTipo = @idTipo;
        IF @@ROWCOUNT = 0
            THROW 50113, 'El tipo no existe.', 1;
    END

    SELECT @idTipo;
END;
GO

CREATE OR ALTER PROCEDURE sp_TipoEliminar
    @idTipo INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Persona WHERE idTipo = @idTipo)
        THROW 50114, 'Hay personas con ese tipo; no se puede eliminar.', 1;

    DELETE FROM Tipo WHERE idTipo = @idTipo;
END;
GO

CREATE OR ALTER PROCEDURE sp_PersonaListar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT p.idPersona, p.nombre, p.telefono, p.idTipo, t.descripcion AS tipo
    FROM Persona p
    INNER JOIN Tipo t ON t.idTipo = p.idTipo
    ORDER BY p.nombre;
END;
GO

CREATE OR ALTER PROCEDURE sp_PersonaGuardar
    @idPersona INT,
    @nombre    NVARCHAR(100),
    @telefono  NVARCHAR(15),
    @idTipo    INT
AS
BEGIN
    SET NOCOUNT ON;
    SET @nombre = LTRIM(RTRIM(@nombre));
    SET @telefono = NULLIF(LTRIM(RTRIM(@telefono)), N'');
    IF @nombre IS NULL OR @nombre = N''
        THROW 50121, 'El nombre es obligatorio.', 1;
    IF NOT EXISTS (SELECT 1 FROM Tipo WHERE idTipo = @idTipo)
        THROW 50122, 'Seleccione un tipo válido.', 1;

    IF @idPersona = 0
    BEGIN
        INSERT INTO Persona (nombre, telefono, idTipo) VALUES (@nombre, @telefono, @idTipo);
        SET @idPersona = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        UPDATE Persona SET nombre = @nombre, telefono = @telefono, idTipo = @idTipo
        WHERE idPersona = @idPersona;
        IF @@ROWCOUNT = 0
            THROW 50123, 'La persona no existe.', 1;
    END

    SELECT @idPersona;
END;
GO

CREATE OR ALTER PROCEDURE sp_PersonaEliminar
    @idPersona INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Usuario WHERE idPersona = @idPersona)
        THROW 50124, 'La persona tiene un usuario; elimine primero el usuario.', 1;

    DELETE FROM Persona WHERE idPersona = @idPersona;
END;
GO

CREATE OR ALTER PROCEDURE sp_UsuarioListar
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.idUsuario, u.correo, u.idPersona, p.nombre, u.idRol, r.descripcion AS rol, u.activo
    FROM Usuario u
    INNER JOIN Persona p ON p.idPersona = u.idPersona
    INNER JOIN Rol r ON r.idRol = u.idRol
    ORDER BY u.correo;
END;
GO

CREATE OR ALTER PROCEDURE sp_UsuarioObtener
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.idUsuario, u.correo, u.idPersona, p.nombre, u.idRol, r.descripcion AS rol, u.activo
    FROM Usuario u
    INNER JOIN Persona p ON p.idPersona = u.idPersona
    INNER JOIN Rol r ON r.idRol = u.idRol
    WHERE u.idUsuario = @idUsuario;
END;
GO

-- Si @clave viene vacía se conserva la actual.
CREATE OR ALTER PROCEDURE sp_UsuarioGuardar
    @idUsuario INT,
    @correo    NVARCHAR(100),
    @clave     NVARCHAR(100),
    @idPersona INT,
    @idRol     INT,
    @activo    BIT
AS
BEGIN
    SET NOCOUNT ON;
    SET @correo = LOWER(LTRIM(RTRIM(@correo)));
    IF @correo IS NULL OR @correo = N''
        THROW 50131, 'El correo es obligatorio.', 1;
    IF EXISTS (SELECT 1 FROM Usuario WHERE correo = @correo AND idUsuario <> @idUsuario)
        THROW 50132, 'Ese correo ya está registrado.', 1;
    IF EXISTS (SELECT 1 FROM Usuario WHERE idPersona = @idPersona AND idUsuario <> @idUsuario)
        THROW 50133, 'Esa persona ya tiene un usuario.', 1;
    IF NOT EXISTS (SELECT 1 FROM Persona WHERE idPersona = @idPersona)
        THROW 50134, 'Seleccione una persona válida.', 1;
    IF NOT EXISTS (SELECT 1 FROM Rol WHERE idRol = @idRol)
        THROW 50135, 'Seleccione un rol válido.', 1;

    DECLARE @sal VARBINARY(16) = CAST(NEWID() AS VARBINARY(16));

    IF @idUsuario = 0
    BEGIN
        IF @clave IS NULL OR LEN(@clave) < 6
            THROW 50136, 'La clave debe tener al menos 6 caracteres.', 1;

        INSERT INTO Usuario (correo, claveHash, sal, idPersona, idRol, activo)
        VALUES (@correo, HASHBYTES('SHA2_256', @sal + CAST(@clave AS VARBINARY(200))), @sal, @idPersona, @idRol, @activo);
        SET @idUsuario = SCOPE_IDENTITY();
    END
    ELSE
    BEGIN
        IF @clave IS NOT NULL AND @clave <> N'' AND LEN(@clave) < 6
            THROW 50136, 'La clave debe tener al menos 6 caracteres.', 1;

        UPDATE Usuario
        SET correo = @correo, idPersona = @idPersona, idRol = @idRol, activo = @activo
        WHERE idUsuario = @idUsuario;
        IF @@ROWCOUNT = 0
            THROW 50137, 'El usuario no existe.', 1;

        IF @clave IS NOT NULL AND @clave <> N''
            UPDATE Usuario
            SET sal = @sal, claveHash = HASHBYTES('SHA2_256', @sal + CAST(@clave AS VARBINARY(200)))
            WHERE idUsuario = @idUsuario;
    END

    SELECT @idUsuario;
END;
GO

CREATE OR ALTER PROCEDURE sp_UsuarioEliminar
    @idUsuario INT
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (SELECT 1 FROM Intento WHERE idUsuario = @idUsuario)
        THROW 50138, 'El usuario tiene exámenes registrados; desactívelo en lugar de eliminarlo.', 1;

    DELETE FROM Usuario WHERE idUsuario = @idUsuario;
END;
GO

CREATE OR ALTER PROCEDURE sp_UsuarioLogin
    @correo NVARCHAR(100),
    @clave  NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT u.idUsuario, u.correo, u.idPersona, p.nombre, u.idRol, r.descripcion AS rol, u.activo
    FROM Usuario u
    INNER JOIN Persona p ON p.idPersona = u.idPersona
    INNER JOIN Rol r ON r.idRol = u.idRol
    WHERE u.correo = LOWER(LTRIM(RTRIM(@correo)))
      AND u.activo = 1
      AND u.claveHash = HASHBYTES('SHA2_256', u.sal + CAST(@clave AS VARBINARY(200)));
END;
GO

-- Datos iniciales

INSERT INTO Rol (descripcion) VALUES (N'Administrador'), (N'Estudiante');
INSERT INTO Tipo (descripcion) VALUES (N'Docente'), (N'Estudiante');
INSERT INTO Persona (nombre, telefono, idTipo) VALUES
(N'Administrador del sistema', N'22220000', 1),
(N'Estudiante de prueba', N'88880000', 2);
GO

EXEC sp_UsuarioGuardar 0, N'admin@uh.com', N'Admin123*', 1, 1, 1;
EXEC sp_UsuarioGuardar 0, N'estudiante@uh.com', N'Estudiante123*', 2, 2, 1;
GO
