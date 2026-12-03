//
//  AjustesAsistenteView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Cómo trabaja el asistente: lo que sabe del negocio, cuándo pasa a una persona,
// cómo habla y qué avisos manda. Todo lo aprueba el dueño.
struct AjustesAsistenteView: View {
    @Bindable var cuenta: Cuenta
    @Query(sort: \Suscripcion.fechaInicio) private var suscripciones: [Suscripcion]

    // Los textos largos se editan aquí y se copian a la cuenta tras una espera corta
    // y al salir, para no escribir en la base con cada tecla
    @State private var infoNegocio: String
    @State private var pasarAPersona: String

    init(cuenta: Cuenta) {
        _cuenta = Bindable(wrappedValue: cuenta)
        _infoNegocio = State(initialValue: cuenta.infoNegocio)
        _pasarAPersona = State(initialValue: cuenta.pasarAPersona)
    }

    var body: some View {
        // La lista de citas cada mañana es de Pro en adelante
        let conSeguimiento = suscripciones.contains { $0.vigente && $0.tipoPlan.incluyeSeguimiento }

        Form {
            Section {
                Toggle(isOn: $cuenta.asistenteActivo.animation(.snappy)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Asistente contestando")
                            .foregroundStyle(.crema)
                        Text(cuenta.asistenteActivo ? "Contesta las 24 horas" : "En pausa en todos tus números")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
                .filaCyclo()
            }

            Section {
                Picker("Trato", selection: $cuenta.hablaDeUsted) {
                    Text("De tú").tag(false)
                    Text("De usted").tag(true)
                }
                .pickerStyle(.segmented)
                .filaCyclo()
            } header: {
                EncabezadoSeccion("Le habla a tus clientes")
            }

            Section {
                Stepper(value: $cuenta.pausaHoras, in: 1...48) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Se calla \(cuenta.pausaHoras) h")
                            .monospacedDigit()
                            .foregroundStyle(.crema)
                        Text("cuando tú contestas a un cliente")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
                .filaCyclo()
            }

            if conSeguimiento {
                Section {
                    Toggle(isOn: $cuenta.listaDeCitasDiaria) {
                        Text("Lista de citas cada mañana")
                            .foregroundStyle(.crema)
                    }
                    .filaCyclo()
                } header: {
                    EncabezadoSeccion("Avisos")
                }
            }

            Section {
                campo("Lo que sabe de tu negocio", texto: $infoNegocio,
                      indicacion: "Servicios, precios que sí se dan por WhatsApp, horario, ubicación, formas de pago…")
            } header: {
                EncabezadoSeccion("Lo que sabe de tu negocio")
            }

            Section {
                campo("Cuándo pasa a una persona", texto: $pasarAPersona,
                      indicacion: "Urgencias, quejas, pagos, casos especiales…")
            } header: {
                EncabezadoSeccion("Cuándo pasa a una persona")
            } footer: {
                Text("Tu asistente solo dice lo que está aquí. Lo que no sabe se lo pasa a tu equipo.")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
            }
        }
        .tint(.cyclo)
        .scrollDismissesKeyboard(.interactively)
        .fondoCyclo()
        .navigationTitle("Tu asistente")
        .navigationBarTitleDisplayMode(.inline)
        // Guarda poco después de dejar de escribir, por si la app se cierra en esta pantalla
        .task(id: infoNegocio + "\u{1}" + pasarAPersona) {
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            guardarTextos()
        }
        .onDisappear(perform: guardarTextos)
    }

    // Campo de varias líneas con la indicación en crema tenue
    private func campo(_ titulo: String, texto: Binding<String>, indicacion: String) -> some View {
        TextField(titulo,
                  text: texto,
                  prompt: Text(indicacion).foregroundStyle(Color.textoTerciario),
                  axis: .vertical)
            .lineLimit(3...8)
            .foregroundStyle(.crema)
            .filaCyclo()
    }

    // Copia los textos a la cuenta solo si cambiaron
    private func guardarTextos() {
        if cuenta.infoNegocio != infoNegocio { cuenta.infoNegocio = infoNegocio }
        if cuenta.pasarAPersona != pasarAPersona { cuenta.pasarAPersona = pasarAPersona }
    }
}

#Preview {
    NavigationStack {
        AjustesAsistenteView(cuenta: DatosDePrueba.primero(Cuenta.self))
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
