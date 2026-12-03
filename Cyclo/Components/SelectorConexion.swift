//
//  SelectorConexion.swift
//  Cyclo
//

import SwiftUI

// Las dos formas de conectar un WhatsApp, con su explicación.
// Se usa en el alta y al agregar otro número.
struct SelectorConexion: View {
    @Binding var conexion: Conexion

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Picker("¿Cómo lo conectas?", selection: $conexion) {
                ForEach(Conexion.allCases) { opcion in
                    Text(opcion.corto).tag(opcion)
                }
            }
            .pickerStyle(.segmented)

            HStack(alignment: .top, spacing: 12) {
                Image(systemName: conexion.icono)
                    .font(.title2)
                    .foregroundStyle(.cyclo)
                    .frame(width: 34)
                    .accessibilityHidden(true)
                VStack(alignment: .leading, spacing: 4) {
                    Text(conexion.titulo)
                        .font(.headline)
                        .foregroundStyle(.crema)
                    Text(conexion.detalle)
                        .font(.subheadline)
                        .foregroundStyle(Color.textoSecundario)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .tarjeta()
            .animation(.snappy, value: conexion)
        }
    }
}

#Preview {
    SelectorConexion(conexion: .constant(.coexistencia))
        .padding()
        .fondoCyclo()
}
