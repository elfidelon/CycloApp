//
//  EventoIA.swift
//  Cyclo
//

import Foundation
import SwiftData

// Una línea de la bitácora: lo que hizo el asistente detrás del chat
@Model
final class EventoIA {
    var tipo: String            // TipoEvento.rawValue
    var detalle: String
    var fecha: Date

    init(tipo: TipoEvento, detalle: String, fecha: Date = .now) {
        self.tipo = tipo.rawValue
        self.detalle = detalle
        self.fecha = fecha
    }

    var tipoEvento: TipoEvento {
        TipoEvento(rawValue: tipo) ?? .respondio
    }
}

// Todos los modelos de la base de datos local
enum Esquema {
    static let modelos: [any PersistentModel.Type] = [
        Cuenta.self,
        Suscripcion.self,
        Cobro.self,
        Prospecto.self,
        Conversacion.self,
        Mensaje.self,
        Cita.self,
        EventoIA.self
    ]
}
