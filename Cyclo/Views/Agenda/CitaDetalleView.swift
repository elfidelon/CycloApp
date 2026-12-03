//
//  CitaDetalleView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Detalle de una cita: horario, cliente, quién la agendó, estado y notas
struct CitaDetalleView: View {
    @Bindable var cita: Cita
    @State private var confirmarCancelacion = false
    // Copia local de las notas: se pasa a la cita al dejar de escribir, no en cada tecla
    @State private var notas: String

    init(cita: Cita) {
        _cita = Bindable(wrappedValue: cita)
        _notas = State(initialValue: cita.notas)
    }

    var body: some View {
        let estado = cita.estadoCita

        Form {
            // Servicio y horario, sin tarjeta, como título de la pantalla
            Section {
                VStack(alignment: .leading, spacing: 6) {
                    Text(cita.servicio)
                        .font(.title2.bold())
                        .foregroundStyle(.crema)
                    Text(Formatos.conMayuscula(Formatos.fechaLarga(cita.fecha)))
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                    Text("\(Formatos.hora(cita.fecha)) – \(Formatos.hora(cita.fin))")
                        .font(.title3.monospacedDigit().weight(.semibold))
                        .foregroundStyle(.cyclo)
                }
                .padding(.vertical, 4)
                .listRowBackground(Color.noche)
            }

            Section {
                FilaDato(icono: "person.fill", titulo: "Cliente", valor: cita.cliente)
                    .filaCyclo()
                FilaDato(icono: "phone.fill", titulo: "Teléfono", valor: cita.telefono)
                    .filaCyclo()
                FilaDato(icono: cita.agendadaPorIA ? "sparkles" : "person.2.fill",
                         titulo: "La agendó",
                         valor: cita.agendadaPorIA ? "Tu asistente" : "Tu equipo",
                         colorValor: cita.agendadaPorIA ? .cyclo : .crema)
                    .filaCyclo()
                if let prospecto = cita.prospecto {
                    NavigationLink(value: prospecto) {
                        FilaDato(icono: "gauge.with.needle.fill", titulo: "Puntaje del prospecto",
                                 valor: "\(prospecto.puntaje) pts", colorValor: prospecto.temperatura.color)
                    }
                    .filaCyclo()
                }
            }

            Section {
                Picker("Estado", selection: $cita.estadoCita.animation(.snappy)) {
                    ForEach(EstadoCita.allCases) { opcion in
                        Label(opcion.titulo, systemImage: opcion.icono).tag(opcion)
                    }
                }
                .pickerStyle(.menu)
                .tint(estado.color)
                .filaCyclo()

                Stepper(value: $cita.duracionMin, in: 15...240, step: 15) {
                    HStack {
                        Text("Duración")
                        Spacer()
                        Text("\(cita.duracionMin) min")
                            .monospacedDigit()
                            .foregroundStyle(.cyclo)
                    }
                }
                .filaCyclo()

                Toggle(isOn: $cita.recordatorio) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Recordatorio por WhatsApp")
                        Text("24 h y 2 h antes")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
                .filaCyclo()
            }

            Section {
                TextField("Notas", text: $notas,
                          prompt: Text("Algo que debas saber para esta cita…").foregroundStyle(.textoTerciario),
                          axis: .vertical)
                    .lineLimit(3...8)
                    .filaCyclo()
            } header: {
                EncabezadoSeccion("Notas")
            }

            Section {
                if let enlace = Marca.enlaceWhatsApp(cita.telefono) {
                    Link(destination: enlace) {
                        Label("Escribirle por WhatsApp", systemImage: "arrow.up.forward.app")
                            .foregroundStyle(.cyclo)
                    }
                    .filaCyclo()
                }
                if estado == .confirmada {
                    Button {
                        confirmarCancelacion = true
                    } label: {
                        Text("Cancelar cita")
                            .foregroundStyle(.ambar)
                    }
                    .filaCyclo()
                }
            }
        }
        .foregroundStyle(.crema)
        .scrollDismissesKeyboard(.interactively)
        .fondoCyclo()
        .navigationTitle("Cita")
        .navigationBarTitleDisplayMode(.inline)
        .alert("¿Cancelar la cita de \(cita.cliente)?", isPresented: $confirmarCancelacion) {
            Button("Cancelar cita", role: .destructive) {
                withAnimation { cita.estadoCita = .cancelada }
            }
            Button("No", role: .cancel) {}
        } message: {
            Text("Avísale por WhatsApp para que no llegue.")
        }
        .task(id: notas) {
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            guardarNotas()
        }
        .onDisappear(perform: guardarNotas)
    }

    private func guardarNotas() {
        if cita.notas != notas {
            cita.notas = notas
        }
    }
}

#Preview {
    NavigationStack {
        CitaDetalleView(cita: DatosDePrueba.primero(Cita.self))
            .destinosCyclo()
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
