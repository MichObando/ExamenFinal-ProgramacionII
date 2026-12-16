using System;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class Historial : PaginaUsuario
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                try
                {
                    gvHistorial.DataSource = Examen_logica.Historial(IdUsuario);
                    gvHistorial.DataBind();
                }
                catch (Exception error)
                {
                    lblMensaje.Text = Server.HtmlEncode(ValidacionesCrud.MensajeError(error));
                    lblMensaje.Visible = true;
                }
            }
        }
    }
}
