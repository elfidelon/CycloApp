//
//  DatosDemo.swift
//  Cyclo
//
//  Actividad de ejemplo del asistente para enseñar la app (datos de mock).
//  Al conectar el WhatsApp se copian los chats y la IA los califica:
//  aquí se simula eso con personas inventadas y los servicios del giro elegido.
//

import Foundation
import SwiftData

enum DatosDemo {

    // MARK: - Personas de ejemplo (nombres inventados)
    // Teléfonos con el patrón 477 000 0XXX: en México ningún número local empieza con 0,
    // así que no son de nadie y los botones de WhatsApp no abren el chat de una persona real.

    private static let personas: [(nombre: String, telefono: String)] = [
        ("Mariana López", "477 000 0001"),
        ("Jorge Ramírez", "477 000 0002"),
        ("Daniela Torres", "477 000 0003"),
        ("Luis Hernández", "477 000 0004"),
        ("Sofía Martínez", "477 000 0005"),
        ("Carlos Méndez", "477 000 0006"),
        ("Valeria Ruiz", "477 000 0007"),
        ("Andrés Navarro", "477 000 0008"),
        ("Fernanda Castillo", "477 000 0009"),
        ("Ricardo Ortiz", "477 000 0010")
    ]

    // Cómo fue cada conversación
    private enum Guion {
        case agendo, precioEspecial, pago, informacion, seguimiento, perdido
    }

    private struct Ficha {
        let puntaje: Int
        let etapa: EtapaProspecto
        let paraCuando: String
        let guion: Guion
        let minutosAtras: Int        // hace cuánto fue el último mensaje
        let servicio: Int            // índice en giro.servicios
        var diaCita: Int? = nil      // días a partir de hoy
        var horaCita = 10
        var minutoCita = 0
        var estadoCita: EstadoCita = .confirmada
        var noLeidos = 0
    }

    private static let fichas: [Ficha] = [
        Ficha(puntaje: 94, etapa: .conCita, paraCuando: "Hoy mismo", guion: .agendo, minutosAtras: 25, servicio: 0, diaCita: 0, horaCita: -2),
        Ficha(puntaje: 89, etapa: .conCita, paraCuando: "Esta semana", guion: .agendo, minutosAtras: 80, servicio: 1, diaCita: 1, horaCita: 10, minutoCita: 30),
        Ficha(puntaje: 83, etapa: .calificado, paraCuando: "Este mes", guion: .precioEspecial, minutosAtras: 140, servicio: 2, noLeidos: 2),
        Ficha(puntaje: 78, etapa: .cliente, paraCuando: "Ya vino", guion: .agendo, minutosAtras: 7_200, servicio: 4, diaCita: -2, horaCita: 11, estadoCita: .realizada),
        Ficha(puntaje: 71, etapa: .calificado, paraCuando: "Este mes", guion: .informacion, minutosAtras: 320, servicio: 3, noLeidos: 1),
        Ficha(puntaje: 66, etapa: .conCita, paraCuando: "En dos semanas", guion: .agendo, minutosAtras: 560, servicio: 1, diaCita: 3, horaCita: 12),
        Ficha(puntaje: 55, etapa: .nuevo, paraCuando: "Sin fecha", guion: .seguimiento, minutosAtras: 1_500, servicio: 0),
        Ficha(puntaje: 48, etapa: .calificado, paraCuando: "Esta semana", guion: .pago, minutosAtras: 190, servicio: 4, noLeidos: 1),
        Ficha(puntaje: 34, etapa: .nuevo, paraCuando: "Sin fecha", guion: .informacion, minutosAtras: 2_200, servicio: 2),
        Ficha(puntaje: 18, etapa: .perdido, paraCuando: "No dijo", guion: .perdido, minutosAtras: 4_300, servicio: 3)
    ]

    // Citas que no vienen de un chat (las agendó el equipo o vienen de antes)
    private static let otrasCitas: [(nombre: String, telefono: String, servicio: Int, dia: Int, hora: Int, minuto: Int, estado: EstadoCita, porIA: Bool)] = [
        ("Patricia Gómez", "477 000 0011", 4, 0, -1, 30, .confirmada, false),
        ("Roberto Sánchez", "477 000 0012", 0, 2, 16, 0, .confirmada, true),
        ("Lucía Pérez", "477 000 0013", 1, -1, 13, 0, .noLlego, true),
        ("Tomás Aguilar", "477 000 0014", 2, 1, 17, 30, .cancelada, true),
        ("Gabriela Flores", "477 000 0015", 3, 4, 9, 30, .confirmada, true)
    ]

    // MARK: - Cargar todo después del alta

    static func cargar(cuenta: Cuenta, suscripcion: Suscripcion, en contexto: ModelContext) {
        let giro = cuenta.tipoGiro
        let plan = suscripcion.tipoPlan
        let agenda = plan.incluyeAgenda

        for (indice, ficha) in fichas.enumerated() {
            let persona = personas[indice]
            var guion = ficha.guion
            var etapa = ficha.etapa
            var paraCuando = ficha.paraCuando

            // El plan Básico no agenda ni da seguimiento: esas conversaciones quedan como información
            if !agenda && guion == .agendo {
                guion = .informacion
                etapa = .calificado
                paraCuando = "Sin fecha"
            }
            if !plan.incluyeSeguimiento && guion == .seguimiento {
                guion = .informacion
            }

            var cita: Date? = nil
            if agenda, let dia = ficha.diaCita {
                cita = fecha(dia: dia, hora: ficha.horaCita, minuto: ficha.minutoCita)
            }

            crearHistoria(
                nombre: persona.nombre,
                telefono: persona.telefono,
                servicio: giro.servicios[ficha.servicio % giro.servicios.count],
                puntaje: ficha.puntaje,
                etapa: etapa,
                paraCuando: paraCuando,
                guion: guion,
                ultima: Date.now.addingTimeInterval(-Double(ficha.minutosAtras) * 60),
                cita: cita,
                estadoCita: ficha.estadoCita,
                noLeidos: ficha.noLeidos,
                plan: plan,
                cuenta: cuenta,
                en: contexto
            )
        }

        if agenda {
            for otra in otrasCitas {
                let cita = Cita(
                    servicio: giro.servicios[otra.servicio % giro.servicios.count],
                    cliente: otra.nombre,
                    telefono: otra.telefono,
                    fecha: fecha(dia: otra.dia, hora: otra.hora, minuto: otra.minuto),
                    duracionMin: 45,
                    estado: otra.estado,
                    agendadaPorIA: otra.porIA
                )
                contexto.insert(cita)
            }
        }

        // Números del mes y eventos generales de la bitácora
        suscripcion.personasEsteMes = Int(Double(suscripcion.tipoPlan.limitePersonas) * 0.36)
        suscripcion.respuestasHoy = 38

        let ahora = Date.now
        // El reporte de cada lunes es de Pro en adelante
        if plan.incluyeSeguimiento {
            Operaciones.registrar(.reporte, "reporte de la semana · \(suscripcion.numero)",
                                  fecha: ultimoLunes(antesDe: ahora), en: contexto)
        }
        Operaciones.registrar(.respondio, "38 mensajes hoy · \(suscripcion.numero)",
                              fecha: ahora.addingTimeInterval(-120), en: contexto)

        // La historia de la demo empieza días atrás, así que el número se conectó antes de ella
        let eventos = (try? contexto.fetch(FetchDescriptor<EventoIA>())) ?? []
        if let primero = eventos.map(\.fecha).min() {
            let conectado = primero.addingTimeInterval(-3600)
            suscripcion.fechaInicio = conectado
            suscripcion.proximoCobro = Calendar.current.date(byAdding: .day, value: 30, to: conectado) ?? conectado
            for evento in eventos where evento.tipoEvento == .ajuste {
                evento.fecha = conectado
            }
        }
    }

    // MARK: - Una conversación completa: prospecto, chat, cita y bitácora

    private static func crearHistoria(nombre: String,
                                      telefono: String,
                                      servicio: String,
                                      puntaje: Int,
                                      etapa: EtapaProspecto,
                                      paraCuando: String,
                                      guion: Guion,
                                      ultima: Date,
                                      cita: Date?,
                                      estadoCita: EstadoCita,
                                      noLeidos: Int,
                                      plan: Plan,
                                      cuenta: Cuenta,
                                      en contexto: ModelContext) {
        let primerNombre = nombre.components(separatedBy: " ").first ?? nombre
        let giro = cuenta.tipoGiro
        let lineas = guionDeMensajes(guion, primerNombre: primerNombre, servicio: servicio,
                                     negocio: cuenta.nombreNegocio, giro: giro, cita: cita,
                                     deUsted: cuenta.hablaDeUsted, plan: plan)
        let primera = ultima.addingTimeInterval(-Double(lineas.count - 1) * 95)

        // Prospecto
        let prospecto = Prospecto(
            nombre: nombre,
            telefono: telefono,
            interes: servicio,
            paraCuando: paraCuando,
            puntaje: puntaje,
            etapa: etapa,
            resumenIA: resumen(guion, servicio: servicio, paraCuando: paraCuando, etapa: etapa, plan: plan),
            fechaContacto: primera,
            ultimaActividad: ultima
        )
        contexto.insert(prospecto)

        // Conversación
        let motivo = motivoImportante(guion, cita: cita)
        let estado: EstadoConversacion
        switch guion {
        case .precioEspecial, .pago: estado = .equipo
        default: estado = (etapa == .cliente || etapa == .perdido) ? .resuelta : .asistente
        }
        let conversacion = Conversacion(
            contacto: nombre,
            telefono: telefono,
            estado: estado,
            importante: !motivo.isEmpty,
            motivo: motivo,
            noLeidos: noLeidos,
            ultimaFecha: ultima
        )
        contexto.insert(conversacion)
        conversacion.prospecto = prospecto

        for (indice, linea) in lineas.enumerated() {
            let mensaje = Mensaje(texto: linea.texto, autor: linea.autor,
                                  fecha: primera.addingTimeInterval(Double(indice) * 95))
            contexto.insert(mensaje)
            mensaje.conversacion = conversacion
        }

        // Cita
        if let cita {
            let nueva = Cita(servicio: servicio, cliente: nombre, telefono: telefono, fecha: cita,
                             duracionMin: 45, estado: estadoCita, agendadaPorIA: true)
            contexto.insert(nueva)
            nueva.prospecto = prospecto
            let agendada = primera.addingTimeInterval(5 * 95)
            Operaciones.registrar(.agendo, "\(servicio) · \(nombre) · \(Formatos.fechaCorta(cita)) \(Formatos.hora(cita))",
                                  fecha: agendada, en: contexto)
            // El recordatorio de 24 h se registra a su hora, solo si ya pasó y fue después de agendar
            let recordatorio = cita.addingTimeInterval(-24 * 3600)
            if recordatorio > agendada && recordatorio <= .now {
                Operaciones.registrar(.recordo, "24 h antes · \(nombre) · \(servicio)",
                                      fecha: recordatorio, en: contexto)
            }
        }

        // Bitácora
        Operaciones.registrar(.guardo, "\(nombre) · busca \(Formatos.minuscula(servicio))",
                              fecha: primera.addingTimeInterval(60), en: contexto)
        Operaciones.registrar(.califico, "\(nombre) · \(puntaje) pts · \(Temperatura(puntaje: puntaje).titulo.lowercased())",
                              fecha: primera.addingTimeInterval(150), en: contexto)
        switch guion {
        case .precioEspecial, .pago:
            Operaciones.registrar(.persona, "\(nombre) · \(motivo.lowercased())",
                                  fecha: primera.addingTimeInterval(3 * 95), en: contexto)
        case .seguimiento where plan.incluyeSeguimiento, .perdido where plan.incluyeSeguimiento:
            Operaciones.registrar(.seguimiento, "\(nombre) · no regresó",
                                  fecha: primera.addingTimeInterval(2 * 95), en: contexto)
        default:
            break
        }
    }

    // MARK: - Textos

    private typealias Linea = (autor: AutorMensaje, texto: String)

    private static func guionDeMensajes(_ guion: Guion, primerNombre: String, servicio: String,
                                        negocio: String, giro: Giro, cita: Date?, deUsted: Bool,
                                        plan: Plan) -> [Linea] {
        let s = Formatos.minuscula(servicio)
        // El asistente habla de tú o de usted según lo eligió el dueño
        func t(_ tu: String, _ usted: String) -> String { deUsted ? usted : tu }

        switch guion {
        case .agendo:
            let cuando = cita.map { cuandoTexto($0) } ?? "mañana"
            let hora = cita.map { Formatos.hora($0) } ?? "10:00"
            let fechaCita = cita.map { "\(Formatos.fechaCorta($0)) \(Formatos.hora($0))" } ?? ""
            return [
                (.cliente, "Hola, buenas noches. ¿Me pueden dar informes de \(s)?"),
                (.asistente, t("¡Hola! Soy el asistente de \(negocio). Con gusto te ayudo con \(s). ¿Me compartes tu nombre y para cuándo lo buscas?",
                               "¡Hola! Soy el asistente de \(negocio). Con gusto le ayudo con \(s). ¿Me comparte su nombre y para cuándo lo busca?")),
                (.cliente, "Soy \(primerNombre). Lo antes posible, porfa"),
                (.asistente, t("Gracias, \(primerNombre). Tengo lugar \(cuando) a las \(hora). ¿Te lo aparto?",
                               "Gracias, \(primerNombre). Tengo lugar \(cuando) a las \(hora). ¿Se lo aparto?")),
                (.cliente, "Sí, va"),
                (.sistema, "agendó · \(servicio) · \(fechaCita)"),
                (.asistente, t("Listo, quedó tu \(giro.palabraCita). Te mando un recordatorio un día antes y dos horas antes. Si necesitas cambiarla, aquí mismo me dices.",
                               "Listo, quedó su \(giro.palabraCita). Le mando un recordatorio un día antes y dos horas antes. Si necesita cambiarla, aquí mismo me dice."))
            ]
        case .precioEspecial:
            return [
                (.cliente, "Hola, quiero informes de \(s) para varias personas"),
                (.asistente, t("¡Hola! Claro que sí. ¿Para cuántas personas y para qué fecha?",
                               "¡Hola! Claro que sí. ¿Para cuántas personas y para qué fecha?")),
                (.cliente, "Somos 6 y sería este mes. ¿Me pueden hacer un precio especial?"),
                (.asistente, t("Los descuentos los autoriza una persona del equipo. Ya le pasé tu mensaje y te escriben en cuanto estén disponibles.",
                               "Los descuentos los autoriza una persona del equipo. Ya le pasé su mensaje y le escriben en cuanto estén disponibles.")),
                (.sistema, "pasó a una persona · pide precio especial para 6 personas"),
                (.cliente, "Perfecto, gracias. Quedo pendiente")
            ]
        case .pago:
            return [
                (.cliente, "Buenas tardes, hice una transferencia ayer y no me han confirmado"),
                (.asistente, t("Gracias por avisar. Los pagos los revisa una persona del equipo; ya le pasé tu mensaje con tus datos.",
                               "Gracias por avisar. Los pagos los revisa una persona del equipo; ya le pasé su mensaje con sus datos.")),
                (.sistema, "pasó a una persona · pregunta por un pago"),
                (.cliente, "Ok, aquí espero")
            ]
        case .informacion where !plan.incluyeAgenda:
            // Básico no agenda: pregunta para cuándo y no ofrece cita
            return [
                (.cliente, "¿Qué precio tiene \(s)?"),
                (.asistente, t("Hola, gracias por escribir a \(negocio). El precio depende de lo que necesites. ¿Para cuándo lo buscas?",
                               "Hola, gracias por escribir a \(negocio). El precio depende de lo que necesite. ¿Para cuándo lo busca?")),
                (.cliente, "Déjame ver mis horarios y te aviso"),
                (.asistente, t("Claro. Aquí sigo cuando lo tengas.", "Claro. Aquí sigo cuando lo tenga."))
            ]
        case .informacion:
            return [
                (.cliente, "¿Qué precio tiene \(s)?"),
                (.asistente, t("Hola, gracias por escribir a \(negocio). El precio depende de lo que necesites. Si quieres, te aparto una \(giro.palabraCita) para darte el precio exacto. ¿Qué días te quedan mejor?",
                               "Hola, gracias por escribir a \(negocio). El precio depende de lo que necesite. Si gusta, le aparto una \(giro.palabraCita) para darle el precio exacto. ¿Qué días le quedan mejor?")),
                (.cliente, "Déjame ver mis horarios y te aviso"),
                (.asistente, t("Claro. Aquí sigo cuando lo tengas.", "Claro. Aquí sigo cuando lo tenga."))
            ]
        case .seguimiento:
            return [
                (.cliente, "Información de \(s), por favor"),
                (.asistente, t("¡Hola! Con gusto. ¿Para cuándo lo necesitas?", "¡Hola! Con gusto. ¿Para cuándo lo necesita?")),
                (.sistema, "seguimiento · no regresó"),
                (.asistente, t("Hola de nuevo, \(primerNombre). ¿Pudiste revisar la información? Si quieres te aparto un horario esta semana.",
                               "Hola de nuevo, \(primerNombre). ¿Pudo revisar la información? Si gusta le aparto un horario esta semana."))
            ]
        case .perdido where !plan.incluyeSeguimiento:
            // Básico no da seguimiento ni ofrece horarios
            return [
                (.cliente, "¿Tienen \(s)?"),
                (.asistente, t("¡Hola! Sí, con gusto. ¿Para cuándo lo buscas?", "¡Hola! Sí, con gusto. ¿Para cuándo lo busca?")),
                (.cliente, "Gracias, por ahora no")
            ]
        case .perdido:
            return [
                (.cliente, "¿Tienen \(s)?"),
                (.asistente, t("¡Hola! Sí, con gusto. ¿Para cuándo lo buscas?", "¡Hola! Sí, con gusto. ¿Para cuándo lo busca?")),
                (.sistema, "seguimiento · no regresó"),
                (.asistente, t("Hola, \(primerNombre). ¿Te ayudo a apartar un horario?", "Hola, \(primerNombre). ¿Le ayudo a apartar un horario?")),
                (.cliente, "Gracias, por ahora no")
            ]
        }
    }

    private static func resumen(_ guion: Guion, servicio: String, paraCuando: String,
                                etapa: EtapaProspecto, plan: Plan) -> String {
        let s = Formatos.minuscula(servicio)
        switch guion {
        case .agendo:
            let final = etapa == .cliente ? "Ya vino a su cita." : "Tiene cita confirmada con recordatorio."
            return "Busca \(s) (\(paraCuando.lowercased())). Dio su nombre y aceptó el primer horario que se le ofreció. \(final)"
        case .precioEspecial:
            return "Grupo de 6 personas interesado en \(s) este mes. Pidió precio especial: lo tiene que autorizar alguien del equipo. Buena oportunidad."
        case .pago:
            return "Dice que hizo una transferencia ayer y no le han confirmado. Hay que revisar el pago y contestarle."
        case .informacion:
            return "Pidió precio de \(s). No dio fecha; quedó de revisar sus horarios."
        case .seguimiento:
            let final = plan.incluyeSeguimiento ? " Se le mandó seguimiento." : ""
            return "Pidió información de \(s) y no contestó cuándo lo necesita.\(final)"
        case .perdido:
            return "Preguntó por \(s) y dijo que por ahora no. Se puede retomar en un mes."
        }
    }

    private static func motivoImportante(_ guion: Guion, cita: Date?) -> String {
        switch guion {
        case .precioEspecial: return "Pide precio especial para 6 personas"
        case .pago: return "Pregunta por un pago"
        case .agendo:
            if let cita, Calendar.current.isDateInToday(cita) { return "Prospecto caliente: tiene cita hoy" }
            return ""
        default: return ""
        }
    }

    // MARK: - Ayudas

    // Fecha a partir de hoy. Una hora negativa en el día de hoy significa
    // "dentro de N horas", para que siempre haya citas próximas en la demo.
    // Esas horas caen en horario del negocio (a más tardar a las 18 h).
    private static func fecha(dia: Int, hora: Int, minuto: Int) -> Date {
        let calendario = Calendar.current
        let base = calendario.date(byAdding: .day, value: dia, to: .now) ?? .now
        var horaFinal = hora
        if hora < 0 {
            let horaActual = calendario.component(.hour, from: .now)
            horaFinal = min(18, max(9, horaActual + abs(hora)))
        }
        let resultado = calendario.date(bySettingHour: horaFinal, minute: minuto, second: 0, of: base) ?? base
        // De noche, "dentro de N horas" ya pasó: la cita se mueve a mañana
        if hora < 0 && resultado <= .now {
            let manana = calendario.date(byAdding: .day, value: 1, to: base) ?? base
            return calendario.date(bySettingHour: 12 + abs(hora), minute: minuto, second: 0, of: manana) ?? manana
        }
        return resultado
    }

    // El lunes más reciente antes de esta fecha, a la misma hora (para el reporte semanal)
    private static func ultimoLunes(antesDe fecha: Date) -> Date {
        let calendario = Calendar.current
        let dias = (calendario.component(.weekday, from: fecha) + 5) % 7   // lunes = 0 … domingo = 6
        return calendario.date(byAdding: .day, value: -(dias == 0 ? 7 : dias), to: fecha) ?? fecha
    }

    // "hoy", "mañana" o "el jueves, 4 dic"
    private static func cuandoTexto(_ fecha: Date) -> String {
        let calendario = Calendar.current
        if calendario.isDateInToday(fecha) { return "hoy" }
        if calendario.isDateInTomorrow(fecha) { return "mañana" }
        return "el " + Formatos.diaSemana(fecha)
    }
}
