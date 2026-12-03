//
//  Navegacion.swift
//  Cyclo
//

import SwiftUI
import Observation

// Pestañas del portal
enum Pestana: Hashable {
    case inicio, prospectos, agenda, mensajes, cuenta
}

// Se comparte en el environment para poder brincar de pestaña desde cualquier vista
@Observable
final class Navegacion {
    var pestana: Pestana = .inicio
}

// Pasos del alta (registro)
enum PasoAlta: Hashable {
    case plan, negocio, whatsapp, conectando
}

// Lo que va llenando la persona durante el alta, antes de guardarlo en SwiftData
@Observable
final class BorradorAlta {
    var plan: Plan = .pro
    var conPrueba = true
    var nombreNegocio = ""
    var giro: Giro = .dental
    var dueno = ""
    var correo = ""
    var ciudad = "León, Gto."
    var hablaDeUsted = false
    var conexion: Conexion = .coexistencia
    var numero = ""
    var nombreVisible = ""

    var digitos: String { numero.filter(\.isNumber) }
    var numeroValido: Bool { digitos.count == 10 }
    var numeroCompleto: String { Formatos.telefono(digitos) }

    // Primer cobro, sin IVA: la prueba de 30 días o la instalación
    var pagoInicial: Double {
        conPrueba ? Marca.precioPrueba : plan.instalacion
    }
}

// Destinos de navegación que comparten todas las pestañas.
// Se registran una vez en la raíz de cada NavigationStack.
extension View {
    func destinosCyclo() -> some View {
        self
            .navigationDestination(for: Prospecto.self) { ProspectoDetalleView(prospecto: $0) }
            .navigationDestination(for: Conversacion.self) { ConversacionView(conversacion: $0) }
            .navigationDestination(for: Cita.self) { CitaDetalleView(cita: $0) }
            .navigationDestination(for: Suscripcion.self) { SuscripcionDetalleView(suscripcion: $0) }
            .navigationDestination(for: Cobro.self) { CobroDetalleView(cobro: $0) }
    }
}
