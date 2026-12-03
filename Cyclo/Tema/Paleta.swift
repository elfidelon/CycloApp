//
//  Paleta.swift
//  Cyclo
//

import SwiftUI

// Paleta de 5 colores (están en Assets.xcassets): los 4 primeros salen del manual de marca
// de Cyclo; el ámbar es solo de la app, para avisos.
// Toda la app usa solo estos cinco colores y las transparencias de crema con nombre.
//
//  1. Noche  #051013  fondo de todas las pantallas
//  2. Panel  #0C1A1C  tarjetas, campos y filas
//  3. Crema  #DEDBC8  textos y botón principal (con texto oscuro, como pide la marca)
//  4. Teal   #00A3B4  acento: el asistente, enlaces, toggles y lo seleccionado
//  5. Ámbar  #E5A54B  avisos: cobros pendientes, prospectos calientes, "te necesita"
//
// Se crean una sola vez (static let) para no leer el catálogo en cada redibujo.
extension Color {
    static let noche = Color("Noche")
    static let panel = Color("Panel")
    static let crema = Color("Crema")
    static let cyclo = Color("Teal")   // SwiftUI ya tiene un .teal, por eso se llama .cyclo
    static let ambar = Color("Ambar")

    // Niveles de texto (siguen siendo el mismo crema, solo con transparencia)
    static let textoSecundario = Color("Crema").opacity(0.6)   // texto de apoyo que hay que leer
    static let textoTerciario = Color("Crema").opacity(0.4)    // solo cosas no esenciales
    static let separador = Color("Crema").opacity(0.1)         // líneas y rellenos tenues
}

// Permite escribir .foregroundStyle(.cyclo), .tint(.cyclo), .foregroundStyle(.textoSecundario), etc.
extension ShapeStyle where Self == Color {
    static var noche: Color { Color.noche }
    static var panel: Color { Color.panel }
    static var crema: Color { Color.crema }
    static var cyclo: Color { Color.cyclo }
    static var ambar: Color { Color.ambar }
    static var textoSecundario: Color { Color.textoSecundario }
    static var textoTerciario: Color { Color.textoTerciario }
    static var separador: Color { Color.separador }
}

// Fondo de todas las pantallas: noche plano.
// También oculta el fondo gris de las listas, así no hace falta repetirlo.
struct FondoCyclo: ViewModifier {
    func body(content: Content) -> some View {
        content
            .scrollContentBackground(.hidden)
            .background(Color.noche, ignoresSafeAreaEdges: .all)
    }
}

extension View {
    func fondoCyclo() -> some View {
        modifier(FondoCyclo())
    }

    // Tarjeta del color Panel con esquinas redondeadas, sin borde
    func tarjeta(radio: CGFloat = 12, relleno: CGFloat = 16) -> some View {
        self
            .padding(relleno)
            .background(Color.panel, in: RoundedRectangle(cornerRadius: radio, style: .continuous))
    }

    // Fila de una List agrupada: fondo Panel y separador crema tenue
    func filaCyclo() -> some View {
        self
            .listRowBackground(Color.panel)
            .listRowSeparatorTint(Color.separador)
    }
}

// Tipografías de la app:
//  - texto  → letra del sistema (SF Pro) con los estilos dinámicos. Peso máximo .bold.
//  - cifra  → letra redondeada, solo para números grandes (dinero, puntajes, totales)
//  - maquina → letra monoespaciada, la voz de "lo que hace la máquina":
//              bitácora, línea de sistema del chat y pasos de la conexión
extension Font {
    static func texto(_ estilo: Font.TextStyle = .body, peso: Font.Weight = .regular) -> Font {
        .system(estilo, weight: peso)
    }

    static func cifra(_ estilo: Font.TextStyle, peso: Font.Weight = .semibold) -> Font {
        .system(estilo, design: .rounded, weight: peso)
    }

    // Misma letra de cifras, a un tamaño fijo: para números dentro de una figura
    // que no crece con el texto (el puntaje dentro de AnilloPuntaje)
    static func cifra(tamano: CGFloat, peso: Font.Weight = .semibold) -> Font {
        .system(size: tamano, weight: peso, design: .rounded)
    }

    static func maquina(_ estilo: Font.TextStyle = .caption, peso: Font.Weight = .regular) -> Font {
        .system(estilo, design: .monospaced, weight: peso)
    }
}
