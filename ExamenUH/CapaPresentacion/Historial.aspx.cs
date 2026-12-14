using System;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    public partial class Historial : PaginaUsuario
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack)
            {
                gvHistorial.DataSource = Examen_logica.Historial(IdUsuario);
                gvHistorial.DataBind();
            }
        }
    }
}
