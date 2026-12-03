//
//  AltaView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Registro de un negocio nuevo: bienvenida → plan → datos → WhatsApp → conectando.
// Usa NavigationStack con una ruta para avanzar paso por paso.
struct AltaView: View {
    @State private var borrador = BorradorAlta()
    @State private var ruta: [PasoAlta] = []

    var body: some View {
        NavigationStack(path: $ruta) {
            BienvenidaView {
                ruta.append(.plan)
            }
            .navigationDestination(for: PasoAlta.self) { paso in
                switch paso {
                case .plan:
                    ElegirPlanView(borrador: borrador) { ruta.append(.negocio) }
                case .negocio:
                    DatosNegocioView(borrador: borrador) { ruta.append(.whatsapp) }
                case .whatsapp:
                    ConectarWhatsAppView(borrador: borrador) { ruta.append(.conectando) }
                case .conectando:
                    ConectandoView(borrador: borrador)
                }
            }
        }
        .tint(.cyclo)
    }
}

// Pantalla de bienvenida con la promesa de Cyclo, al estilo de las bienvenidas de Apple:
// logotipo arriba, lema, promesa, lista de beneficios y el botón fijo abajo.
struct BienvenidaView: View {
    let empezar: () -> Void

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 32) {
                Image("Marca")
                    .resizable()
                    .scaledToFit()
                    .frame(width: 160, height: 48)
                    .accessibilityLabel("Cyclo")

                VStack(alignment: .leading, spacing: 12) {
                    Text(Marca.lema)
                        .font(.texto(.largeTitle, peso: .bold))
                        .foregroundStyle(.crema)
                        .fixedSize(horizontal: false, vertical: true)
                        .accessibilityAddTraits(.isHeader)

                    Text(Marca.promesa)
                        .font(.texto(.body))
                        .foregroundStyle(.textoSecundario)
                        .fixedSize(horizontal: false, vertical: true)
                }

                VStack(alignment: .leading, spacing: 20) {
                    beneficio("bubble.left.and.text.bubble.right.fill",
                              "Contesta las 24 horas", "Con los precios y horarios que tú apruebas")
                    beneficio("calendar.badge.checkmark",
                              "Agenda y recuerda", "Aparta citas y manda recordatorios solo")
                    beneficio("person.wave.2.fill",
                              "Pasa lo importante a tu equipo", "Lo que no sabe se lo pasa a una persona")
                    beneficio("iphone.gen3",
                              "Todo en esta app", "Tus prospectos, citas, mensajes y cobros")
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .padding(.horizontal, 24)
            .padding(.top, 32)
            .padding(.bottom, 24)
        }
        .scrollBounceBehavior(.basedOnSize)
        .safeAreaInset(edge: .bottom) {
            // El botón y la ayuda quedan fijos abajo, como en las bienvenidas de Apple
            VStack(spacing: 16) {
                BotonPrincipal(titulo: "Elegir mi plan", icono: "arrow.right", accion: empezar)

                Link("¿Dudas? Escríbenos por WhatsApp", destination: Marca.whatsapp)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.cyclo)
            }
            .padding(.horizontal, 24)
            .padding(.top, 12)
            .padding(.bottom, 8)
            .background(Color.noche)
        }
        .fondoCyclo()
        .toolbar(.hidden, for: .navigationBar)
    }

    // Un renglón de la lista de beneficios: ícono, título y detalle
    private func beneficio(_ icono: String, _ titulo: String, _ detalle: String) -> some View {
        HStack(alignment: .top, spacing: 16) {
            Image(systemName: icono)
                .font(.title2)
                .foregroundStyle(.cyclo)
                .frame(width: 36)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(titulo)
                    .font(.headline)
                    .foregroundStyle(.crema)
                Text(detalle)
                    .font(.subheadline)
                    .foregroundStyle(.textoSecundario)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AltaView()
        .modelContainer(for: Esquema.modelos, inMemory: true)
        .preferredColorScheme(.dark)
}
