using System.Configuration;
using System.Data.SqlClient;

namespace ExamenUH.CapaDatos
{
    public static class ConexionCrud
    {
        public static SqlConnection Crear()
        {
            // La apertura y el cierre pertenecen a la capa de datos.
            return new SqlConnection(ConfigurationManager.ConnectionStrings["conexion"].ConnectionString);
        }
    }
}

