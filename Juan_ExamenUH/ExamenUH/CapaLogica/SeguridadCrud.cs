using System;
using System.Web.SessionState;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    public static class SeguridadCrud
    {
        // Contrato pendiente con Login: enteros obtenidos del servidor, nunca del formulario.
        // Login debe renovar la sesión al autenticar y abandonarla al cerrar sesión.
        public static bool TieneSesion(HttpSessionState sesion)
        {
            return sesion != null && sesion["UsuarioId"] is int &&
                (int)sesion["UsuarioId"] > 0 && sesion["RolId"] is int &&
                (int)sesion["RolId"] > 0;
        }

        public static bool EsAdministrador(HttpSessionState sesion)
        {
            if (!TieneSesion(sesion))
                return false;
            // Se consulta el rol vigente; no se confía en un nombre o booleano del cliente.
            Rol rol = RolLogica.Obtener((int)sesion["RolId"]);
            return rol.EsAdministrador;
        }
    }
}

