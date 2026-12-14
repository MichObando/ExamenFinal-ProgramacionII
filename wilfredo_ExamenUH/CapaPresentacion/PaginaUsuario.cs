using System;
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
            ViewStateUserKey = Session.SessionID;
            if (Session["idUsuario"] == null)
            {
                Response.Redirect("~/CapaPresentacion/Login.aspx", true);
            }
        }
    }
}
