//
//  Etiqueta.swift
//  Cyclo
//

import SwiftUI

// Cápsula pequeña para estados: "Con cita", "Pendiente", "Caliente"…
struct Etiqueta: View {
    let texto: String
    var icono: String? = nil
    var color: Color = .cyclo

    var body: some View {
        HStack(spacing: 4) {
            if let icono {
                Image(systemName: icono)
                    .accessibilityHidden(true)
            }
            Text(texto)
        }
        .font(.caption2.weight(.semibold))
        .lineLimit(1)
        .padding(.horizontal, 8)
        .padding(.vertical, 4)
        .foregroundStyle(color)
        .background(Capsule().fill(color.opacity(0.15)))
    }
}

// Opción en cápsula para elegir con un toque (sin borde)
struct ChipFiltro: View {
    let titulo: String
    let seleccionado: Bool
    let accion: () -> Void

    var body: some View {
        Button(action: accion) {
            Text(titulo)
                .font(.subheadline.weight(.semibold))
                .padding(.horizontal, 14)
                .padding(.vertical, 9)
                .foregroundStyle(seleccionado ? Color.noche : Color.crema)
                .background(Capsule().fill(seleccionado ? Color.cyclo : Color.panel))
        }
        .buttonStyle(EfectoPresion())
        .accessibilityAddTraits(seleccionado ? .isSelected : [])
    }
}

#Preview {
    VStack(spacing: 16) {
        HStack {
            Etiqueta(texto: "Con cita", icono: "calendar.badge.checkmark")
            Etiqueta(texto: "Caliente", icono: "flame.fill", color: .ambar)
            Etiqueta(texto: "Resuelta", color: .crema)
        }
        HStack {
            ChipFiltro(titulo: "Limpieza dental", seleccionado: true) {}
            ChipFiltro(titulo: "Revisión", seleccionado: false) {}
        }
    }
    .padding()
    .fondoCyclo()
}
