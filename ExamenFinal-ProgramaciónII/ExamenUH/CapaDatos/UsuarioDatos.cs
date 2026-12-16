using ExamenUH.Entidades;
using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;

namespace ExamenUH.CapaDatos
{
    public static class UsuarioDatos
    {
        public static List<Usuario> Consultar(int? id)
        {
            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento("sp_Usuario_Listar", conexion))
            {
                comando.Parameters.Add("@idUsuario", SqlDbType.Int).Value = (object)id ?? DBNull.Value;
                return Leer(comando);
            }
        }

        /// <summary>Devuelve el usuario si el correo y el hash coinciden; si no, null.</summary>
        public static Usuario Login(string correo, string claveHash)
        {
            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento("sp_Usuario_Login", conexion))
            {
                comando.Parameters.Add("@correo", SqlDbType.VarChar, 100).Value = correo;
                comando.Parameters.Add("@claveHash", SqlDbType.VarChar, 255).Value = claveHash;
                List<Usuario> registros = Leer(comando);
                return registros.Count == 1 ? registros[0] : null;
            }
        }

        public static void Agregar(Usuario registro, string claveHash)
        {
            Ejecutar("sp_Usuario_Insertar", registro, claveHash, false);
        }

        /// <summary>Con claveHash vacío se conserva la clave actual.</summary>
        public static void Modificar(Usuario registro, string claveHash)
        {
            Ejecutar("sp_Usuario_Modificar", registro, claveHash, true);
        }

        public static void Eliminar(int id)
        {
            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento("sp_Usuario_Eliminar", conexion))
            {
                comando.Parameters.Add("@idUsuario", SqlDbType.Int).Value = id;
                comando.ExecuteNonQuery();
            }
        }

        private static void Ejecutar(string procedimiento, Usuario registro, string claveHash, bool conId)
        {
            using (SqlConnection conexion = DBconn.obtenerConexion())
            using (SqlCommand comando = DBconn.procedimiento(procedimiento, conexion))
            {
                if (conId)
                    comando.Parameters.Add("@idUsuario", SqlDbType.Int).Value = registro.Id;
                comando.Parameters.Add("@correo", SqlDbType.VarChar, 100).Value = registro.Correo;
                comando.Parameters.Add("@claveHash", SqlDbType.VarChar, 255).Value = claveHash ?? "";
                comando.Parameters.Add("@idPersona", SqlDbType.Int).Value = registro.IdPersona;
                comando.Parameters.Add("@idRol", SqlDbType.Int).Value = registro.IdRol;
                comando.ExecuteNonQuery();
            }
        }

        private static List<Usuario> Leer(SqlCommand comando)
        {
            List<Usuario> registros = new List<Usuario>();
            using (SqlDataReader lector = comando.ExecuteReader())
            {
                while (lector.Read())
                {
                    registros.Add(new Usuario
                    {
                        Id = (int)lector["idUsuario"],
                        Correo = (string)lector["correo"],
                        IdPersona = (int)lector["idPersona"],
                        Nombre = (string)lector["nombre"],
                        IdRol = (int)lector["idRol"],
                        Rol = (string)lector["rol"],
                        EsAdministrador = (bool)lector["esAdministrador"]
                    });
                }
            }
            return registros;
        }
    }
}
