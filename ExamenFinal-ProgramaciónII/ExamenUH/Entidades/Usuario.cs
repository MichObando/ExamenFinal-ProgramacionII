namespace ExamenUH.Entidades
{
    /// <summary>La clave no forma parte de la entidad: nunca sale de la base de datos.</summary>
    public class Usuario
    {
        public int Id { get; set; }
        public string Correo { get; set; }
        public int IdPersona { get; set; }
        public string Nombre { get; set; }
        public int IdRol { get; set; }
        public string Rol { get; set; }
        public bool EsAdministrador { get; set; }
    }
}
