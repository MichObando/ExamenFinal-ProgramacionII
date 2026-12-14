# Parte de Wilfredo

## Qué incluye
- Backend: `CapaDatos/Entidades.cs`, `CapaLogica/Pregunta_logica.cs`, `CapaLogica/Examen_logica.cs`.
- Pantallas: `Preguntas`, `Examen`, `Resultado`, `Historial`.
- `BD/ParteWilfredo.sql`: las 4 tablas y sus procedimientos.

## Acuerdos con el equipo
- **BD (Nayeli, Juan, Michelle):** meter `BD/ParteWilfredo.sql` en `ExamenDB.sql`, después de crear `Usuario`.
  Los nombres de tablas, columnas y procedimientos tienen que quedar igual.
- **Login (Michelle):** al entrar, guardar `Session["idUsuario"] = idUsuario;` (int)
  y crear la pantalla `CapaPresentacion/Login.aspx` (la hace Cid).
- **Roles (Michelle):** falta que `Preguntas.aspx` sea solo para el administrador.
- **Página maestra (Cid):** las pantallas están sin diseño. Para pasarlas a la maestra, mover el contenido
  del `<form>` a un `asp:Content`.
- `Web.config`: cada quien pone su servidor en `Data Source`.

## Decisiones que tomé (cambiar si el enunciado dice otra cosa)
- El examen trae todas las preguntas activas, en orden al azar.
- La nota va de 0 a 100; sin contestar vale 0.
- Cada pregunta tiene de 2 a 4 respuestas y una sola correcta.
- Eliminar una pregunta solo la oculta, para no dañar el historial.

## Errores encontrados (para el informe)
En `ExamenDB_clase_.sql`:
1. `insert into Respuesta` usa `idPregunta`, pero la columna se llama `idPreguntas`.
2. Hay una coma de más antes de `values` y faltan comas entre las filas.
3. En `sp_pregunta` falta la coma después de `p.descripcion`.
4. En `sp_pregunta` dice `r,idpregunta` en lugar de `r.idpregunta`.
5. `exec sp_consultapreguntas` se usa para crear el procedimiento (debe ser `create procedure`) y le falta `end`.
6. La columna se creó como `calve`, pero el insert usa `clave`.
7. En `Examen`, `idUsuario` está como `identity primary key` (segunda llave) y le falta `foreign key references`.
8. Faltan comas en `Examen` (después del `check` de `nota`) y en `ExamenPreguntas` (antes de `correcta`).
9. Se insertan personas y usuarios con `idTipopersona` e `idRol` que todavía no existen.

En el proyecto de referencia:
- Las preguntas, el número de pregunta y la nota están en variables `static`: todos los usuarios las comparten
  y la nota se sigue sumando en el siguiente examen.
