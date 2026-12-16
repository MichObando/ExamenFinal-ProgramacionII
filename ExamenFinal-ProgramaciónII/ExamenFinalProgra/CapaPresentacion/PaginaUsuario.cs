using System;
using System.Web;
using System.Web.UI;

namespace ExamenFinalProgra.CapaPresentacion
{
    public class PaginaUsuario : Page
    {
        protected int IdUsuario
        {
            get { return (int)Session["idUsuario"]; }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            // Sin caché: después de cerrar sesión, el botón Atrás no muestra páginas protegidas.
            Response.Cache.SetCacheability(HttpCacheability.NoCache);
            Response.Cache.SetNoStore();
            Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1));

            ViewStateUserKey = Session.SessionID;
            if (Session["idUsuario"] == null)
            {
                Response.Redirect("~/CapaPresentacion/Login.aspx", true);
            }
        }
    }
}
