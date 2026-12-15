using System;
using ExamenUH.CapaLogica;

namespace ExamenUH.CapaPresentacion
{
    // Base de las pantallas que solo puede abrir el administrador (CRUD).
    // Primero PaginaUsuario revisa que haya sesión; después se revisa el rol.
    public class PaginaAdministrador : PaginaUsuario
    {
        protected override void OnInit(EventArgs e)
        {
            base.OnInit(e);
            if (!Usuario_logica.EsAdministrador(IdUsuario))
            {
                Response.Redirect("~/CapaPresentacion/Examen.aspx", true);
            }
        }
    }
}
