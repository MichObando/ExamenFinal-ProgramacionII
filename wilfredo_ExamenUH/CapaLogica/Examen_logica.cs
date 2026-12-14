using System.Collections.Generic;
using System.Data.SqlClient;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    /// <summary>Intentos: examen, nota, resultado e historial.
    /// No guarda nada en variables estáticas: todo queda en la base, por usuario.</summary>
    public class Examen_logica
    {
        public static int Iniciar(int idUsuario)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_IntentoIniciar", conn))
            {
                cmd.Parameters.AddWithValue("@idUsuario", idUsuario);
                return (int)cmd.ExecuteScalar();
            }
        }

        public static List<cls_pregunta> Preguntas(int idIntento)
        {
            List<cls_pregunta> lista = new List<cls_pregunta>();
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_IntentoPreguntas", conn))
            {
                cmd.Parameters.AddWithValue("@idIntento", idIntento);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new cls_pregunta
                        {
                            id = r.GetInt32(0),
                            descripcion = r.GetString(1),
                            idRespuestaElegida = r.IsDBNull(2) ? 0 : r.GetInt32(2)
                        });
                    }
                }
            }
            return lista;
        }

        public static void GuardarEleccion(int idIntento, int idPregunta, int idRespuesta)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_RespuestaIntentoGuardar", conn))
            {
                cmd.Parameters.AddWithValue("@idIntento", idIntento);
                cmd.Parameters.AddWithValue("@idPregunta", idPregunta);
                cmd.Parameters.AddWithValue("@idRespuesta", idRespuesta);
                cmd.ExecuteNonQuery();
            }
        }

        /// <summary>La nota (0 a 100) se calcula en la base de datos.</summary>
        public static void Finalizar(int idIntento)
        {
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_IntentoFinalizar", conn))
            {
                cmd.Parameters.AddWithValue("@idIntento", idIntento);
                cmd.ExecuteNonQuery();
            }
        }

        /// <summary>Devuelve el detalle; la lista sale vacía si el intento no es de ese usuario.</summary>
        public static List<cls_respuestaIntento> Resultado(int idIntento, int idUsuario, out cls_intento intento)
        {
            intento = null;
            List<cls_respuestaIntento> detalle = new List<cls_respuestaIntento>();
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_IntentoResultado", conn))
            {
                cmd.Parameters.AddWithValue("@idIntento", idIntento);
                cmd.Parameters.AddWithValue("@idUsuario", idUsuario);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        if (intento == null)
                        {
                            intento = new cls_intento { id = idIntento, fecha = r.GetDateTime(0), nota = r.GetDecimal(1) };
                        }
                        detalle.Add(new cls_respuestaIntento
                        {
                            pregunta = r.GetString(2),
                            suRespuesta = r.GetString(3),
                            respuestaCorrecta = r.IsDBNull(4) ? "" : r.GetString(4),
                            acerto = r.GetBoolean(5)
                        });
                    }
                }
            }
            return detalle;
        }

        public static List<cls_intento> Historial(int idUsuario)
        {
            List<cls_intento> lista = new List<cls_intento>();
            using (SqlConnection conn = DBconn.obtenerConexion())
            using (SqlCommand cmd = DBconn.procedimiento("sp_IntentoHistorial", conn))
            {
                cmd.Parameters.AddWithValue("@idUsuario", idUsuario);
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new cls_intento { id = r.GetInt32(0), fecha = r.GetDateTime(1), nota = r.GetDecimal(2) });
                    }
                }
            }
            return lista;
        }
    }
}
