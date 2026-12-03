//
//  CampoTexto.swift
//  Cyclo
//

import SwiftUI
import UIKit

// TextField estilizado (InputTextField) con etiqueta, ícono y mensaje de error opcional.
// Sin borde; solo cuando hay error lleva un borde ámbar.
struct CampoTexto: View {
    let etiqueta: String
    let icono: String
    @Binding var texto: String
    var placeholder: String = ""
    var teclado: UIKeyboardType = .default
    var multilinea: Bool = false
    var error: String? = nil

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(etiqueta)
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.crema)

            HStack(alignment: multilinea ? .top : .center, spacing: 10) {
                Image(systemName: icono)
                    .foregroundStyle(Color.textoSecundario)
                    .frame(width: 22)
                    .padding(.top, multilinea ? 2 : 0)
                    .accessibilityHidden(true)

                campo
                    .keyboardType(teclado)
                    .foregroundStyle(.crema)
                    .tint(.cyclo)

                if !texto.isEmpty && !multilinea {
                    Button {
                        texto = ""
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                            .foregroundStyle(Color.textoTerciario)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel("Borrar")
                }
            }
            .padding(13)
            .background(Color.panel, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
            .overlay {
                if error != nil {
                    RoundedRectangle(cornerRadius: 10, style: .continuous)
                        .stroke(Color.ambar, lineWidth: 1)
                }
            }

            if let error {
                Label(error, systemImage: "exclamationmark.circle")
                    .font(.caption)
                    .foregroundStyle(.ambar)
            }
        }
    }

    @ViewBuilder
    private var campo: some View {
        let indicacion = Text(placeholder).foregroundStyle(Color.textoTerciario)
        if multilinea {
            TextField(etiqueta, text: $texto, prompt: indicacion, axis: .vertical)
                .lineLimit(3...8)
        } else {
            TextField(etiqueta, text: $texto, prompt: indicacion)
        }
    }
}

#Preview {
    VStack(spacing: 16) {
        CampoTexto(etiqueta: "Nombre del negocio", icono: "storefront.fill", texto: .constant(""), placeholder: "Clínica Dental Sonrisa")
        CampoTexto(etiqueta: "WhatsApp", icono: "phone.fill", texto: .constant("477"),
                   teclado: .phonePad, error: "Escribe los 10 dígitos")
        CampoTexto(etiqueta: "Notas", icono: "text.bubble.fill", texto: .constant(""),
                   placeholder: "Lo que tu equipo debe saber…", multilinea: true)
    }
    .padding()
    .fondoCyclo()
}
