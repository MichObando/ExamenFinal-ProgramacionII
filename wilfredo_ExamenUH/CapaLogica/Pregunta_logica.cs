using System.Collections.Generic;
using System.Data.SqlClient;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    /// <summary>Preguntas y respuestas.</summary>
    public class Pregunta_logica
    {
        public static List<cls_pregunta> Listar()
        {
            List<cls_pregunta> lista = new List<cls_pregunta>();
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_PreguntaListar", conn))
            using (SqlDataReader r = cmd.ExecuteReader())
            {
                while (r.Read())
                {
                    lista.Add(new cls_pregunta { id = r.GetInt32(0), descripcion = r.GetString(1) });
                }
            }
            return lista;
        }

        /// <summary>Con id 0 crea la pregunta. Devuelve su id.</summary>
        public static int Guardar(int idPregunta, string descripcion)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_PreguntaGuardar", conn))
            {
                cmd.Parameters.AddWithValue("@idPregunta", idPregunta);
                cmd.Parameters.AddWithValue("@descripcion", descripcion);
                return (int)cmd.ExecuteScalar();
            }
        }

        public static void Eliminar(int idPregunta)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_PreguntaEliminar", conn))
            {
                cmd.Parameters.AddWithValue("@idPregunta", idPregunta);
                cmd.ExecuteNonQuery();
            }
        }

        public static List<cls_respuesta> ListarRespuestas(int idPregunta)
        {
            List<cls_respuesta> lista = new List<cls_respuesta>();
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_RespuestaListar", conn))
            {
                cmd.Parameters.AddWithValue("@idPregunta", idPregunta);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new cls_respuesta
                        {
                            id = r.GetInt32(0),
                            idPregunta = r.GetInt32(1),
                            descripcion = r.GetString(2),
                            correcta = r.GetBoolean(3)
                        });
                    }
                }
            }
            return lista;
        }

        public static void GuardarRespuesta(cls_respuesta respuesta)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_RespuestaGuardar", conn))
            {
                cmd.Parameters.AddWithValue("@idRespuesta", respuesta.id);
                cmd.Parameters.AddWithValue("@idPregunta", respuesta.idPregunta);
                cmd.Parameters.AddWithValue("@descripcion", respuesta.descripcion);
                cmd.Parameters.AddWithValue("@correcta", respuesta.correcta);
                cmd.ExecuteNonQuery();
            }
        }

        public static void EliminarRespuesta(int idRespuesta)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_RespuestaEliminar", conn))
            {
                cmd.Parameters.AddWithValue("@idRespuesta", idRespuesta);
                cmd.ExecuteNonQuery();
            }
        }
    }
}
