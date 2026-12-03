//
//  Prospecto.swift
//  Cyclo
//

import Foundation
import SwiftData

// Una persona que escribió al WhatsApp del negocio.
// El asistente guarda qué busca y para cuándo, y la califica de 0 a 100.
@Model
final class Prospecto {
    var nombre: String
    var telefono: String
    var interes: String         // qué busca
    var paraCuando: String
    var puntaje: Int            // 0 a 100, lo pone la IA
    var etapa: String           // EtapaProspecto.rawValue
    var resumenIA: String
    var notas: String           // notas del equipo
    var favorito: Bool
    var fechaContacto: Date
    var ultimaActividad: Date

    var conversacion: Conversacion?

    @Relationship(deleteRule: .nullify, inverse: \Cita.prospecto)
    var citas: [Cita] = []

    init(nombre: String,
         telefono: String,
         interes: String,
         paraCuando: String,
         puntaje: Int,
         etapa: EtapaProspecto = .nuevo,
         resumenIA: String = "",
         notas: String = "",
         favorito: Bool = false,
         fechaContacto: Date = .now,
         ultimaActividad: Date = .now) {
        self.nombre = nombre
        self.telefono = telefono
        self.interes = interes
        self.paraCuando = paraCuando
        self.puntaje = puntaje
        self.etapa = etapa.rawValue
        self.resumenIA = resumenIA
        self.notas = notas
        self.favorito = favorito
        self.fechaContacto = fechaContacto
        self.ultimaActividad = ultimaActividad
    }

    var etapaProspecto: EtapaProspecto {
        get { EtapaProspecto(rawValue: etapa) ?? .nuevo }
        set { etapa = newValue.rawValue }
    }

    var temperatura: Temperatura {
        Temperatura(puntaje: puntaje)
    }

    var primerNombre: String {
        nombre.components(separatedBy: " ").first ?? nombre
    }

    // Sigue en juego: no es cliente ni se perdió
    var abierto: Bool {
        etapaProspecto != .cliente && etapaProspecto != .perdido
    }

    var proximaCita: Cita? {
        citas
            .filter { $0.fecha > .now && $0.estadoCita == .confirmada }
            .min { $0.fecha < $1.fecha }
    }
}
