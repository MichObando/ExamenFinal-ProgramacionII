using System;
using System.Collections.Generic;
using ExamenFinalProgra.Entidades;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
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
            List<cls_respuestaIntento> detalle;
            try
            {
                detalle = Examen_logica.Resultado(id, IdUsuario, out intento);
            }
            catch (Exception error)
            {
                lblNota.Text = Server.HtmlEncode(ValidacionesCrud.MensajeError(error));
                return;
            }
            if (intento == null)
            {
                lblNota.Text = "No se encontró ese resultado.";
                return;
            }

            lblNota.Text = "Nota: " + intento.nota.ToString("0.##") + " / 100";

            bool aprobo = Examen_logica.Aprobo(intento.nota);
            lblEstado.Text = aprobo ? "Aprobado" : "Reprobado";
            lblEstado.CssClass = aprobo ? "estado-respuesta exito" : "estado-respuesta error";

            int aciertos = 0;
            foreach (cls_respuestaIntento r in detalle)
            {
                if (r.acerto)
                    aciertos++;
            }
            lblAciertos.Text = "Aciertos: " + aciertos + " de " + detalle.Count;

            gvDetalle.DataSource = detalle;
            gvDetalle.DataBind();
        }
    }
}
