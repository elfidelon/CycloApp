//
//  Formatos.swift
//  Cyclo
//

import Foundation

// Formatos de dinero, fechas y teléfonos en español de México.
// Los formatos se crean una sola vez (static let) y se reusan en cada llamada.
enum Formatos {
    static let mexico = Locale(identifier: "es_MX")

    private static let estiloMoneda = FloatingPointFormatStyle<Double>.Currency(code: "MXN", locale: mexico)
        .precision(.fractionLength(0))
    private static let estiloMonedaExacta = FloatingPointFormatStyle<Double>.Currency(code: "MXN", locale: mexico)
        .precision(.fractionLength(2))
    private static let estiloNumero = IntegerFormatStyle<Int>(locale: mexico)
    private static let estiloHora = Date.FormatStyle(locale: mexico).hour().minute()
    private static let estiloFechaCorta = Date.FormatStyle(locale: mexico).day().month(.abbreviated)
    private static let estiloFechaLarga = Date.FormatStyle(locale: mexico).weekday(.wide).day().month(.wide)
    private static let estiloDiaSemana = Date.FormatStyle(locale: mexico).weekday(.wide).day().month(.abbreviated)
    private static let formatoRelativo: RelativeDateTimeFormatter = {
        let formato = RelativeDateTimeFormatter()
        formato.locale = mexico
        formato.unitsStyle = .short
        return formato
    }()

    // "$10,999"
    static func moneda(_ valor: Double) -> String {
        valor.formatted(estiloMoneda)
    }

    // "$12,758.84" (para cobros con IVA)
    static func monedaExacta(_ valor: Double) -> String {
        valor.formatted(estiloMonedaExacta)
    }

    // "1,200"
    static func numero(_ valor: Int) -> String {
        valor.formatted(estiloNumero)
    }

    // "4:30 p.m."
    static func hora(_ fecha: Date) -> String {
        fecha.formatted(estiloHora)
    }

    // "3 dic"
    static func fechaCorta(_ fecha: Date) -> String {
        fecha.formatted(estiloFechaCorta)
    }

    // "miércoles, 3 de diciembre"
    static func fechaLarga(_ fecha: Date) -> String {
        fecha.formatted(estiloFechaLarga)
    }

    // "jueves, 4 dic"
    static func diaSemana(_ fecha: Date) -> String {
        fecha.formatted(estiloDiaSemana)
    }

    // "Miércoles, 3 de diciembre": solo la primera letra en mayúscula
    static func conMayuscula(_ texto: String) -> String {
        texto.prefix(1).uppercased() + texto.dropFirst()
    }

    // "Limpieza dental" → "limpieza dental", pero "XV años" se queda igual
    static func minuscula(_ texto: String) -> String {
        guard let primera = texto.first,
              let segunda = texto.dropFirst().first,
              segunda.isLowercase else { return texto }
        return primera.lowercased() + texto.dropFirst()
    }

    // "hace 5 min"
    static func relativa(_ fecha: Date) -> String {
        formatoRelativo.localizedString(for: fecha, relativeTo: .now)
    }

    // Para la lista de chats: la hora si es de hoy, "ayer" o la fecha
    static func cuandoChat(_ fecha: Date) -> String {
        let calendario = Calendar.current
        if calendario.isDateInToday(fecha) { return hora(fecha) }
        if calendario.isDateInYesterday(fecha) { return "ayer" }
        return fechaCorta(fecha)
    }

    // "Hoy", "Mañana" o "jueves, 4 dic"
    static func dia(_ fecha: Date) -> String {
        let calendario = Calendar.current
        if calendario.isDateInToday(fecha) { return "Hoy" }
        if calendario.isDateInTomorrow(fecha) { return "Mañana" }
        if calendario.isDateInYesterday(fecha) { return "Ayer" }
        return diaSemana(fecha)
    }

    // "CY-1003"
    static func folio(_ numero: Int) -> String {
        "CY-\(numero)"
    }

    // 10 dígitos → "+52 477 123 4567"
    static func telefono(_ texto: String) -> String {
        let d = Array(texto.filter(\.isNumber))
        guard d.count == 10 else { return texto }
        return "+52 \(String(d[0..<3])) \(String(d[3..<6])) \(String(d[6..<10]))"
    }
}
