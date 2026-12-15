using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using ExamenUH.CapaDatos;

namespace ExamenUH.CapaLogica
{
    public class Persona_logica
    {
        public static List<cls_persona> Listar()
        {
            List<cls_persona> lista = new List<cls_persona>();
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_PersonaListar", conn))
                using (SqlDataReader r = cmd.ExecuteReader())
                {
                    while (r.Read())
                    {
                        lista.Add(new cls_persona
                        {
                            id = r.GetInt32(0),
                            nombre = r.GetString(1),
                            telefono = r.IsDBNull(2) ? "" : r.GetString(2),
                            idTipo = r.GetInt32(3),
                            tipo = r.GetString(4)
                        });
                    }
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
            return lista;
        }

        /// <summary>Con id 0 crea la persona. Devuelve su id.</summary>
        public static int Guardar(cls_persona persona)
        {
            string nombre = Validar.Obligatorio(persona.nombre, "nombre", 100);
            string telefono = Validar.Telefono(persona.telefono);
            Validar.Id(persona.idTipo, "un tipo");
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_PersonaGuardar", conn))
                {
                    cmd.Parameters.AddWithValue("@idPersona", persona.id);
                    cmd.Parameters.AddWithValue("@nombre", nombre);
                    cmd.Parameters.AddWithValue("@telefono", telefono);
                    cmd.Parameters.AddWithValue("@idTipo", persona.idTipo);
                    return Convert.ToInt32(cmd.ExecuteScalar());
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }

        public static void Eliminar(int idPersona)
        {
            try
            {
                using (SqlConnection conn = DBconn.obtenerConexion())
                using (SqlCommand cmd = DBconn.procedimiento("sp_PersonaEliminar", conn))
                {
                    cmd.Parameters.AddWithValue("@idPersona", idPersona);
                    cmd.ExecuteNonQuery();
                }
            }
            catch (SqlException ex) { throw ErrorNegocio.DesdeSql(ex); }
        }
    }
}
