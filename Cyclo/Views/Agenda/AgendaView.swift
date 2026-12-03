//
//  AgendaView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Agenda del negocio: tira de días arriba y las citas del día elegido.
// En el plan Básico se muestra la invitación a subir a Pro.
struct AgendaView: View {
    @Query private var citas: [Cita]
    @Query(sort: \Suscripcion.fechaInicio) private var suscripciones: [Suscripcion]

    @State private var diaElegido = Calendar.current.startOfDay(for: .now)
    @State private var mostrarNuevaCita = false
    @State private var mostrarCambioPlan = false

    // Solo trae las citas que caben en la tira: de ayer a 13 días adelante
    init() {
        let calendario = Calendar.current
        let hoy = calendario.startOfDay(for: .now)
        let desde = calendario.date(byAdding: .day, value: -1, to: hoy) ?? hoy
        let hasta = calendario.date(byAdding: .day, value: 14, to: hoy) ?? hoy
        _citas = Query(filter: #Predicate<Cita> { cita in
            cita.fecha >= desde && cita.fecha < hasta
        }, sort: \Cita.fecha)
    }

    // Del día de ayer a 13 días adelante
    private var dias: [Date] {
        let calendario = Calendar.current
        let hoy = calendario.startOfDay(for: .now)
        return (-1...13).compactMap { desplazamiento in
            calendario.date(byAdding: .day, value: desplazamiento, to: hoy).map { calendario.startOfDay(for: $0) }
        }
    }

    var body: some View {
        let incluyeAgenda = suscripciones.contains { $0.vigente && $0.tipoPlan.incluyeAgenda }
        // Sin número vigente no hay plan que subir: no se ofrece el botón
        let vigente = suscripciones.first(where: \.vigente)

        NavigationStack {
            Group {
                if incluyeAgenda {
                    agenda
                } else {
                    EstadoVacio(icono: "lock.fill",
                                titulo: vigente == nil ? "Sin plan activo" : "Tu plan Básico no agenda",
                                mensaje: "Con Pro tu asistente agenda, reagenda y cancela citas, y manda recordatorios 24 h y 2 h antes.",
                                textoBoton: vigente == nil ? nil : "Subir a Pro") {
                        mostrarCambioPlan = true
                    }
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                }
            }
            .fondoCyclo()
            .navigationTitle("Agenda")
            .toolbar {
                if incluyeAgenda {
                    ToolbarItem(placement: .topBarTrailing) {
                        Button {
                            mostrarNuevaCita = true
                        } label: {
                            Image(systemName: "plus")
                        }
                        .accessibilityLabel("Nueva cita")
                    }
                }
            }
            .sheet(isPresented: $mostrarNuevaCita) {
                NuevaCitaView(fechaInicial: diaElegido)
            }
            .sheet(isPresented: $mostrarCambioPlan) {
                if let suscripcion = vigente {
                    CambiarPlanView(suscripcion: suscripcion)
                }
            }
            .destinosCyclo()
        }
    }

    private var agenda: some View {
        // Todo se calcula una sola vez por redibujo
        let calendario = Calendar.current
        let delDia = citas.filter { calendario.isDate($0.fecha, inSameDayAs: diaElegido) }
        let porIA = delDia.reduce(0) { $0 + ($1.agendadaPorIA ? 1 : 0) }
        let cuantas = delDia.count == 1 ? "1 cita" : "\(delDia.count) citas"
        let conCitas = Set(citas.lazy
            .filter { $0.estadoCita != .cancelada }
            .map { calendario.startOfDay(for: $0.fecha) })

        return List {
            Section {
                TiraDeDias(dias: dias, conCitas: conCitas, elegido: $diaElegido)
                    .listRowBackground(Color.noche)
                    .listRowInsets(EdgeInsets())
            }

            Section {
                if delDia.isEmpty {
                    Text("No hay citas este día. Tu asistente aparta en cuanto alguien pida.")
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                        .filaCyclo()
                    Button("Agendar una cita") {
                        mostrarNuevaCita = true
                    }
                    .foregroundStyle(.cyclo)
                    .filaCyclo()
                } else {
                    ForEach(delDia) { cita in
                        NavigationLink(value: cita) {
                            FilaCita(cita: cita)
                        }
                        .filaCyclo()
                    }
                }
            } header: {
                HStack(alignment: .firstTextBaseline) {
                    Text(Formatos.conMayuscula(Formatos.dia(diaElegido)))
                        .font(.title3.bold())
                        .foregroundStyle(.crema)
                    Spacer()
                    if !delDia.isEmpty {
                        Text("\(cuantas) · \(porIA) por tu asistente")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
                .textCase(nil)
            }
        }
        .listStyle(.insetGrouped)
        .listSectionSpacing(.compact)
    }
}

// Tira de días al estilo de Calendario: el día elegido va en un círculo teal,
// hoy con el número en teal y un punto abajo si ese día tiene citas
private struct TiraDeDias: View {
    let dias: [Date]
    let conCitas: Set<Date>
    @Binding var elegido: Date

    // Crece con el tamaño de letra del sistema
    @ScaledMetric(relativeTo: .title3) private var diametro: CGFloat = 38

    private static let estiloSemana = Date.FormatStyle(locale: Formatos.mexico).weekday(.abbreviated)
    private static let estiloNumero = Date.FormatStyle(locale: Formatos.mexico).day()

    var body: some View {
        let calendario = Calendar.current

        ScrollView(.horizontal, showsIndicators: false) {
            HStack(spacing: 2) {
                ForEach(dias, id: \.self) { dia in
                    let esElegido = calendario.isDate(dia, inSameDayAs: elegido)
                    let esHoy = calendario.isDateInToday(dia)
                    let tiene = conCitas.contains(dia)

                    Button {
                        withAnimation(.snappy) { elegido = dia }
                    } label: {
                        VStack(spacing: 4) {
                            Text(dia.formatted(Self.estiloSemana))
                                .font(.caption2.weight(.semibold))
                                .foregroundStyle(.textoSecundario)
                            Text(dia.formatted(Self.estiloNumero))
                                .font(.title3.weight(esElegido || esHoy ? .semibold : .regular))
                                .monospacedDigit()
                                .foregroundStyle(esElegido ? Color.noche : (esHoy ? Color.cyclo : Color.crema))
                                .frame(width: diametro, height: diametro)
                                .background {
                                    if esElegido {
                                        Circle().fill(Color.cyclo)
                                    }
                                }
                            Circle()
                                .fill(tiene ? Color.cyclo : Color.cyclo.opacity(0))
                                .frame(width: 5, height: 5)
                        }
                        .frame(minWidth: diametro + 8)
                        .padding(.vertical, 8)
                        .contentShape(Rectangle())
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(tiene ? "\(Formatos.dia(dia)), con citas" : Formatos.dia(dia))
                    .accessibilityAddTraits(esElegido ? .isSelected : [])
                }
            }
            .padding(.horizontal, 8)
        }
    }
}

// Renglón de una cita: hora, servicio, cliente y estado
struct FilaCita: View {
    let cita: Cita
    var mostrarDia = false

    // Ancho de la columna de la hora; crece con el tamaño de letra
    @ScaledMetric(relativeTo: .body) private var anchoHora: CGFloat = 84

    var body: some View {
        let estado = cita.estadoCita

        HStack(alignment: .center, spacing: 12) {
            VStack(alignment: .leading, spacing: 2) {
                if mostrarDia {
                    Text(Formatos.conMayuscula(Formatos.dia(cita.fecha)))
                        .font(.caption.weight(.semibold))
                        .foregroundStyle(.cyclo)
                        .lineLimit(2)
                }
                Text(Formatos.hora(cita.fecha))
                    .font(.body.monospacedDigit().weight(.semibold))
                    .foregroundStyle(.crema)
                    .lineLimit(1)
                    .minimumScaleFactor(0.8)
                Text("\(cita.duracionMin) min")
                    .font(.caption)
                    .monospacedDigit()
                    .foregroundStyle(.textoSecundario)
            }
            .frame(width: anchoHora, alignment: .leading)

            Capsule()
                .fill(estado.color)
                .frame(width: 3)
                .padding(.vertical, 2)
                .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 2) {
                Text(cita.servicio)
                    .font(.body.weight(.semibold))
                    .foregroundStyle(.crema)
                    .lineLimit(1)
                    .strikethrough(estado == .cancelada)
                Text(cita.cliente)
                    .font(.subheadline)
                    .foregroundStyle(.textoSecundario)
                    .lineLimit(1)
                HStack(spacing: 4) {
                    Text(estado.titulo)
                        .foregroundStyle(estado.color)
                    if cita.agendadaPorIA {
                        Image(systemName: "sparkles")
                            .foregroundStyle(.cyclo)
                            .accessibilityLabel("La agendó tu asistente")
                    }
                }
                .font(.caption.weight(.medium))
            }

            Spacer(minLength: 0)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    AgendaView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Navegacion())
        .preferredColorScheme(.dark)
}
