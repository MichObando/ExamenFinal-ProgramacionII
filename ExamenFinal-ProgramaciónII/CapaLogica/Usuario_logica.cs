using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    public class Usuario_logica
    {
        private static cls_usuario Leer(SqlDataReader r)
        {
            return new cls_usuario
            {
                id = r.GetInt32(0),
                correo = r.GetString(1),
                idPersona = r.GetInt32(2),
                nombre = r.GetString(3),
                idRol = r.GetInt32(4),
                rol = r.GetString(5),
                activo = r.GetBoolean(6)
            };
        }

        public static List<cls_usuario> Listar()
        {
            List<cls_usuario> lista = new List<cls_usuario>();
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_UsuarioListar", conn))
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read()) lista.Add(Leer(r));
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
            return lista;
        }

        public static cls_usuario Obtener(int idUsuario)
        {
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_UsuarioObtener", conn))
                {
                    cmd.Parameters.AddWithValue("@idUsuario", idUsuario);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        return r.Read() ? Leer(r) : null;
                    }
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        /// <summary>Con id 0 crea el usuario y la clave es obligatoria.
        /// Al editar, si la clave viene vacía se conserva la actual. Devuelve su id.</summary>
        public static int Guardar(cls_usuario usuario, string clave)
        {
            string correo = Validar.Correo(usuario.correo);
            Validar.Id(usuario.idPersona, "una persona");
            Validar.Id(usuario.idRol, "un rol");

            clave = clave ?? "";
            if (usuario.id == 0 && clave == "")
                throw new ErrorNegocio("La clave es obligatoria para un usuario nuevo.");
            if (clave != "" && (clave.Length < 6 || clave.Length > 100))
                throw new ErrorNegocio("La clave debe tener entre 6 y 100 caracteres.");

            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_UsuarioGuardar", conn))
                {
                    cmd.Parameters.AddWithValue("@idUsuario", usuario.id);
                    cmd.Parameters.AddWithValue("@correo", correo);
                    cmd.Parameters.AddWithValue("@clave", clave);
                    cmd.Parameters.AddWithValue("@idPersona", usuario.idPersona);
                    cmd.Parameters.AddWithValue("@idRol", usuario.idRol);
                    cmd.Parameters.AddWithValue("@activo", usuario.activo);
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        public static void Eliminar(int idUsuario)
        {
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_UsuarioEliminar", conn))
                {
                    cmd.Parameters.AddWithValue("@idUsuario", idUsuario);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        /// <summary>Devuelve el usuario si el correo y la clave son correctos; si no, null.
        /// No se indica cuál de los dos falló.</summary>
        public static cls_usuario IniciarSesion(string correo, string clave)
        {
            correo = (correo ?? "").Trim();
            if (correo == "" || string.IsNullOrEmpty(clave))
                throw new ErrorNegocio("Ingrese el correo y la clave.");

            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_UsuarioLogin", conn))
                {
                    cmd.Parameters.AddWithValue("@correo", correo);
                    cmd.Parameters.AddWithValue("@clave", clave);
                    using (SqlDataReader r = cmd.ExecuteReader())
                    {
                        return r.Read() ? Leer(r) : null;
                    }
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        public static bool EsAdministrador(int idUsuario)
        {
            cls_usuario usuario = Obtener(idUsuario);
            return usuario != null && usuario.activo
                && string.Equals(usuario.rol, Rol_logica.Administrador, StringComparison.OrdinalIgnoreCase);
        }
    }
}
