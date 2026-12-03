//
//  NuevaCitaView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Hoja modal para que el equipo agende una cita a mano
struct NuevaCitaView: View {
    var prospecto: Prospecto? = nil
    var fechaInicial: Date? = nil

    @Environment(\.dismiss) private var cerrar
    @Environment(\.modelContext) private var contexto
    @Query(sort: \Prospecto.puntaje, order: .reverse) private var prospectos: [Prospecto]
    @Query private var cuentas: [Cuenta]

    @State private var elegido: Prospecto?
    @State private var nombre = ""
    @State private var telefono = ""
    @State private var servicio = ""
    @State private var fecha = Date.now
    @State private var duracion = 45
    @State private var recordatorio = true
    @State private var notas = ""
    @State private var intento = false

    private var servicios: [String] {
        cuentas.first?.tipoGiro.servicios ?? Giro.otro.servicios
    }

    private var errorNombre: String? {
        elegido == nil && nombre.trimmingCharacters(in: .whitespaces).isEmpty ? "¿Para quién es la cita?" : nil
    }
    private var errorServicio: String? {
        servicio.trimmingCharacters(in: .whitespaces).isEmpty ? "Escribe el servicio" : nil
    }

    var body: some View {
        // Se filtra una sola vez por redibujo
        let abiertos = prospectos.filter(\.abierto)

        NavigationStack {
            Form {
                Section {
                    Picker("¿Para quién?", selection: $elegido) {
                        Text("Otra persona").tag(Prospecto?.none)
                        ForEach(abiertos) { opcion in
                            Text("\(opcion.nombre) · \(opcion.puntaje) pts").tag(Prospecto?.some(opcion))
                        }
                        // Si se abrió desde la ficha de un cliente o perdido, también aparece
                        if let prospecto, !prospecto.abierto {
                            Text(prospecto.nombre).tag(Prospecto?.some(prospecto))
                        }
                    }
                    .pickerStyle(.menu)
                    .filaCyclo()

                    if elegido == nil {
                        TextField("Nombre", text: $nombre,
                                  prompt: Text("Nombre del cliente").foregroundStyle(.textoTerciario))
                            .textContentType(.name)
                            .filaCyclo()
                        TextField("Teléfono", text: $telefono,
                                  prompt: Text("477 000 0000").foregroundStyle(.textoTerciario))
                            .keyboardType(.phonePad)
                            .filaCyclo()
                    }
                } footer: {
                    if intento, let errorNombre {
                        mensajeError(errorNombre)
                    }
                }

                Section {
                    TextField("Servicio", text: $servicio,
                              prompt: Text("¿Qué se va a hacer?").foregroundStyle(.textoTerciario))
                        .filaCyclo()
                } header: {
                    EncabezadoSeccion("Servicio")
                } footer: {
                    if intento, let errorServicio {
                        mensajeError(errorServicio)
                    }
                }

                // Servicios del giro para elegir con un toque, en una fila sin fondo
                Section {
                    ScrollView(.horizontal, showsIndicators: false) {
                        HStack(spacing: 8) {
                            ForEach(servicios, id: \.self) { opcion in
                                ChipFiltro(titulo: opcion, seleccionado: servicio == opcion) {
                                    servicio = opcion
                                }
                            }
                        }
                    }
                    .listRowBackground(Color.noche)
                    .listRowInsets(EdgeInsets())
                }

                Section {
                    DatePicker("Fecha y hora", selection: $fecha, in: Date.now.addingTimeInterval(-3_600)...,
                               displayedComponents: [.date, .hourAndMinute])
                        .filaCyclo()

                    Stepper(value: $duracion, in: 15...240, step: 15) {
                        HStack {
                            Text("Duración")
                            Spacer()
                            Text("\(duracion) min")
                                .monospacedDigit()
                                .foregroundStyle(.cyclo)
                        }
                    }
                    .filaCyclo()

                    Toggle(isOn: $recordatorio) {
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
                              prompt: Text("Opcional").foregroundStyle(.textoTerciario),
                              axis: .vertical)
                        .lineLimit(3...6)
                        .filaCyclo()
                } header: {
                    EncabezadoSeccion("Notas")
                }
            }
            .foregroundStyle(.crema)
            .listSectionSpacing(.compact)
            .scrollDismissesKeyboard(.interactively)
            .fondoCyclo()
            .navigationTitle("Nueva cita")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { cerrar() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Guardar") { guardar() }
                        .fontWeight(.bold)
                }
            }
            .onAppear(perform: prepararDatos)
        }
        .tint(.cyclo)
        .presentationDragIndicator(.visible)
    }

    // Mensaje de error bajo la sección, en ámbar
    private func mensajeError(_ texto: String) -> some View {
        Label(texto, systemImage: "exclamationmark.circle")
            .font(.footnote)
            .foregroundStyle(.ambar)
    }

    private func prepararDatos() {
        guard !intento else { return }
        elegido = prospecto
        servicio = prospecto?.interes ?? ""
        // Siguiente hora en punto del día elegido (o de hoy). Un día pasado (ayer) cuenta como hoy.
        let calendario = Calendar.current
        let base = max(fechaInicial ?? .now, calendario.startOfDay(for: .now))
        let horaActual = calendario.component(.hour, from: .now)
        var dia = base
        var hora = 10
        if calendario.isDateInToday(base) {
            if horaActual + 1 <= 20 {
                hora = horaActual + 1
            } else {
                // Ya cerró por hoy: mañana a las 10
                dia = calendario.date(byAdding: .day, value: 1, to: base) ?? base
            }
        }
        fecha = calendario.date(bySettingHour: hora, minute: 0, second: 0, of: dia) ?? .now
    }

    private func guardar() {
        intento = true
        guard errorNombre == nil, errorServicio == nil else { return }

        let cliente = elegido?.nombre ?? nombre.trimmingCharacters(in: .whitespaces)
        let cita = Cita(
            servicio: servicio.trimmingCharacters(in: .whitespaces),
            cliente: cliente,
            telefono: elegido?.telefono ?? telefono,
            fecha: fecha,
            duracionMin: duracion,
            estado: .confirmada,
            agendadaPorIA: false,
            recordatorio: recordatorio,
            notas: notas
        )
        contexto.insert(cita)

        if let elegido {
            cita.prospecto = elegido
            if elegido.etapaProspecto == .nuevo || elegido.etapaProspecto == .calificado {
                elegido.etapaProspecto = .conCita
            }
            elegido.ultimaActividad = .now
        }
        Operaciones.registrar(.agendo, "\(cita.servicio) · \(cliente) · \(Formatos.fechaCorta(fecha)) \(Formatos.hora(fecha)) · por tu equipo",
                              en: contexto)
        try? contexto.save()
        cerrar()
    }
}

#Preview {
    NuevaCitaView(prospecto: DatosDePrueba.prospecto)
        .modelContainer(DatosDePrueba.contenedor)
        .preferredColorScheme(.dark)
}
