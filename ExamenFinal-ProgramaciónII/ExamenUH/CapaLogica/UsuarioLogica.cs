using ExamenUH.Entidades;
using System.Collections.Generic;
using System.Security.Cryptography;
using System.Text;
using System.Text.RegularExpressions;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    public static class UsuarioLogica
    {
        public static List<Usuario> Consultar()
        {
            return UsuarioDatos.Consultar(null);
        }

        public static Usuario Obtener(int id)
        {
            ValidacionesCrud.ValidarId(id);
            List<Usuario> registros = UsuarioDatos.Consultar(id);
            if (registros.Count == 0)
                throw new ErrorValidacionCrud("El registro ya no existe. Consulte nuevamente.");
            return registros[0];
        }

        /// <summary>Devuelve el usuario o null. El mensaje de error no dice qué dato falló.</summary>
        public static Usuario IniciarSesion(string correo, string clave)
        {
            correo = (correo ?? "").Trim().ToLowerInvariant();
            if (correo == "" || string.IsNullOrEmpty(clave))
                throw new ErrorValidacionCrud("Ingrese el correo y la clave.");
            return UsuarioDatos.Login(correo, CalcularHash(clave));
        }

        public static bool EsAdministrador(int idUsuario)
        {
            List<Usuario> registros = UsuarioDatos.Consultar(idUsuario);
            return registros.Count == 1 && registros[0].EsAdministrador;
        }

        public static void Agregar(Usuario registro, string clave)
        {
            Validar(registro);
            ValidarClave(clave);
            UsuarioDatos.Agregar(registro, CalcularHash(clave));
        }

        /// <summary>Si la clave viene vacía se conserva la actual.</summary>
        public static void Modificar(Usuario registro, string clave)
        {
            Validar(registro);
            ValidacionesCrud.ValidarId(registro.Id);
            string hash = "";
            if (!string.IsNullOrEmpty(clave))
            {
                ValidarClave(clave);
                hash = CalcularHash(clave);
            }
            UsuarioDatos.Modificar(registro, hash);
        }

        public static void Eliminar(int id, int idUsuarioActual)
        {
            ValidacionesCrud.ValidarId(id);
            if (id == idUsuarioActual)
                throw new ErrorValidacionCrud("No puede eliminar el usuario con el que inició sesión.");
            UsuarioDatos.Eliminar(id);
        }

        /// <summary>SHA-256 en hexadecimal (64 caracteres). La clave nunca se guarda en texto plano.</summary>
        public static string CalcularHash(string clave)
        {
            using (SHA256 sha = SHA256.Create())
            {
                byte[] bytes = sha.ComputeHash(Encoding.UTF8.GetBytes(clave));
                StringBuilder texto = new StringBuilder();
                foreach (byte b in bytes)
                    texto.Append(b.ToString("X2"));
                return texto.ToString();
            }
        }

        private static void Validar(Usuario registro)
        {
            if (registro == null)
                throw new ErrorValidacionCrud("Debe indicar los datos del registro.");
            registro.Correo = (registro.Correo ?? "").Trim().ToLowerInvariant();
            if (registro.Correo == "" || registro.Correo.Length > 100
                || !Regex.IsMatch(registro.Correo, @"^[^@\s<>]+@[^@\s<>]+\.[^@\s<>]+$"))
                throw new ErrorValidacionCrud("Escriba un correo válido (máximo 100 caracteres).");
            if (registro.IdPersona <= 0)
                throw new ErrorValidacionCrud("Seleccione la persona.");
            if (registro.IdRol <= 0)
                throw new ErrorValidacionCrud("Seleccione el rol.");
        }

        private static void ValidarClave(string clave)
        {
            if (string.IsNullOrEmpty(clave) || clave.Length < 6 || clave.Length > 100)
                throw new ErrorValidacionCrud("La clave debe tener entre 6 y 100 caracteres.");
        }
    }
}
