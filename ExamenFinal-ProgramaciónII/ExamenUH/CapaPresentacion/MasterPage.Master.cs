using System;
using System.Collections.Generic;
using System.Linq;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ExamenUH.CapaPresentacion
{
    public partial class MasterPage : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["idUsuario"] == null) // Si no existe un idUsuario en la sesion...
            {
                Response.Redirect("Login.aspx");
                return;
            }

            // MenuAdmin.Visible = true/false, o sea, si es admin puede ver las opciones de admin
            MenuAdmin.Visible = Session["rolUsuario"] != null && Session["rolUsuario"].ToString() == "Administrador";
        }

        protected void btnCerrarSesion_Click(object sender, EventArgs e)
        {
            // Elimina la sesion y redirige al login
            Session.Clear();
            Session.Abandon(); 

            Response.Redirect("Login.aspx");
        }
    }
}
