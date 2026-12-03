//
//  Marca.swift
//  Cyclo
//

import Foundation

// Datos fijos de Cyclo (manual de marca y precios del 11 de noviembre de 2026)
enum Marca {
    static let nombre = "Cyclo"
    static let lema = "Automatizamos la atención de tu negocio por WhatsApp."
    static let promesa = "Tu WhatsApp contesta, agenda y da seguimiento solo, con la información que tú apruebas."
    static let ciudad = "León, Guanajuato"
    static let telefono = "+52 495 102 4002"
    static let web = URL(string: "https://cycloai.mx")!
    static let whatsapp = URL(string: "https://wa.me/524951024002")!
    static let avisoPrivacidad = URL(string: "https://cycloai.mx/privacidad/")!

    static let precioPrueba: Double = 4_999            // Prueba de 30 días, se descuenta de la instalación
    static let instalacionNumeroExtra: Double = 4_999  // Instalación por cada número o sucursal extra
    static let iva: Double = 0.16

    // La única frase sobre lo que cobra Meta en toda la app
    static let avisoMeta = "Los mensajes de Meta los pagas aparte, directo a tu tarjeta."

    // Enlace para abrir el chat de un número en WhatsApp
    static func enlaceWhatsApp(_ telefono: String) -> URL? {
        var digitos = telefono.filter(\.isNumber)
        if digitos.count == 10 { digitos = "52" + digitos }
        return URL(string: "https://wa.me/\(digitos)")
    }
}
