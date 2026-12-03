//
//  Cita.swift
//  Cyclo
//

import Foundation
import SwiftData

// Una cita en la agenda del negocio (la aparta el asistente o el equipo)
@Model
final class Cita {
    var servicio: String
    var cliente: String
    var telefono: String
    var fecha: Date
    var duracionMin: Int
    var estado: String          // EstadoCita.rawValue
    var agendadaPorIA: Bool
    var recordatorio: Bool      // recordatorio por WhatsApp 24 h y 2 h antes
    var notas: String
    var prospecto: Prospecto?

    init(servicio: String,
         cliente: String,
         telefono: String,
         fecha: Date,
         duracionMin: Int = 45,
         estado: EstadoCita = .confirmada,
         agendadaPorIA: Bool = true,
         recordatorio: Bool = true,
         notas: String = "") {
        self.servicio = servicio
        self.cliente = cliente
        self.telefono = telefono
        self.fecha = fecha
        self.duracionMin = duracionMin
        self.estado = estado.rawValue
        self.agendadaPorIA = agendadaPorIA
        self.recordatorio = recordatorio
        self.notas = notas
    }

    var estadoCita: EstadoCita {
        get { EstadoCita(rawValue: estado) ?? .confirmada }
        set { estado = newValue.rawValue }
    }

    var fin: Date {
        fecha.addingTimeInterval(Double(duracionMin) * 60)
    }
}
