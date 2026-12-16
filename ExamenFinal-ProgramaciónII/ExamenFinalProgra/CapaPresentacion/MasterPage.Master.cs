using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class MasterPage : System.Web.UI.MasterPage
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (Session["idUsuario"] == null)
            {
                Response.Redirect("Login.aspx");
                return;
            }

            lblUsuario.Text = Server.HtmlEncode(Convert.ToString(Session["nombreUsuario"]));

            MenuAdmin.Visible = Session["rolUsuario"] != null && Session["rolUsuario"].ToString() == "Administrador";
        }

        protected void btnCerrarSesion_Click(object sender, EventArgs e)
        {
            Session.Clear();
            Session.Abandon(); 

            Response.Redirect("Login.aspx");
        }
    }
}
