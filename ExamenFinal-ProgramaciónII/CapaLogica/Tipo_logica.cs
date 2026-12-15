using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    public class Tipo_logica
    {
        public static List<cls_tipo> Listar()
        {
            List<cls_tipo> lista = new List<cls_tipo>();
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_TipoListar", conn))
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new cls_tipo { id = r.GetInt32(0), descripcion = r.GetString(1) });
                    }
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
            return lista;
        }

        /// <summary>Con id 0 crea el tipo. Devuelve su id.</summary>
        public static int Guardar(cls_tipo tipo)
        {
            string descripcion = Validar.Obligatorio(tipo.descripcion, "tipo", 50);
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_TipoGuardar", conn))
                {
                    cmd.Parameters.AddWithValue("@idTipo", tipo.id);
                    cmd.Parameters.AddWithValue("@descripcion", descripcion);
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        public static void Eliminar(int idTipo)
        {
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_TipoEliminar", conn))
                {
                    cmd.Parameters.AddWithValue("@idTipo", idTipo);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }
    }
}
