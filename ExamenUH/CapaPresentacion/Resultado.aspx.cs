using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    public partial class Resultado : PaginaUsuario
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            int id;
            if (!int.TryParse(Request.QueryString["id"], out id))
            {
                Response.Redirect("Historial.aspx");
                return;
            }

            cls_intento intento;
            List<cls_respuestaIntento> detalle = Examen_logica.Resultado(id, IdUsuario, out intento);
            if (intento == null)
            {
                lblNota.Text = "No se encontró ese resultado.";
                return;
            }

            lblNota.Text = "Nota: " + intento.nota.ToString("0.##") + " / 100";
            gvDetalle.DataSource = detalle;
            gvDetalle.DataBind();
        }
    }
}
