using System;
using System.Web;
using System.Web.UI;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    public class PaginaCrud : Page
    {
        protected override void OnInit(EventArgs e)
        {
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            bool permitido = false;
            try
            {
                permitido = SeguridadCrud.EsAdministrador(Session);
            }
            catch (Exception)
            {
                permitido = false; // Sin sesión o sin BD, se deniega el acceso.
            }
            if (!permitido)
            {
                Response.StatusCode = 403;
                Response.TrySkipIisCustomErrors = true;
                Response.ContentType = "text/plain; charset=utf-8";
                Response.Write("Acceso denegado. Se requiere una sesión de administrador válida del Login grupal y conexión a la base de datos.");
                Response.End();
                return;
            }
            ViewStateUserKey = Session.SessionID;
            base.OnInit(e);
        }
    }
}

