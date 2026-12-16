using ExamenFinalProgra.Entidades;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace ExamenFinalProgra.CapaDatos
{
    public static class TipoPersonaDatos
    {
        public static List<TipoPersona> Consultar(int id)
        {
            List<TipoPersona> registros = new List<TipoPersona>();

            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_TipoPersona_Consultar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                if (id > 0)
                    comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                
                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        TipoPersona registro = new TipoPersona();
                        registro.Id = (int)lector["Id"];
                        registro.Nombre = (string)lector["Nombre"];
                        registros.Add(registro);
                    }
                }
            }
            return registros;
        }

        public static void Agregar(TipoPersona registro)
        {
            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_TipoPersona_Agregar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 30).Value = registro.Nombre;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public static void Modificar(TipoPersona registro)
        {
            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_TipoPersona_Modificar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Id", SqlDbType.Int).Value = registro.Id;
                comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 30).Value = registro.Nombre;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public static void Eliminar(int id)
        {
            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_TipoPersona_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}