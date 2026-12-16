# ExamenFinal-ProgramacionII

Sistema web para hacer exámenes que requiere que el usuario inicia sesión, responde
preguntas guardadas en la base de datos y obtiene una nota que queda registrada.

## Cómo ejecutar el programa

1. Abrir SQL Server Management Studio y ejecutar `ExamenDB.sql` completo.
   Crea la base **ExamenDB**, las tablas, los procedimientos y las preguntas.
2. En `Web.config`, cambiar `Data Source` por el nombre de su servidor.
3. Abrir `ExamenFinalProgra.slnx` en Visual Studio y ejecutar (F5).

## Usuarios para probar:

(Correo - Clave - Rol)

sofia.perez@uh.com - Sofia2026* - Administrador

juan.ramirez@uh.com - Juan2026* - Estudiante

## Diagrama de capas

CapaPresentacion = (páginas .aspx, MasterPage, CSS)

CapaLogica       = (reglas: validar, calificar, aprobar)

CapaDatos        = (procedimientos almacenados)

SQL Server = (ExamenDB)

Entidades = clases que representan las tablas (parámetros)

## Funciones

**Una sola respuesta correcta por pregunta:**

   Lo valida la capa de lógica y también la base de datos, que
   no permite dos respuestas correctas en la misma pregunta.

**Respuestas:**

   Cada intento tiene su fila en `Intento` y cada respuesta 
   en `RespuestaIntento`, y la sesión solo guarda el id del intento.


## Uso de IA
Se consulto diferentes formas de mejorar los aspectos internos del código,
diseño y funcionales como:
   - Consultamos cómo guardar las claves con SHA-256 en lugar de texto plano.
   - Consultamos cómo mejorar el aspecto del diseño.
   - Consultamos cómo controlar mejor el manejo de errores
