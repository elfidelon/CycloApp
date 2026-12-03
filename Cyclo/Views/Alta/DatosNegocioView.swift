//
//  DatosNegocioView.swift
//  Cyclo
//

import SwiftUI

// Paso 2 del alta: datos del negocio y del dueño
struct DatosNegocioView: View {
    @Bindable var borrador: BorradorAlta
    let continuar: () -> Void

    // Los errores solo se enseñan después de tocar "Continuar"
    @State private var intento = false

    private var errorNegocio: String? {
        borrador.nombreNegocio.trimmingCharacters(in: .whitespaces).isEmpty ? "Escribe el nombre de tu negocio" : nil
    }
    private var errorDueno: String? {
        borrador.dueno.trimmingCharacters(in: .whitespaces).count < 3 ? "Escribe tu nombre" : nil
    }
    private var errorCorreo: String? {
        let correo = borrador.correo.trimmingCharacters(in: .whitespaces)
        return correo.contains("@") && correo.contains(".") ? nil : "Escribe un correo válido"
    }
    private var valido: Bool {
        errorNegocio == nil && errorDueno == nil && errorCorreo == nil
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(alignment: .leading, spacing: 8) {
                    PasosAlta(actual: 2)
                    Text("Con esto tu asistente se presenta y te avisa a ti.")
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                }

                CampoTexto(etiqueta: "Nombre del negocio", icono: "storefront.fill",
                           texto: $borrador.nombreNegocio, placeholder: "Clínica Dental Sonrisa",
                           error: intento ? errorNegocio : nil)

                selectorGiro

                CampoTexto(etiqueta: "Tu nombre", icono: "person.fill",
                           texto: $borrador.dueno, placeholder: "Ana Ramírez",
                           error: intento ? errorDueno : nil)

                CampoTexto(etiqueta: "Correo para los avisos", icono: "envelope.fill",
                           texto: $borrador.correo, placeholder: "ana@minegocio.mx",
                           teclado: .emailAddress, error: intento ? errorCorreo : nil)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()

                CampoTexto(etiqueta: "Ciudad", icono: "mappin.and.ellipse",
                           texto: $borrador.ciudad, placeholder: "León, Gto.")

                VStack(alignment: .leading, spacing: 6) {
                    Text("¿Cómo le habla tu asistente a tus clientes?")
                        .font(.subheadline.weight(.medium))
                        .foregroundStyle(.crema)
                    Picker("Trato", selection: $borrador.hablaDeUsted) {
                        Text("De tú").tag(false)
                        Text("De usted").tag(true)
                    }
                    .pickerStyle(.segmented)
                }

                BotonPrincipal(titulo: "Continuar", icono: "arrow.right") {
                    intento = true
                    if valido { continuar() }
                }
                .padding(.top, 6)
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .fondoCyclo()
        .navigationTitle("Tu negocio")
        .navigationBarTitleDisplayMode(.large)
    }

    // Mismo aspecto que CampoTexto: etiqueta arriba y campo panel sin borde.
    // El Picker va dentro de un Menu para que el texto no lleve el relleno propio
    // del botón del Picker y empiece donde empiezan los otros campos.
    private var selectorGiro: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text("Giro")
                .font(.subheadline.weight(.medium))
                .foregroundStyle(.crema)
            Menu {
                Picker("Giro", selection: $borrador.giro) {
                    ForEach(Giro.allCases) { giro in
                        Text(giro.nombre).tag(giro)
                    }
                }
            } label: {
                // Mismas medidas que CampoTexto: ícono de 22, espacio de 10 y relleno de 13
                HStack(spacing: 10) {
                    Image(systemName: borrador.giro.icono)
                        .foregroundStyle(.textoSecundario)
                        .frame(width: 22)
                        .accessibilityHidden(true)
                    Text(borrador.giro.nombre)
                        .foregroundStyle(.crema)
                    Spacer(minLength: 0)
                    Image(systemName: "chevron.up.chevron.down")
                        .font(.footnote.weight(.semibold))
                        .foregroundStyle(.textoSecundario)
                        .accessibilityHidden(true)
                }
                .padding(13)
                .background(Color.panel, in: RoundedRectangle(cornerRadius: 10, style: .continuous))
                .contentShape(RoundedRectangle(cornerRadius: 10, style: .continuous))
            }
            .accessibilityLabel("Giro")
            .accessibilityValue(borrador.giro.nombre)
        }
    }
}

#Preview {
    NavigationStack {
        DatosNegocioView(borrador: BorradorAlta()) {}
    }
    .preferredColorScheme(.dark)
}
