namespace ExamenUH.CapaDatos
{
    public class cls_rol
    {
        public int id { get; set; }
        public string descripcion { get; set; }
    }

    public class cls_tipo
    {
        public int id { get; set; }
        public string descripcion { get; set; }
    }

    public class cls_persona
    {
        public int id { get; set; }
        public string nombre { get; set; }
        public string telefono { get; set; }
        public int idTipo { get; set; }
        public string tipo { get; set; }
    }

    // La clave no se guarda aquí: solo viaja al guardar o al iniciar sesión.
    public class cls_usuario
    {
        public int id { get; set; }
        public string correo { get; set; }
        public int idPersona { get; set; }
        public string nombre { get; set; }
        public int idRol { get; set; }
        public string rol { get; set; }
        public bool activo { get; set; }
    }
}
