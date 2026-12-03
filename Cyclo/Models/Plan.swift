//
//  Plan.swift
//  Cyclo
//

import Foundation

// Planes de Cyclo. Precios más IVA, mes a mes (los puso Fidel el 11 de noviembre de 2026).
enum Plan: String, CaseIterable, Identifiable {
    case basico, pro, max, ilimitado

    var id: String { rawValue }

    // Los que se contratan desde la app. Ilimitado se cotiza en una cita.
    static var contratables: [Plan] { [.basico, .pro, .max] }

    var nombre: String {
        switch self {
        case .basico: "Básico"
        case .pro: "Pro"
        case .max: "Max"
        case .ilimitado: "Ilimitado"
        }
    }

    var lema: String {
        switch self {
        case .basico: "Nadie se queda sin respuesta"
        case .pro: "De la pregunta a la cita"
        case .max: "Tu atención, operada completa"
        case .ilimitado: "A la medida de tu grupo"
        }
    }

    var mensualidad: Double {
        switch self {
        case .basico: 6_999
        case .pro: 10_999
        case .max: 14_999
        case .ilimitado: 0
        }
    }

    var instalacion: Double {
        switch self {
        case .basico: 9_999
        case .pro: 14_999
        case .max: 30_000
        case .ilimitado: 0
        }
    }

    // Personas distintas que atiende al mes (0 = sin límite)
    var limitePersonas: Int {
        switch self {
        case .basico: 300
        case .pro: 600
        case .max: 1_200
        case .ilimitado: 0
        }
    }

    // El plan Básico contesta, pregunta, guarda contactos, avisa y pasa a una persona, pero no agenda
    var incluyeAgenda: Bool { self != .basico }

    // De Pro en adelante: seguimiento a quien no regresó, lista de citas cada mañana y reporte cada lunes
    var incluyeSeguimiento: Bool { self != .basico }

    var recomendado: Bool { self == .pro }

    var icono: String {
        switch self {
        case .basico: "bubble.left.and.bubble.right.fill"
        case .pro: "calendar.badge.checkmark"
        case .max: "person.3.fill"
        case .ilimitado: "infinity"
        }
    }

    var beneficios: [String] {
        switch self {
        case .basico:
            [
                "Contesta 24/7 con la información de tu negocio",
                "Hace las preguntas que tú necesitas",
                "Guarda cada contacto con lo que busca",
                "Te avisa de cada prospecto",
                "Pasa a una persona lo que no sabe"
            ]
        case .pro:
            [
                "Todo lo del plan Básico",
                "Agenda, reagenda y cancela citas",
                "Recordatorio 24 h y 2 h antes",
                "Seguimiento a quien no regresó",
                "Lista de citas cada mañana y reporte cada lunes"
            ]
        case .max:
            [
                "Todo lo del plan Pro",
                "Reparte a los clientes entre tu equipo",
                "Te avisa si nadie toma a un cliente en 10 minutos",
                "Se conecta con tu sistema",
                "Mide a tu equipo"
            ]
        case .ilimitado:
            // Solo lo que dicen las notas: para grupos, sin límite, uso razonable y precio en cita
            [
                "Para grupos",
                "Sin límite de personas, con uso razonable",
                "Precio en cita"
            ]
        }
    }
}
