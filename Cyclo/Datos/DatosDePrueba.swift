//
//  DatosDePrueba.swift
//  Cyclo
//
//  Base de datos en memoria para los #Preview de Xcode.
//

import Foundation
import SwiftData

enum DatosDePrueba {
    static let contenedor: ModelContainer = {
        let esquema = Schema(Esquema.modelos)
        let configuracion = ModelConfiguration(schema: esquema, isStoredInMemoryOnly: true)
        let contenedor = try! ModelContainer(for: esquema, configurations: [configuracion])

        let borrador = BorradorAlta()
        borrador.nombreNegocio = "Clínica Dental Sonrisa"
        borrador.dueno = "Ana Ramírez"
        borrador.correo = "ana@sonrisa.mx"
        borrador.numero = "4770000100"
        borrador.nombreVisible = "Dental Sonrisa"
        Operaciones.crearCuenta(con: borrador, en: contenedor.mainContext)
        return contenedor
    }()

    static func primero<T: PersistentModel>(_ tipo: T.Type) -> T {
        try! contenedor.mainContext.fetch(FetchDescriptor<T>()).first!
    }

    static var prospecto: Prospecto {
        let todos = try! contenedor.mainContext.fetch(FetchDescriptor<Prospecto>(sortBy: [SortDescriptor(\.puntaje, order: .reverse)]))
        return todos.first!
    }

    static var conversacion: Conversacion {
        prospecto.conversacion ?? primero(Conversacion.self)
    }
}
