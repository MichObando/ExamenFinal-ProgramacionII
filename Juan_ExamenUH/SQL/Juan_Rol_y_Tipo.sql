IF DB_ID(N'Examen') IS NULL
    CREATE DATABASE [Examen];
GO
USE [Examen];
GO

IF OBJECT_ID(N'dbo.Tipo', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Tipo
    (
        idTipo int IDENTITY(1,1) PRIMARY KEY,
        descripcion varchar(30) NOT NULL UNIQUE
    );
END;

IF OBJECT_ID(N'dbo.Roles', N'U') IS NULL
BEGIN
    CREATE TABLE dbo.Roles
    (
        idRol int IDENTITY(1,1) PRIMARY KEY,
        Descripcion varchar(50) NOT NULL UNIQUE
    );
END;
GO

IF NOT EXISTS (SELECT 1 FROM dbo.Tipo WHERE descripcion = 'Estudiante')
    INSERT INTO dbo.Tipo (descripcion) VALUES ('Estudiante');

IF NOT EXISTS (SELECT 1 FROM dbo.Tipo WHERE descripcion = 'Profesor')
    INSERT INTO dbo.Tipo (descripcion) VALUES ('Profesor');

IF NOT EXISTS (SELECT 1 FROM dbo.Tipo WHERE descripcion = 'Administrativo')
    INSERT INTO dbo.Tipo (descripcion) VALUES ('Administrativo');

IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE Descripcion = 'Administrador')
    INSERT INTO dbo.Roles (Descripcion) VALUES ('Administrador');

IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE Descripcion = 'Estudiante')
    INSERT INTO dbo.Roles (Descripcion) VALUES ('Estudiante');
GO

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Consultar
    @Id int = NULL
AS
BEGIN
    SELECT idTipo, descripcion, idTipo AS Id, descripcion AS Nombre
    FROM dbo.Tipo
    WHERE @Id IS NULL OR idTipo = @Id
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

    IF EXISTS (SELECT 1 FROM dbo.Tipo WHERE descripcion = @Nombre)
        THROW 51001, 'Ese nombre ya existe.', 1;

    INSERT INTO dbo.Tipo (descripcion) VALUES (@Nombre);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Modificar
    @Id int,
    @Nombre nvarchar(max)
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Tipo WHERE idTipo = @Id)
        THROW 51002, 'El registro no existe.', 1;

    SET @Nombre = TRIM(@Nombre);

    IF @Nombre IS NULL OR @Nombre = '' OR LEN(@Nombre) > 30
        THROW 51005, 'El nombre debe tener entre 1 y 30 caracteres.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Tipo WHERE descripcion = @Nombre AND idTipo <> @Id)
        THROW 51001, 'Ese nombre ya existe.', 1;

    UPDATE dbo.Tipo
    SET descripcion = @Nombre
    WHERE idTipo = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_TipoPersona_Eliminar
    @Id int
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Tipo WHERE idTipo = @Id)
        THROW 51002, 'El registro no existe.', 1;

    DELETE FROM dbo.Tipo WHERE idTipo = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Consultar
    @Id int = NULL
AS
BEGIN
    SELECT idRol, Descripcion, idRol AS Id, Descripcion AS Nombre,
           CAST(CASE WHEN Descripcion = 'Administrador' THEN 1 ELSE 0 END AS bit) AS EsAdministrador
    FROM dbo.Roles
    WHERE @Id IS NULL OR idRol = @Id
    ORDER BY Descripcion;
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

    IF EXISTS (SELECT 1 FROM dbo.Roles WHERE Descripcion = @Nombre)
        THROW 51001, 'Ese nombre ya existe.', 1;

    INSERT INTO dbo.Roles (Descripcion) VALUES (@Nombre);
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Modificar
    @Id int,
    @Nombre nvarchar(max),
    @EsAdministrador bit = NULL
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE idRol = @Id)
        THROW 51002, 'El registro no existe.', 1;

    SET @Nombre = TRIM(@Nombre);

    IF @Nombre IS NULL OR @Nombre = '' OR LEN(@Nombre) > 50
        THROW 51005, 'El nombre debe tener entre 1 y 50 caracteres.', 1;

    IF (@EsAdministrador = 1 AND @Nombre <> 'Administrador')
       OR (@EsAdministrador = 0 AND @Nombre = 'Administrador')
        THROW 51005, 'Revise la casilla de administrador.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Roles WHERE Descripcion = @Nombre AND idRol <> @Id)
        THROW 51001, 'Ese nombre ya existe.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Roles WHERE idRol = @Id AND Descripcion = 'Administrador') AND @Nombre <> 'Administrador'
        THROW 51004, 'Debe conservar el rol Administrador.', 1;

    UPDATE dbo.Roles
    SET Descripcion = @Nombre
    WHERE idRol = @Id;
END;
GO

CREATE OR ALTER PROCEDURE dbo.usp_Roles_Eliminar
    @Id int
AS
BEGIN
    IF NOT EXISTS (SELECT 1 FROM dbo.Roles WHERE idRol = @Id)
        THROW 51002, 'El registro no existe.', 1;

    IF EXISTS (SELECT 1 FROM dbo.Roles WHERE idRol = @Id AND Descripcion = 'Administrador')
        THROW 51004, 'Debe conservar el rol Administrador.', 1;

    DELETE FROM dbo.Roles WHERE idRol = @Id;
END;
GO
