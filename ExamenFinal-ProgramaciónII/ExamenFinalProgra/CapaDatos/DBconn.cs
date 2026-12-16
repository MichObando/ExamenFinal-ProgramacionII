using System.Configuration;
using System.Data;
using System.Data.SqlClient;

namespace ExamenFinalProgra.CapaDatos
{
    public class DBconn
    {
        public static SqlConnection crearConexion()
        {
            return new SqlConnection(ConfigurationManager.ConnectionStrings["conexion"].ConnectionString);
        }

        public static SqlConnection obtenerConexion()
        {
            SqlConnection conexion = crearConexion();
            conexion.Open();
            return conexion;
        }

        public static SqlCommand procedimiento(string nombre, SqlConnection conexion)
        {
            return new SqlCommand(nombre, conexion) { CommandType = CommandType.StoredProcedure };
        }
    }
}
