//
//  Suscripcion.swift
//  Cyclo
//

import Foundation
import SwiftData

// Un número de WhatsApp Business conectado a Cyclo con su plan.
// Un negocio puede tener varios (por ejemplo, una sucursal más).
@Model
final class Suscripcion {
    var plan: String            // Plan.rawValue
    var estado: String          // EstadoSuscripcion.rawValue
    var numero: String          // "+52 477 000 0100"
    var nombreVisible: String   // el nombre que ven los clientes en WhatsApp
    var conexion: String        // Conexion.rawValue
    var fechaInicio: Date
    var proximoCobro: Date
    var personasEsteMes: Int    // personas distintas que atendió el asistente este mes
    var respuestasHoy: Int

    @Relationship(deleteRule: .cascade, inverse: \Cobro.suscripcion)
    var cobros: [Cobro] = []

    init(plan: Plan,
         estado: EstadoSuscripcion,
         numero: String,
         nombreVisible: String,
         conexion: Conexion,
         fechaInicio: Date = .now,
         proximoCobro: Date,
         personasEsteMes: Int = 0,
         respuestasHoy: Int = 0) {
        self.plan = plan.rawValue
        self.estado = estado.rawValue
        self.numero = numero
        self.nombreVisible = nombreVisible
        self.conexion = conexion.rawValue
        self.fechaInicio = fechaInicio
        self.proximoCobro = proximoCobro
        self.personasEsteMes = personasEsteMes
        self.respuestasHoy = respuestasHoy
    }

    var tipoPlan: Plan {
        get { Plan(rawValue: plan) ?? .basico }
        set { plan = newValue.rawValue }
    }

    var estadoSuscripcion: EstadoSuscripcion {
        get { EstadoSuscripcion(rawValue: estado) ?? .activa }
        set { estado = newValue.rawValue }
    }

    var tipoConexion: Conexion {
        Conexion(rawValue: conexion) ?? .nuevo
    }

    var vigente: Bool {
        estadoSuscripcion != .cancelada
    }

    // Días que le quedan a la prueba, contados por día de calendario:
    // el día del alta quedan 30 y el último día queda 1
    var diasDePrueba: Int {
        let calendario = Calendar.current
        let inicio = calendario.startOfDay(for: fechaInicio)
        let fin = calendario.date(byAdding: .day, value: 30, to: inicio) ?? inicio
        let dias = calendario.dateComponents([.day], from: calendario.startOfDay(for: .now), to: fin).day ?? 0
        return max(0, dias)
    }

    var cobrosOrdenados: [Cobro] {
        cobros.sorted { $0.fecha > $1.fecha }
    }
}
