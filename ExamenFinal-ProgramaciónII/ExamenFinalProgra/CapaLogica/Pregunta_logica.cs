using System.Collections.Generic;
using ExamenFinalProgra.CapaDatos;
using ExamenFinalProgra.Entidades;

namespace ExamenFinalProgra.CapaLogica
{
    public class Pregunta_logica
    {
        public const int MaxRespuestas = 4;

        public static List<cls_pregunta> Listar()
        {
            return PreguntaDatos.Listar();
        }

        public static List<cls_respuesta> ListarRespuestas(int idPregunta)
        {
            ValidacionesCrud.ValidarId(idPregunta);
            return PreguntaDatos.ListarRespuestas(idPregunta);
        }

        public static void Guardar(int idPregunta, string descripcion, List<cls_respuesta> respuestas)
        {
            if (descripcion == null) descripcion = "";
            descripcion = descripcion.Trim();
            
            if (descripcion == "")
                throw new ErrorValidacionCrud("Escriba la pregunta.");
            
            if (descripcion.Length > 300)
                throw new ErrorValidacionCrud("La pregunta admite hasta 300 caracteres.");

            int escritas = 0, correctas = 0;
            List<string> textos = new List<string>();

            foreach (cls_respuesta r in respuestas)
            {
                if (r.descripcion == null) r.descripcion = "";
                r.descripcion = r.descripcion.Trim();
                
                if (r.descripcion == "") continue;
                
                if (r.descripcion.Length > 200)
                    throw new ErrorValidacionCrud("Cada respuesta admite hasta 200 caracteres.");
                
                if (textos.Contains(r.descripcion.ToLower()))
                    throw new ErrorValidacionCrud("No repita respuestas en la misma pregunta.");
                textos.Add(r.descripcion.ToLower());
                escritas++;
                
                if (r.correcta) correctas++;
            }

            if (escritas < 2)
                throw new ErrorValidacionCrud("Escriba al menos 2 respuestas.");
            
            if (correctas != 1)
                throw new ErrorValidacionCrud("Marque una sola respuesta correcta (que tenga texto).");

            // Primero se eliminan las respuestas vaciadas: si alguna ya se usó, no se cambia nada.
            foreach (cls_respuesta r in respuestas)
            {
                if (r.descripcion == "" && r.id != 0)
                    PreguntaDatos.EliminarRespuesta(r.id);
            }

            idPregunta = PreguntaDatos.Guardar(idPregunta, descripcion);

            foreach (cls_respuesta r in respuestas)
            {
                if (r.descripcion != "")
                {
                    r.idPregunta = idPregunta;
                    PreguntaDatos.GuardarRespuesta(r);
                }
            }
        }

        public static void Eliminar(int idPregunta)
        {
            ValidacionesCrud.ValidarId(idPregunta);
            PreguntaDatos.Eliminar(idPregunta);
        }
    }
}