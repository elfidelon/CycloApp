//
//  Cobro.swift
//  Cyclo
//

import Foundation
import SwiftData

// Lo que Cyclo le cobra al negocio: prueba, instalación o mensualidad.
// Los mensajes de Meta no van aquí: Meta se los cobra directo al negocio.
@Model
final class Cobro {
    var folio: Int
    var concepto: String
    var subtotal: Double        // sin IVA
    var fecha: Date
    var vencimiento: Date
    var pagado: Bool
    var fechaPago: Date?
    var metodo: String          // MetodoPago.rawValue (vacío si no se ha pagado)
    var suscripcion: Suscripcion?

    init(folio: Int,
         concepto: String,
         subtotal: Double,
         fecha: Date = .now,
         vencimiento: Date,
         pagado: Bool = false,
         fechaPago: Date? = nil,
         metodo: String = "") {
        self.folio = folio
        self.concepto = concepto
        self.subtotal = subtotal
        self.fecha = fecha
        self.vencimiento = vencimiento
        self.pagado = pagado
        self.fechaPago = fechaPago
        self.metodo = metodo
    }

    var iva: Double { subtotal * Marca.iva }
    var total: Double { subtotal + iva }

    var estado: EstadoCobro {
        if pagado { return .pagado }
        return vencimiento < .now ? .vencido : .pendiente
    }

    var metodoPago: MetodoPago? {
        MetodoPago(rawValue: metodo)
    }
}
