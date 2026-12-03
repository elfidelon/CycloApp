//
//  BotonPrincipal.swift
//  Cyclo
//

import SwiftUI

// Botón principal (PrimaryButton) de ancho completo, en dos estilos.
// Regla de la marca: el botón principal es crema con texto oscuro.
struct BotonPrincipal: View {
    enum Estilo {
        case relleno    // fondo de color y texto oscuro
        case suave      // fondo transparente del color
    }

    let titulo: String
    var icono: String? = nil
    var estilo: Estilo = .relleno
    var color: Color = .crema
    let accion: () -> Void

    // Lee el .disabled() que le pongan desde afuera
    @Environment(\.isEnabled) private var habilitado

    var body: some View {
        Button(action: accion) {
            HStack(spacing: 8) {
                Text(titulo)
                if let icono {
                    Image(systemName: icono)
                        .accessibilityHidden(true)
                }
            }
            .font(.texto(.body, peso: .semibold))
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .foregroundStyle(estilo == .relleno ? Color.noche : color)
            .background(fondo)
            .contentShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .opacity(habilitado ? 1 : 0.4)
        }
        .buttonStyle(EfectoPresion())
    }

    @ViewBuilder
    private var fondo: some View {
        switch estilo {
        case .relleno:
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(color)
        case .suave:
            RoundedRectangle(cornerRadius: 12, style: .continuous).fill(color.opacity(0.14))
        }
    }
}

// Se atenúa al presionarlo, como en las apps de Apple
struct EfectoPresion: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .opacity(configuration.isPressed ? 0.6 : 1)
    }
}

#Preview {
    VStack(spacing: 12) {
        BotonPrincipal(titulo: "Elegir mi plan", icono: "arrow.right") {}
        BotonPrincipal(titulo: "Agendar cita", icono: "calendar.badge.plus", estilo: .suave, color: .cyclo) {}
        BotonPrincipal(titulo: "Deshabilitado") {}.disabled(true)
    }
    .padding()
    .fondoCyclo()
}
