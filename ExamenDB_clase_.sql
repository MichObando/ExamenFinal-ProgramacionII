


create database ExamenUh
go

use ExamenUh
go

create table Pregunta
(
 idPregunta int identity primary key,
 descripcion varchar(100) not null 
)

insert into Pregunta (descripcion) values ('La suma de 2 + 2'),
                                          ('Colon descubrio America')
select * from Pregunta 

create table Respuesta 
(
  idRespuesta int identity primary key,
  idPreguntas int Foreign key references Pregunta(idPregunta),
  descripcion varchar(100) not null,
  correcta bit not null
)

insert into Respuesta (idPregunta, descripcion, correcta),
values (1, '2+2= 1',0)
       (1, '2+2= 2',0)
	   (1, '2+2= 3',0)
	   (1, '2+2= 4',1)
	   (2, 'si', 1)
	   (2, 'No', 1)

create procedure sp_pregunta 
@codigopregunta int = 0
as 
  begin 
  
select p.idpregunta, p.descripcion r.idrespuesta, r.idpregunta, r.descripcion, r.correcta 
from pregunta p
inner join respuesta r on p.idPregunta = r,idpregunta 
where p.idPregunta = @codigopregunta 
 end 
 
exec sp_pregunta 2

exec sp_consultapreguntas
@codigopregunta = int 0
  as
    begin 
select p.idpregunta, p.descripcion r.idrespuesta, r.idpregunta, r.descripcion, r.correcta 
from pregunta p
inner join respuesta r on p.idPregunta = r,idpregunta 
where p.idPregunta = @codigopregunta 



create table tipoPersona 
(
  idTipopersona int identity primary key,
  descripcion varchar (50) not null
)

create table persona 
(
idPersona int identity primary key, 
nombre varchar(50) not null,
telefono varchar (15),
idTipopersona int Foreign key references tipopersona(idTipopersona)
)

insert into persona (nombre, telefono, idTipopersona)
values ('Juan Ramirez','123456', 1),
       ('Sofia Perez', '888888', 2)

create table rol
(
idRol int identity primary key,
descripcion varchar(30)
)

create table Usuario 
(
	idUsuario int identity primary key,
	correo varchar (100) not null,
	calve varchar (100) not null,
	idPersona int foreign key references persona(idPersona),
	idRol int foreign key references rol(idRol)
)

insert into Usuario (correo, clave, idPersona, idRol)
values('jramirez@uh.com', '123', 1, 2),
      ('sofia@uh.com','456', 2, 1)

select * from usuario
select * from rol 

create table Examen 
(
	idExamen int identity primary key, 
	idUsuario int identity primary key Usuario(idUsuario),
	nota float check (nota >=0 and nota <=100)
	fecha datetime default (getdate())
)


create table ExamenPreguntas 
(
    idExamen int Foreign key references Examen(idExamen),
	idPregunta int Foreign key references Pregunta(idpregunta)
	correcta bit 
)