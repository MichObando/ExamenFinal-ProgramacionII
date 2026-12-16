using System;
using System.Collections.Generic;
using ExamenUH.CapaDatos;
using ExamenUH.Entidades;

namespace ExamenUH.CapaLogica
{
    /// <summary>Reglas del examen: calificar, decidir si aprueba, resultado e historial.</summary>
    public class Examen_logica
    {
        public const decimal NotaMinima = 70;

        public static int Iniciar(int idUsuario)
        {
            ValidacionesCrud.ValidarId(idUsuario);
            return ExamenDatos.Iniciar(idUsuario);
        }

        public static List<cls_pregunta> Preguntas(int idIntento)
        {
            return ExamenDatos.Preguntas(idIntento);
        }

        public static void GuardarEleccion(int idIntento, int idPregunta, int idRespuesta)
        {
            ExamenDatos.GuardarEleccion(idIntento, idPregunta, idRespuesta);
        }

        /// <summary>Calcula la nota (0 a 100) y la guarda en el intento.</summary>
        public static decimal Finalizar(int idIntento)
        {
            List<cls_pregunta> preguntas = ExamenDatos.Preguntas(idIntento);
            int aciertos = 0;
            foreach (cls_pregunta p in preguntas)
            {
                cls_respuesta correcta = PreguntaDatos.ListarRespuestas(p.id).Find(r => r.correcta);
                if (correcta != null && correcta.id == p.idRespuestaElegida) aciertos++;
            }
            decimal nota = CalcularNota(aciertos, preguntas.Count);
            ExamenDatos.Finalizar(idIntento, nota);
            return nota;
        }

        public static decimal CalcularNota(int aciertos, int total)
        {
            if (total == 0) return 0;
            return Math.Round(100m * aciertos / total, 2);
        }

        public static bool Aprobo(decimal nota)
        {
            return nota >= NotaMinima;
        }

        /// <summary>Devuelve el detalle; la lista sale vacía si el intento no es de ese usuario.</summary>
        public static List<cls_respuestaIntento> Resultado(int idIntento, int idUsuario, out cls_intento intento)
        {
            return ExamenDatos.Resultado(idIntento, idUsuario, out intento);
        }

        public static List<cls_intento> Historial(int idUsuario)
        {
            return ExamenDatos.Historial(idUsuario);
        }
    }
}
