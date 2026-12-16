using System;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
{
    public class PaginaAdministrador : PaginaUsuario
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);

            bool esAdministrador;
            try
            {
                esAdministrador = UsuarioLogica.EsAdministrador(IdUsuario);
            }
            catch (Exception)
            {
                esAdministrador = false; // Sin base de datos no se da acceso.
            }

            if (!esAdministrador)
            {
                Response.Redirect("~/CapaPresentacion/Examen.aspx", true);
            }
        }
    }
}
