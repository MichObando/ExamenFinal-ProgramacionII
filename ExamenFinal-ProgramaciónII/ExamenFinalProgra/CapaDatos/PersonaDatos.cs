using ExamenFinalProgra.Entidades;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace ExamenFinalProgra.CapaDatos
{
    public static class PersonaDatos
    {
        public static List<Persona> Consultar(int id)
        {
            List<Persona> registros = new List<Persona>();

            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento("sp_Persona_Listar", conexion))
            {
                if (id > 0)
                    comando.Parameters.Add("@idPersona", SqlDbType.Int).Value = id;

                using (SqlDataReader lector = comando.ExecuteReader())
                {
                    while (lector.Read())
                    {
                        registros.Add(new Persona
                        {
                            Id = (int)lector["idPersona"],
                            Nombre = (string)lector["nombre"],
                            Telefono = lector["telefono"] == DBNull.Value ? "" : (string)lector["telefono"],
                            IdTipoPersona = (int)lector["idTipoPersona"],
                            TipoPersona = (string)lector["tipoPersona"]
                        });
                    }
                }
            }
            return registros;
        }

        public static void Agregar(Persona registro)
        {
            Ejecutar("sp_Persona_Insertar", registro, false);
        }

        public static void Modificar(Persona registro)
        {
            Ejecutar("sp_Persona_Modificar", registro, true);
        }

        public static void Eliminar(int id)
        {
            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento("sp_Persona_Eliminar", conexion))
            {
                comando.Parameters.Add("@idPersona", SqlDbType.Int).Value = id;
                comando.ExecuteNonQuery();
            }
        }

        private static void Ejecutar(string procedimiento, Persona registro, bool conId)
        {
            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento(procedimiento, conexion))
            {
                if (conId)
                    comando.Parameters.Add("@idPersona", SqlDbType.Int).Value = registro.Id;

                comando.Parameters.Add("@nombre", SqlDbType.VarChar, 50).Value = registro.Nombre;
                comando.Parameters.Add("@telefono", SqlDbType.VarChar, 15).Value = registro.Telefono;
                comando.Parameters.Add("@idTipoPersona", SqlDbType.Int).Value = registro.IdTipoPersona;
                comando.ExecuteNonQuery();
            }
        }
    }
}