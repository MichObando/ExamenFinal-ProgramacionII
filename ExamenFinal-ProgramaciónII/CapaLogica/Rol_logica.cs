using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    public class Rol_logica
    {
        // Nombre del rol que puede entrar a las pantallas de administración.
        public const string Administrador = "Administrador";

        public static List<cls_rol> Listar()
        {
            List<cls_rol> lista = new List<cls_rol>();
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_RolListar", conn))
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new cls_rol { id = r.GetInt32(0), descripcion = r.GetString(1) });
                    }
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
            return lista;
        }

        /// <summary>Con id 0 crea el rol. Devuelve su id.</summary>
        public static int Guardar(cls_rol rol)
        {
            string descripcion = Validar.Obligatorio(rol.descripcion, "rol", 30);
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_RolGuardar", conn))
                {
                    cmd.Parameters.AddWithValue("@idRol", rol.id);
                    cmd.Parameters.AddWithValue("@descripcion", descripcion);
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        public static void Eliminar(int idRol)
        {
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_RolEliminar", conn))
                {
                    cmd.Parameters.AddWithValue("@idRol", idRol);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }
    }
}
