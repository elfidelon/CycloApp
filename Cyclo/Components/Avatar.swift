//
//  Avatar.swift
//  Cyclo
//

import SwiftUI

// Círculo con las iniciales del contacto. Todos llevan el mismo estilo;
// el punto teal indica mensajes sin leer.
struct Avatar: View {
    let nombre: String
    var tamano: CGFloat = 44
    var sinLeer: Bool = false

    private var iniciales: String {
        nombre
            .split(separator: " ")
            .prefix(2)
            .compactMap { $0.first }
            .map { String($0) }
            .joined()
    }

    var body: some View {
        ZStack(alignment: .topTrailing) {
            Circle()
                .fill(Color.crema.opacity(0.15))
                .overlay(
                    Text(iniciales)
                        .font(.system(size: tamano * 0.36, weight: .semibold))
                        .foregroundStyle(.crema)
                )
                .frame(width: tamano, height: tamano)

            if sinLeer {
                Circle()
                    .fill(Color.cyclo)
                    .frame(width: 13, height: 13)
                    .overlay(Circle().stroke(Color.noche, lineWidth: 2.5))
                    .offset(x: 2, y: -2)
            }
        }
        .accessibilityHidden(true)
    }
}

// Logo de Cyclo (la espiral) con esquinas redondeadas
struct LogoCyclo: View {
    var tamano: CGFloat = 44

    var body: some View {
        Image("Logo")
            .resizable()
            .scaledToFit()
            .frame(width: tamano, height: tamano)
            .clipShape(RoundedRectangle(cornerRadius: tamano * 0.24, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: tamano * 0.24, style: .continuous)
                    .stroke(Color.separador, lineWidth: 1)
            )
            .accessibilityLabel("Cyclo")
    }
}

#Preview {
    HStack(spacing: 16) {
        Avatar(nombre: "Mariana López", sinLeer: true)
        Avatar(nombre: "Jorge Ramírez")
        Avatar(nombre: "Daniela Torres", tamano: 64)
        LogoCyclo(tamano: 64)
    }
    .padding()
    .fondoCyclo()
}
