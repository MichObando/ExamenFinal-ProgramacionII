using ExamenFinalProgra.Entidades;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace ExamenFinalProgra.CapaDatos
{
    public static class RolDatos
    {
        public static List<Rol> Consultar(int id)
        {
            List<Rol> registros = new List<Rol>();

            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_Roles_Consultar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;

                if (id > 0)
                    comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;

                conexion.Open();
                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        Rol registro = new Rol();
                        registro.Id = (int)lector["Id"];
                        registro.Nombre = (string)lector["Nombre"];
                        registro.EsAdministrador = (bool)lector["EsAdministrador"];
                        registros.Add(registro);
                    }
                }
            }
            return registros;
        }

        public static void Agregar(Rol registro)
        {
            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_Roles_Agregar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 50).Value = registro.Nombre;
                comando.Parameters.Add("@EsAdministrador", SqlDbType.Bit).Value = registro.EsAdministrador;
                
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public static void Modificar(Rol registro)
        {
            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_Roles_Modificar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Id", SqlDbType.Int).Value = registro.Id;
                comando.Parameters.Add("@Nombre", SqlDbType.NVarChar, 50).Value = registro.Nombre;
                comando.Parameters.Add("@EsAdministrador", SqlDbType.Bit).Value = registro.EsAdministrador;
                
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }

        public static void Eliminar(int id)
        {
            using (SqlConnection conexion = DBconn.crearConexion())
            using (SqlCommand comando = new SqlCommand("dbo.usp_Roles_Eliminar", conexion))
            {
                comando.CommandType = CommandType.StoredProcedure;
                comando.Parameters.Add("@Id", SqlDbType.Int).Value = id;
                conexion.Open();
                comando.ExecuteNonQuery();
            }
        }
    }
}