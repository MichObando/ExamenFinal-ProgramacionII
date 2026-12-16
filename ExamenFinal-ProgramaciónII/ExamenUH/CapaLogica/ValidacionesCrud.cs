using System;
using System.Data.SqlClient;
using System.Diagnostics;

namespace ExamenUH.CapaLogica
{
    public class ErrorValidacionCrud : ArgumentException
    {
        public ErrorValidacionCrud(string mensaje) : base(mensaje) { }
    }

    public static class ValidacionesCrud
    {
        public static string ValidarNombre(string nombre, int limite)
        {
            if (string.IsNullOrWhiteSpace(nombre))
                throw new ErrorValidacionCrud("El nombre es obligatorio.");
            if (nombre.Contains("<") || nombre.Contains(">") || nombre.Contains("&#"))
                throw new ErrorValidacionCrud("El nombre no admite etiquetas ni códigos HTML.");
            nombre = nombre.Trim();
            if (nombre.Length > limite)
                throw new ErrorValidacionCrud("El nombre admite hasta " + limite + " caracteres.");
            foreach (char caracter in nombre)
                if (char.IsControl(caracter))
                    throw new ErrorValidacionCrud("El nombre no debe contener saltos de línea ni caracteres de control.");
            return nombre;
        }

        public static void ValidarId(int id)
        {
            if (id <= 0)
                throw new ErrorValidacionCrud("Seleccione un registro válido.");
        }

        public static string MensajeError(Exception error)
        {
            SqlException sql = error as SqlException;
            if (sql != null)
            {
                if (sql.Number == 2601 || sql.Number == 2627 || sql.Number == 51001)
                    return "Ya existe un registro con ese nombre.";
                if (sql.Number == 51003)
                    return "No se puede eliminar: " + char.ToLower(sql.Message[0]) + sql.Message.Substring(1);
                if (sql.Number == 547)
                    return "No se puede eliminar: el registro está relacionado con otros datos.";
                if (sql.Number == 51002)
                    return "El registro ya no existe. Consulte nuevamente.";
                if (sql.Number == 51004)
                    return "Debe conservar al menos un rol administrador.";
                if (sql.Number == 51005)
                    return "Revise el nombre y, en Roles, la casilla de administrador.";
                if (sql.Number == 51006)
                    return "Primero debe integrarse la relación con Persona o Usuario. Consulte al responsable de la base de datos.";
                // El resto de errores propios de los procedimientos ya traen un mensaje claro.
                if (sql.Number >= 50000)
                    return sql.Message;
            }
            if (error is ErrorValidacionCrud)
                return error.Message;
            // No se envían detalles del servidor, consultas o credenciales al navegador.
            Trace.TraceError("Error en CRUD: {0}", error.GetType().Name);
            return "No fue posible completar la operación. Revise la conexión y la configuración con el responsable del sistema.";
        }
    }
}

