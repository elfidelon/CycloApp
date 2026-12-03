//
//  InicioView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Resumen del día en una lista agrupada: el asistente, el cobro pendiente,
// el uso del mes, quién te necesita, las próximas citas y los mejores prospectos.
struct InicioView: View {
    @Environment(Navegacion.self) private var navegacion

    // Cada consulta trae solo lo que se muestra (filtro y límite en la base, no en el body)
    @Query(InicioView.unaCuenta) private var cuentas: [Cuenta]
    @Query private var vigentes: [Suscripcion]
    @Query private var citas: [Cita]
    @Query(InicioView.cobroPendiente) private var cobrosPendientes: [Cobro]
    @Query(InicioView.teNecesitan) private var importantes: [Conversacion]
    @Query(InicioView.abiertos) private var abiertos: [Prospecto]

    @State private var mostrarCambioPlan = false

    init() {
        let cancelada = EstadoSuscripcion.cancelada.rawValue
        _vigentes = Query(filter: #Predicate<Suscripcion> { $0.estado != cancelada },
                          sort: \Suscripcion.fechaInicio)

        // Solo las citas de hoy en adelante
        let hoy = Calendar.current.startOfDay(for: .now)
        _citas = Query(filter: #Predicate<Cita> { $0.fecha >= hoy }, sort: \Cita.fecha)
    }

    // MARK: - Consultas

    private static var unaCuenta: FetchDescriptor<Cuenta> {
        var descriptor = FetchDescriptor<Cuenta>()
        descriptor.fetchLimit = 1
        return descriptor
    }

    private static var cobroPendiente: FetchDescriptor<Cobro> {
        var descriptor = FetchDescriptor<Cobro>(predicate: #Predicate<Cobro> { $0.pagado == false },
                                                sortBy: [SortDescriptor(\.vencimiento)])
        descriptor.fetchLimit = 1
        return descriptor
    }

    // Conversaciones que necesitan al dueño (se muestran máximo 3)
    private static var teNecesitan: FetchDescriptor<Conversacion> {
        let resuelta = EstadoConversacion.resuelta.rawValue
        var descriptor = FetchDescriptor<Conversacion>(
            predicate: #Predicate<Conversacion> { $0.importante && $0.estado != resuelta },
            sortBy: [SortDescriptor(\.ultimaFecha, order: .reverse)])
        descriptor.fetchLimit = 3
        return descriptor
    }

    // Prospectos que siguen en juego, del mejor puntaje al peor
    private static var abiertos: FetchDescriptor<Prospecto> {
        let cliente = EtapaProspecto.cliente.rawValue
        let perdido = EtapaProspecto.perdido.rawValue
        return FetchDescriptor<Prospecto>(
            predicate: #Predicate<Prospecto> { $0.etapa != cliente && $0.etapa != perdido },
            sortBy: [SortDescriptor(\.puntaje, order: .reverse)])
    }

    // MARK: - Vista

    var body: some View {
        // Cada valor se calcula una sola vez por redibujo
        let calendario = Calendar.current
        let ahora = Date.now
        let respuestasHoy = vigentes.reduce(0) { $0 + $1.respuestasHoy }
        let personasMes = vigentes.reduce(0) { $0 + $1.personasEsteMes }
        // El límite es del plan de la cuenta (el del primer número), no se suma por número. 0 = sin límite.
        let limiteMes = vigentes.first?.tipoPlan.limitePersonas ?? 0
        let incluyeAgenda = vigentes.contains { $0.tipoPlan.incluyeAgenda }
        let citasHoy = citas.filter { calendario.isDateInToday($0.fecha) && $0.estadoCita != .cancelada }.count
        let proximas = Array(citas.lazy.filter { $0.fin > ahora && $0.estadoCita == .confirmada }.prefix(3))
        // Vienen ordenados por puntaje: los calientes son los primeros
        let calientes = abiertos.prefix { $0.temperatura == .caliente }.count

        NavigationStack {
            List {
                seccionAsistente(respuestasHoy: respuestasHoy)

                if let cobro = cobrosPendientes.first {
                    seccionCobro(cobro)
                }

                // Sin números vigentes no hay plan: no se muestra "sin límite"
                if !vigentes.isEmpty {
                    Section {
                        MedidorUso(usado: personasMes, limite: limiteMes)
                            .filaCyclo()
                    } header: {
                        EncabezadoSeccion("Este mes")
                    }
                }

                if !importantes.isEmpty {
                    seccionImportantes
                }

                seccionCitas(incluyeAgenda: incluyeAgenda, proximas: proximas, citasHoy: citasHoy)

                seccionMejores(calientes: calientes)
            }
            .listStyle(.insetGrouped)
            .fondoCyclo()
            .navigationTitle("Inicio")
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    Link(destination: Marca.whatsapp) {
                        Label("Hablar con Cyclo", systemImage: "questionmark.bubble")
                    }
                }
            }
            .destinosCyclo()
            .sheet(isPresented: $mostrarCambioPlan) {
                if let suscripcion = vigentes.first {
                    CambiarPlanView(suscripcion: suscripcion)
                }
            }
        }
    }

    // MARK: - Secciones

    // 1. El asistente (se puede pausar) y su bitácora. La fecha va en el encabezado.
    private func seccionAsistente(respuestasHoy: Int) -> some View {
        Section {
            if let cuenta = cuentas.first {
                Toggle(isOn: Bindable(cuenta).asistenteActivo.animation(.snappy)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Asistente")
                            .foregroundStyle(.crema)
                        Text(cuenta.asistenteActivo
                             ? cantidad(respuestasHoy, "respuesta hoy", "respuestas hoy")
                             : "En pausa · contesta tu equipo")
                            .font(.footnote)
                            .foregroundStyle(Color.textoSecundario)
                    }
                }
                .tint(.cyclo)
                .filaCyclo()
            }
            NavigationLink {
                BitacoraView()
            } label: {
                Label {
                    Text("Lo que hizo tu asistente")
                        .foregroundStyle(.crema)
                } icon: {
                    Image(systemName: "text.alignleft")
                        .foregroundStyle(.cyclo)
                }
            }
            .filaCyclo()
        } header: {
            EncabezadoSeccion(Formatos.conMayuscula(Formatos.fechaLarga(.now)))
        }
    }

    // 2. Cobro pendiente o vencido: lo único ámbar es el ícono. Se paga desde el detalle.
    private func seccionCobro(_ cobro: Cobro) -> some View {
        let estado = cobro.estado
        let vencido = estado == .vencido

        return Section {
            NavigationLink(value: cobro) {
                LabeledContent {
                    Text(Formatos.monedaExacta(cobro.total))
                        .monospacedDigit()
                        .foregroundStyle(.crema)
                } label: {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(vencido ? "Cobro vencido" : "Cobro pendiente")
                                .foregroundStyle(.crema)
                            Text("\(vencido ? "Venció" : "Vence") el \(Formatos.fechaCorta(cobro.vencimiento))")
                                .font(.footnote)
                                .foregroundStyle(Color.textoSecundario)
                        }
                    } icon: {
                        Image(systemName: estado.icono)
                            .foregroundStyle(.ambar)
                    }
                }
            }
            .filaCyclo()
        }
    }

    // 4. Conversaciones que necesitan al dueño (máximo 3) y enlace a Mensajes
    private var seccionImportantes: some View {
        Section {
            ForEach(importantes) { conversacion in
                NavigationLink(value: conversacion) {
                    HStack(spacing: 12) {
                        Avatar(nombre: conversacion.contacto, tamano: 32, sinLeer: conversacion.noLeidos > 0)
                        VStack(alignment: .leading, spacing: 2) {
                            Text(conversacion.contacto)
                                .foregroundStyle(.crema)
                                .lineLimit(1)
                            Text(conversacion.motivo)
                                .font(.footnote)
                                .foregroundStyle(Color.textoSecundario)
                                .lineLimit(1)
                        }
                    }
                }
            }
            .filaCyclo()

            Button {
                navegacion.pestana = .mensajes
            } label: {
                Text("Ver todos los mensajes")
                    .foregroundStyle(.cyclo)
            }
            .filaCyclo()
        } header: {
            EncabezadoSeccion("Te necesitan")
        }
    }

    // 5. Próximas citas (máximo 3) o, en Básico, la invitación a subir de plan
    private func seccionCitas(incluyeAgenda: Bool, proximas: [Cita], citasHoy: Int) -> some View {
        Section {
            if !incluyeAgenda {
                if !vigentes.isEmpty {
                    Button {
                        mostrarCambioPlan = true
                    } label: {
                        Label("Sube a Pro para agendar", systemImage: "lock.fill")
                            .foregroundStyle(.cyclo)
                    }
                    .filaCyclo()
                }
            } else {
                if proximas.isEmpty {
                    Text("No hay citas próximas.")
                        .foregroundStyle(Color.textoSecundario)
                        .filaCyclo()
                } else {
                    ForEach(proximas) { cita in
                        NavigationLink(value: cita) {
                            FilaCita(cita: cita, mostrarDia: true)
                        }
                    }
                    .filaCyclo()
                }
                Button {
                    navegacion.pestana = .agenda
                } label: {
                    Text("Ver agenda")
                        .foregroundStyle(.cyclo)
                }
                .filaCyclo()
            }
        } header: {
            EncabezadoSeccion("Próximas citas")
        } footer: {
            pie(incluyeAgenda
                ? cantidad(citasHoy, "cita hoy", "citas hoy")
                : "Con Pro tu asistente aparta citas, manda recordatorios y da seguimiento.")
        }
    }

    // 6. Los 3 prospectos con mejor puntaje (las mismas filas de Prospectos)
    private func seccionMejores(calientes: Int) -> some View {
        Section {
            ForEach(abiertos.prefix(3)) { prospecto in
                NavigationLink(value: prospecto) {
                    FilaProspecto(prospecto: prospecto)
                }
            }
            .filaCyclo()

            Button {
                navegacion.pestana = .prospectos
            } label: {
                Text("Ver todos los prospectos")
                    .foregroundStyle(.cyclo)
            }
            .filaCyclo()
        } header: {
            EncabezadoSeccion("Mejor calificados")
        } footer: {
            pie(cantidad(calientes, "prospecto caliente", "prospectos calientes"))
        }
    }

    // MARK: - Textos de sección

    private func pie(_ texto: String) -> some View {
        Text(texto)
            .font(.footnote)
            .foregroundStyle(Color.textoSecundario)
    }

    // "1 cita hoy", "3 citas hoy"
    private func cantidad(_ numero: Int, _ singular: String, _ plural: String) -> String {
        "\(Formatos.numero(numero)) \(numero == 1 ? singular : plural)"
    }
}

#Preview {
    InicioView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Navegacion())
        .preferredColorScheme(.dark)
}
