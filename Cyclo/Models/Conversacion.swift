//
//  Conversacion.swift
//  Cyclo
//

import Foundation
import SwiftData

// Un chat de WhatsApp entre un cliente y el negocio (contesta el asistente o el equipo).
@Model
final class Conversacion {
    var contacto: String
    var telefono: String
    var estado: String          // EstadoConversacion.rawValue
    var importante: Bool
    var motivo: String          // por qué es importante (lo escribe el asistente)
    var noLeidos: Int
    var ultimaFecha: Date

    @Relationship(deleteRule: .cascade, inverse: \Mensaje.conversacion)
    var mensajes: [Mensaje] = []

    @Relationship(inverse: \Prospecto.conversacion)
    var prospecto: Prospecto?

    init(contacto: String,
         telefono: String,
         estado: EstadoConversacion = .asistente,
         importante: Bool = false,
         motivo: String = "",
         noLeidos: Int = 0,
         ultimaFecha: Date = .now) {
        self.contacto = contacto
        self.telefono = telefono
        self.estado = estado.rawValue
        self.importante = importante
        self.motivo = motivo
        self.noLeidos = noLeidos
        self.ultimaFecha = ultimaFecha
    }

    var estadoConversacion: EstadoConversacion {
        get { EstadoConversacion(rawValue: estado) ?? .asistente }
        set { estado = newValue.rawValue }
    }

    var mensajesOrdenados: [Mensaje] {
        mensajes.sorted { $0.fecha < $1.fecha }
    }

    // Último mensaje que se ve en la lista (sin contar los avisos del sistema).
    // Una sola pasada con max(by:), sin ordenar todos los mensajes.
    var ultimoMensaje: Mensaje? {
        let sistema = AutorMensaje.sistema.rawValue
        return mensajes.lazy
            .filter { $0.autor != sistema }
            .max { $0.fecha < $1.fecha }
    }
}

@Model
final class Mensaje {
    var texto: String
    var autor: String           // AutorMensaje.rawValue
    var fecha: Date
    var conversacion: Conversacion?

    init(texto: String, autor: AutorMensaje, fecha: Date = .now) {
        self.texto = texto
        self.autor = autor.rawValue
        self.fecha = fecha
    }

    var autorMensaje: AutorMensaje {
        AutorMensaje(rawValue: autor) ?? .cliente
    }
}
