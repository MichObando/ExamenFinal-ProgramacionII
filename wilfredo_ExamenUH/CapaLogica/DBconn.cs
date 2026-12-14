using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace ExamenUH.CapaLogica
{
    public class DBconn
    {
        public static SqlConnection obtenerConexion()
        {
            SqlConnection conexion = new SqlConnection(
                ConfigurationManager.ConnectionStrings["conexion"].ConnectionString);
            conexion.Open();
            return conexion;
        }

        public static SqlCommand procedimiento(string nombre, SqlConnection conexion)
        {
            return new SqlCommand(nombre, conexion) { CommandType = CommandType.StoredProcedure };
        }
    }
}
