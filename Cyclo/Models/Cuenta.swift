//
//  Cuenta.swift
//  Cyclo
//

import Foundation
import SwiftData

// El negocio que se registró en Cyclo y cómo quiere que trabaje su asistente.
// Hay una sola cuenta en el teléfono: si no existe, la app muestra el alta.
@Model
final class Cuenta {
    var nombreNegocio: String
    var giro: String            // Giro.rawValue
    var dueno: String
    var correo: String
    var ciudad: String
    var fechaRegistro: Date

    // Ajustes del asistente
    var asistenteActivo: Bool
    var hablaDeUsted: Bool
    var pausaHoras: Int         // horas que se calla el asistente cuando contesta el dueño
    var avisosPorCorreo: Bool
    var listaDeCitasDiaria: Bool
    var infoNegocio: String     // lo que el asistente sabe del negocio (aprobado por el dueño)
    var pasarAPersona: String   // cuándo pasa la conversación a alguien del equipo

    init(nombreNegocio: String,
         giro: Giro,
         dueno: String,
         correo: String,
         ciudad: String,
         fechaRegistro: Date = .now,
         asistenteActivo: Bool = true,
         hablaDeUsted: Bool = false,
         pausaHoras: Int = 12,
         avisosPorCorreo: Bool = true,
         listaDeCitasDiaria: Bool = true,
         infoNegocio: String = "",
         pasarAPersona: String = "") {
        self.nombreNegocio = nombreNegocio
        self.giro = giro.rawValue
        self.dueno = dueno
        self.correo = correo
        self.ciudad = ciudad
        self.fechaRegistro = fechaRegistro
        self.asistenteActivo = asistenteActivo
        self.hablaDeUsted = hablaDeUsted
        self.pausaHoras = pausaHoras
        self.avisosPorCorreo = avisosPorCorreo
        self.listaDeCitasDiaria = listaDeCitasDiaria
        self.infoNegocio = infoNegocio
        self.pasarAPersona = pasarAPersona
    }

    var tipoGiro: Giro {
        get { Giro(rawValue: giro) ?? .otro }
        set { giro = newValue.rawValue }
    }

    var primerNombre: String {
        dueno.components(separatedBy: " ").first ?? dueno
    }
}
