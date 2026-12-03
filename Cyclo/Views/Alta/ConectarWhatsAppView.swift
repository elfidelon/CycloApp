//
//  ConectarWhatsAppView.swift
//  Cyclo
//

import SwiftUI

// Paso 3 del alta: el número de WhatsApp Business que va a contestar el asistente
struct ConectarWhatsAppView: View {
    @Bindable var borrador: BorradorAlta
    let continuar: () -> Void

    @State private var intento = false

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    PasosAlta(actual: 3)
                    Text("Cyclo usa la API oficial de WhatsApp. Tus datos son tuyos.")
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                }

                // Con "Ya uso WhatsApp Business" explica que se copian tus contactos
                // y hasta 6 meses de chats, si lo permite (Conexion.detalle)
                SelectorConexion(conexion: $borrador.conexion)

                CampoTexto(etiqueta: "Número de WhatsApp", icono: "phone.fill",
                           texto: $borrador.numero, placeholder: "477 000 0000",
                           teclado: .phonePad,
                           error: intento && !borrador.numeroValido ? "Escribe los 10 dígitos del número" : nil)

                CampoTexto(etiqueta: "Nombre que verán tus clientes", icono: "person.text.rectangle.fill",
                           texto: $borrador.nombreVisible, placeholder: borrador.nombreNegocio)

                // La única frase sobre lo que cobra Meta
                Label(Marca.avisoMeta, systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
                    .fixedSize(horizontal: false, vertical: true)

                BotonPrincipal(titulo: "Conectar mi WhatsApp", icono: "link") {
                    intento = true
                    if borrador.numeroValido { continuar() }
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .fondoCyclo()
        .navigationTitle("Tu WhatsApp")
        .navigationBarTitleDisplayMode(.large)
        .onAppear {
            if borrador.nombreVisible.isEmpty {
                borrador.nombreVisible = borrador.nombreNegocio
            }
        }
    }
}

#Preview {
    NavigationStack {
        ConectarWhatsAppView(borrador: BorradorAlta()) {}
    }
    .preferredColorScheme(.dark)
}
