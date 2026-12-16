using System;
using System.Collections.Generic;
using System.Web;
using System.Web.UI;
using System.Web.UI.WebControls;
using ExamenFinalProgra.Entidades;
using ExamenFinalProgra.CapaLogica;

namespace ExamenFinalProgra.CapaPresentacion
{
    public partial class Login : System.Web.UI.Page
    {
        protected void Page_Load(object sender, EventArgs e)
        {
            if (!IsPostBack && Session["idUsuario"] != null)
            {
                RedirigirUsuario();
            }
        }

        protected void btnIngresar_Click(object sender, EventArgs e)
        {
            string correo = txtCorreo.Text.Trim();
            string clave = txtClave.Text;

            if (correo == "" || clave == "")
            {
                MostrarMensaje("Ingrese el correo y la contraseña.");
                return;
            }

            try
            {
                Usuario usuario = UsuarioLogica.IniciarSesion(correo, clave);

                if (usuario == null)
                {
                    MostrarMensaje("Correo o contraseña incorrectos.");
                    return;
                }

                Session.Clear();

                Session["idUsuario"] = usuario.Id;
                Session["nombreUsuario"] = usuario.Nombre;
                Session["rolUsuario"] = usuario.Rol;

                RedirigirUsuario();
            }
            catch (Exception error)
            {
                System.Diagnostics.Debug.WriteLine(error.ToString());
                MostrarMensaje("No fue posible iniciar sesión. Inténtelo nuevamente.");
            }
        }

        private void RedirigirUsuario()
        {
            Response.Redirect("~/CapaPresentacion/Inicio.aspx", false);
            Context.ApplicationInstance.CompleteRequest();
        }

        private void MostrarMensaje(string mensaje)
        {
            lblMensaje.Text = Server.HtmlEncode(mensaje);
            lblMensaje.Visible = true;
        }
    }
}
