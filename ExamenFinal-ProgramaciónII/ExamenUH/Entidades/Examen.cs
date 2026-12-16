using System;

namespace ExamenUH.Entidades
{
    public class cls_pregunta
    {
        public int id { get; set; }
        public string descripcion { get; set; }
        /// Respuesta elegida dentro de un intento (0 = sin contestar).
        public int idRespuestaElegida { get; set; }
    }

    public class cls_respuesta
    {
        public int id { get; set; }
        public int idPregunta { get; set; }
        public string descripcion { get; set; }
        public bool correcta { get; set; }
    }

    public class cls_intento
    {
        public int id { get; set; }
        public DateTime fecha { get; set; }
        public decimal nota { get; set; }
        public string usuario { get; set; }
    }

    public class cls_respuestaIntento
    {
        public string pregunta { get; set; }
        public string suRespuesta { get; set; }
        public string respuestaCorrecta { get; set; }
        public bool acerto { get; set; }
    }
}
