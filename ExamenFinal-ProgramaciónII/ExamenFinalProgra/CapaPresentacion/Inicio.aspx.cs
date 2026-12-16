using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class Inicio : PaginaUsuario
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            lblNombre.Text = Server.HtmlEncode(Convert.ToString(Session["nombreUsuario"]));

            AccesosAdmin.Visible = Convert.ToString(Session["rolUsuario"]) == "Administrador";
        }
    }
}