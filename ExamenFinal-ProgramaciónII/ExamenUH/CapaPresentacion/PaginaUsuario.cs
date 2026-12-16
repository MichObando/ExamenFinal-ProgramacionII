using System;
using System.Web;
using System.Web.UI;

namespace ExamenUH.CapaPresentacion
{
    ///  de las pantallas que necesitan sesión.
    /// ACUERDO CON EL LOGIN: al entrar debe guardar Session["idUsuario"] 
    public class PaginaUsuario : Page
    {
        protected int IdUsuario
        {
            get { return (int)Session["idUsuario"]; }
        }

        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            Response.Cache.SetCacheability(HttpCacheability.NoCache); // Valida la pagina de nuevo antes de reutilizar
            Response.Cache.SetNoStore(); // Define que no se debe guardar una copia de la pagina
            Response.Cache.SetExpires(DateTime.UtcNow.AddMinutes(-1)); // Setea la expiracion del cache de la pagina antes de la hora actual

            ViewStateUserKey = Session.SessionID;
            if (Session["idUsuario"] == null)
            {
                Response.Redirect("~/CapaPresentacion/Login.aspx", true);
            }
        }
    }
}
