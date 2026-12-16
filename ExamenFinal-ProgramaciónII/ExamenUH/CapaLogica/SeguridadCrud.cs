using System.Web.SessionState;

namespace ExamenUH.CapaLogica
{
    public static class SeguridadCrud
    {
        // El Login guarda Session["idUsuario"] (entero obtenido del servidor, nunca del formulario).
        public static bool TieneSesion(HttpSessionState sesion)
        {
            return sesion != null && sesion["idUsuario"] is int && (int)sesion["idUsuario"] > 0;
        }

        public static bool EsAdministrador(HttpSessionState sesion)
        {
            if (!TieneSesion(sesion))
                return false;
            // Se consulta el rol vigente en la base; no se confía en un dato del cliente.
            return UsuarioLogica.EsAdministrador((int)sesion["idUsuario"]);
        }
    }
}
