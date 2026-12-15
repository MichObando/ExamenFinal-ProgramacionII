using System;
using System.Data.SqlClient;
using System.Text.RegularExpressions;

namespace ExamenUH.CapaLogica
{
    // Error con un mensaje que se le puede mostrar al usuario.
    public class ErrorNegocio : Exception
    {
        public ErrorNegocio(string mensaje) : base(mensaje) { }

        internal static ErrorNegocio DesdeSql(SqlException ex)
        {
            // Los THROW de los procedimientos usan números desde 50000 y ya traen su mensaje.
            if (ex.Number >= 50000) return new ErrorNegocio(ex.Message);
            if (ex.Number == 547) return new ErrorNegocio("No se puede completar porque hay datos relacionados.");
            if (ex.Number == 2601 || ex.Number == 2627) return new ErrorNegocio("Ya existe un registro con esos datos.");
            return new ErrorNegocio("No se pudo completar la operación en la base de datos.");
        }
    }

    internal static class Validar
    {
        public static string Obligatorio(string valor, string campo, int maximo)
        {
            valor = (valor ?? "").Trim();
            if (valor == "") throw new ErrorNegocio("El campo " + campo + " es obligatorio.");
            if (valor.Length > maximo) throw new ErrorNegocio("El campo " + campo + " admite hasta " + maximo + " caracteres.");
            return valor;
        }

        public static string Telefono(string valor)
        {
            valor = (valor ?? "").Trim();
            if (valor == "") return "";
            if (valor.Length > 15 || !Regex.IsMatch(valor, @"^[0-9 \-]+$"))
                throw new ErrorNegocio("El teléfono solo puede tener números, espacios o guiones (máximo 15).");
            return valor;
        }

        public static string Correo(string valor)
        {
            valor = Obligatorio(valor, "correo", 100).ToLower();
            if (!Regex.IsMatch(valor, @"^[^@\s]+@[^@\s]+\.[^@\s]+$"))
                throw new ErrorNegocio("El correo no tiene un formato válido.");
            return valor;
        }

        public static void Id(int id, string campo)
        {
            if (id <= 0) throw new ErrorNegocio("Seleccione " + campo + ".");
        }
    }
}
