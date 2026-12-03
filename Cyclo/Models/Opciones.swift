//
//  Opciones.swift
//  Cyclo
//
//  Enums que usan los modelos. En SwiftData se guardan como texto (rawValue)
//  y cada modelo tiene una propiedad calculada para leerlos como enum.
//

import SwiftUI

// MARK: - Giro del negocio

enum Giro: String, CaseIterable, Identifiable {
    case dental, consultorio, inmobiliaria, autos, despacho, escuela, salon, hotel, otro

    var id: String { rawValue }

    var nombre: String {
        switch self {
        case .dental: "Clínica dental"
        case .consultorio: "Consultorio médico"
        case .inmobiliaria: "Inmobiliaria"
        case .autos: "Agencia de autos"
        case .despacho: "Despacho contable"
        case .escuela: "Escuela privada"
        case .salon: "Salón de eventos"
        case .hotel: "Hotel"
        case .otro: "Otro negocio"
        }
    }

    var icono: String {
        switch self {
        case .dental: "cross.case.fill"
        case .consultorio: "stethoscope"
        case .inmobiliaria: "house.fill"
        case .autos: "car.fill"
        case .despacho: "briefcase.fill"
        case .escuela: "graduationcap.fill"
        case .salon: "party.popper.fill"
        case .hotel: "bed.double.fill"
        case .otro: "storefront.fill"
        }
    }

    // Lo que más le preguntan a cada giro (se usa en los datos de ejemplo y al agendar)
    var servicios: [String] {
        switch self {
        case .dental: ["Limpieza dental", "Blanqueamiento", "Ortodoncia", "Implante", "Valoración"]
        case .consultorio: ["Consulta general", "Chequeo anual", "Certificado médico", "Seguimiento", "Valoración"]
        case .inmobiliaria: ["Casa en venta", "Departamento en renta", "Terreno", "Local comercial", "Avalúo"]
        case .autos: ["Prueba de manejo", "Cotización de auto nuevo", "Servicio de mantenimiento", "Seminuevos", "Financiamiento"]
        case .despacho: ["Declaración anual", "Contabilidad mensual", "Alta en el SAT", "Asesoría fiscal", "Nómina"]
        case .escuela: ["Informes de inscripción", "Recorrido por la escuela", "Becas", "Examen de admisión", "Colegiaturas"]
        case .salon: ["Boda", "XV años", "Evento empresarial", "Bautizo", "Cotización de banquete"]
        case .hotel: ["Reservación", "Habitación doble", "Paquete de fin de semana", "Evento", "Grupo"]
        case .otro: ["Información general", "Cotización", "Pedido", "Servicio", "Visita"]
        }
    }

    // Cómo se le dice a la cita en cada giro
    var palabraCita: String {
        switch self {
        case .inmobiliaria: "visita"
        case .autos: "cita en la agencia"
        case .despacho: "asesoría"
        case .escuela: "visita"
        case .salon, .hotel: "visita"
        default: "cita"
        }
    }
}

// MARK: - Prospectos

enum EtapaProspecto: String, CaseIterable, Identifiable {
    case nuevo, calificado, conCita, cliente, perdido

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .nuevo: "Nuevo"
        case .calificado: "Calificado"
        case .conCita: "Con cita"
        case .cliente: "Cliente"
        case .perdido: "Perdido"
        }
    }

    var icono: String {
        switch self {
        case .nuevo: "sparkles"
        case .calificado: "checkmark.seal.fill"
        case .conCita: "calendar.badge.checkmark"
        case .cliente: "star.fill"
        case .perdido: "xmark.circle"
        }
    }

    var color: Color {
        switch self {
        case .nuevo: .crema
        case .calificado, .conCita, .cliente: .cyclo   // ser cliente es un logro, no un aviso
        case .perdido: .textoSecundario
        }
    }
}

// La IA califica a cada prospecto de 0 a 100
enum Temperatura: String, CaseIterable, Identifiable {
    case caliente, tibio, frio

    var id: String { rawValue }

    init(puntaje: Int) {
        if puntaje >= 75 {
            self = .caliente
        } else if puntaje >= 45 {
            self = .tibio
        } else {
            self = .frio
        }
    }

    var titulo: String {
        switch self {
        case .caliente: "Caliente"
        case .tibio: "Tibio"
        case .frio: "Frío"
        }
    }

    var plural: String {
        switch self {
        case .caliente: "Calientes"
        case .tibio: "Tibios"
        case .frio: "Fríos"
        }
    }

    var icono: String {
        switch self {
        case .caliente: "flame.fill"
        case .tibio: "thermometer.medium"
        case .frio: "snowflake"
        }
    }

    var color: Color {
        switch self {
        case .caliente: .ambar
        case .tibio: .cyclo
        case .frio: .textoSecundario
        }
    }
}

// MARK: - Conversaciones

enum EstadoConversacion: String, CaseIterable, Identifiable {
    case asistente, equipo, resuelta

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .asistente: "Contesta tu asistente"
        case .equipo: "Con tu equipo"
        case .resuelta: "Resuelta"
        }
    }

    var icono: String {
        switch self {
        case .asistente: "waveform"
        case .equipo: "person.wave.2.fill"
        case .resuelta: "checkmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .asistente: .cyclo
        case .equipo: .ambar
        case .resuelta: .textoSecundario
        }
    }
}

enum AutorMensaje: String {
    case cliente     // la persona que escribe al negocio
    case asistente   // la IA de Cyclo
    case equipo      // el dueño o alguien del equipo
    case sistema     // lo que pasa detrás (bitácora dentro del chat)
}

// MARK: - Citas

enum EstadoCita: String, CaseIterable, Identifiable {
    case confirmada, realizada, noLlego, cancelada

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .confirmada: "Confirmada"
        case .realizada: "Atendida"
        case .noLlego: "No llegó"
        case .cancelada: "Cancelada"
        }
    }

    var icono: String {
        switch self {
        case .confirmada: "checkmark.circle.fill"
        case .realizada: "checkmark.seal.fill"
        case .noLlego: "person.crop.circle.badge.xmark"
        case .cancelada: "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .confirmada: .cyclo
        case .realizada: .crema
        case .noLlego: .ambar
        case .cancelada: .textoSecundario
        }
    }
}

// MARK: - Suscripciones y cobros

enum EstadoSuscripcion: String, CaseIterable, Identifiable {
    case prueba, activa, pausada, cancelada

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .prueba: "Prueba de 30 días"
        case .activa: "Activa"
        case .pausada: "En pausa"
        case .cancelada: "Cancelada"
        }
    }

    var icono: String {
        switch self {
        case .prueba: "hourglass"
        case .activa: "checkmark.circle.fill"
        case .pausada: "pause.circle.fill"
        case .cancelada: "xmark.circle.fill"
        }
    }

    var color: Color {
        switch self {
        case .prueba: .ambar
        case .activa: .cyclo
        case .pausada: .crema
        case .cancelada: .textoSecundario
        }
    }
}

// Las dos formas de conectar el WhatsApp (alta.cycloai.mx)
enum Conexion: String, CaseIterable, Identifiable {
    case coexistencia, nuevo

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .coexistencia: "Ya uso WhatsApp Business"
        case .nuevo: "Usar un número nuevo"
        }
    }

    var corto: String {
        switch self {
        case .coexistencia: "Mismo número"
        case .nuevo: "Número nuevo"
        }
    }

    var icono: String {
        switch self {
        case .coexistencia: "qrcode.viewfinder"
        case .nuevo: "simcard.fill"
        }
    }

    var detalle: String {
        switch self {
        case .coexistencia:
            "Escaneas un código con tu celular y sigues usando WhatsApp Business. Tú y tu asistente contestan desde el mismo número. Se copian tus contactos y hasta 6 meses de chats, si lo permite."
        case .nuevo:
            "El número no puede estar en ningún WhatsApp. Te llega un código por SMS o llamada y solo contesta tu asistente."
        }
    }
}

enum EstadoCobro {
    case pagado, pendiente, vencido

    var titulo: String {
        switch self {
        case .pagado: "Pagado"
        case .pendiente: "Pendiente"
        case .vencido: "Vencido"
        }
    }

    var icono: String {
        switch self {
        case .pagado: "checkmark.circle.fill"
        case .pendiente: "clock.fill"
        case .vencido: "exclamationmark.triangle.fill"
        }
    }

    var color: Color {
        switch self {
        case .pagado: .cyclo
        case .pendiente, .vencido: .ambar
        }
    }
}

// A Cyclo se le paga por transferencia (es la única forma que está en las notas del negocio).
// En la app el pago es un registro simulado: "Ya hice la transferencia".
enum MetodoPago: String, CaseIterable, Identifiable {
    case transferencia

    var id: String { rawValue }

    var titulo: String {
        switch self {
        case .transferencia: "Transferencia"
        }
    }

    var icono: String {
        switch self {
        case .transferencia: "building.columns.fill"
        }
    }

    var instrucciones: String {
        switch self {
        case .transferencia: "El pago se confirma en cuanto se refleja la transferencia."
        }
    }
}

// MARK: - Bitácora de la IA (lo que pasa detrás)

enum TipoEvento: String, CaseIterable {
    case respondio, guardo, califico, agendo, recordo, seguimiento, persona, reporte, ajuste

    // Verbo corto, en voz de máquina
    var verbo: String {
        switch self {
        case .respondio: "respondió"
        case .guardo: "guardó contacto"
        case .califico: "calificó"
        case .agendo: "agendó"
        case .recordo: "recordatorio"
        case .seguimiento: "seguimiento"
        case .persona: "pasó a persona"
        case .reporte: "reporte"
        case .ajuste: "ajuste"
        }
    }

    var icono: String {
        switch self {
        case .respondio: "text.bubble.fill"
        case .guardo: "person.badge.plus"
        case .califico: "gauge.with.needle.fill"
        case .agendo: "calendar.badge.plus"
        case .recordo: "bell.fill"
        case .seguimiento: "arrow.uturn.forward"
        case .persona: "person.wave.2.fill"
        case .reporte: "doc.text.fill"
        case .ajuste: "slider.horizontal.3"
        }
    }

    var color: Color {
        switch self {
        case .persona: .ambar
        default: .cyclo
        }
    }
}
