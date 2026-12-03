//
//  MensajesView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Los chats de WhatsApp, empezando por los importantes
struct MensajesView: View {
    enum Filtro: CaseIterable {
        case importantes, equipo, todas

        var titulo: String {
            switch self {
            case .importantes: "Importantes"
            case .equipo: "Con tu equipo"
            case .todas: "Todas"
            }
        }
    }

    @Query(sort: \Conversacion.ultimaFecha, order: .reverse) private var conversaciones: [Conversacion]

    @State private var filtro: Filtro = .importantes
    @State private var busqueda = ""

    // Los chats del filtro elegido que coinciden con la búsqueda, en una sola pasada.
    // En el body se guarda en un let para no calcularlo más de una vez.
    private var filtradas: [Conversacion] {
        let texto = busqueda.trimmingCharacters(in: .whitespaces)
        return conversaciones.filter { conversacion in
            let pasaFiltro: Bool = switch filtro {
            case .importantes: conversacion.importante
            case .equipo: conversacion.estadoConversacion == .equipo
            case .todas: true
            }
            guard pasaFiltro else { return false }
            return texto.isEmpty
                || conversacion.contacto.localizedCaseInsensitiveContains(texto)
                || conversacion.mensajes.contains { $0.texto.localizedCaseInsensitiveContains(texto) }
        }
    }

    var body: some View {
        let lista = filtradas

        NavigationStack {
            List {
                // Filtro nativo en una fila sin fondo
                Section {
                    Picker("Mostrar", selection: $filtro.animation(.snappy)) {
                        ForEach(Filtro.allCases, id: \.self) { opcion in
                            Text(opcion.titulo).tag(opcion)
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.noche)
                    .listRowInsets(EdgeInsets())
                }

                if !lista.isEmpty {
                    Section {
                        ForEach(lista) { conversacion in
                            NavigationLink(value: conversacion) {
                                FilaConversacion(conversacion: conversacion)
                            }
                            .filaCyclo()
                            .swipeActions(edge: .leading) {
                                Button {
                                    conversacion.importante.toggle()
                                } label: {
                                    Label(conversacion.importante ? "Quitar" : "Importante",
                                          systemImage: conversacion.importante ? "star.slash" : "star.fill")
                                }
                                .tint(.ambar)
                            }
                            .swipeActions(edge: .trailing) {
                                if conversacion.noLeidos > 0 {
                                    Button {
                                        conversacion.noLeidos = 0
                                    } label: {
                                        Label("Leído", systemImage: "envelope.open.fill")
                                    }
                                    .tint(.cyclo)
                                }
                                if conversacion.estadoConversacion != .resuelta {
                                    Button {
                                        conversacion.estadoConversacion = .resuelta
                                        conversacion.importante = false
                                    } label: {
                                        Label("Resuelta", systemImage: "checkmark")
                                    }
                                    // Noche y no crema: el texto del botón de deslizar siempre sale claro
                                    .tint(.noche)
                                }
                            }
                        }
                    } header: {
                        EncabezadoSeccion(lista.count == 1 ? "1 conversación" : "\(lista.count) conversaciones")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(.compact)
            .fondoCyclo()
            .navigationTitle("Mensajes")
            .searchable(text: $busqueda, prompt: "Buscar en tus chats")
            .overlay {
                if lista.isEmpty {
                    estadoVacio
                        // No tiene botones: así no tapa el filtro de arriba
                        .allowsHitTesting(false)
                }
            }
            .destinosCyclo()
        }
    }

    // El texto del estado vacío depende de la búsqueda o del filtro elegido
    @ViewBuilder
    private var estadoVacio: some View {
        let texto = busqueda.trimmingCharacters(in: .whitespaces)
        if !texto.isEmpty {
            EstadoVacio(icono: "magnifyingglass", titulo: "Sin resultados",
                        mensaje: filtro == .todas ? "No hay chats con “\(texto)”."
                                                  : "No hay chats con “\(texto)” en este filtro.")
        } else {
            switch filtro {
            case .importantes:
                EstadoVacio(icono: "star", titulo: "Nada urgente",
                            mensaje: "Tu asistente marca como importante lo que necesita a una persona.")
            case .equipo:
                EstadoVacio(icono: "person.wave.2", titulo: "Nada con tu equipo",
                            mensaje: "Aquí salen los chats que atiende tu equipo.")
            case .todas:
                EstadoVacio(icono: "bubble.left.and.bubble.right", titulo: "Sin mensajes",
                            mensaje: "Aquí salen tus chats de WhatsApp en cuanto alguien te escriba.")
            }
        }
    }
}

// Renglón de un chat: contacto, último mensaje, hora y estado
struct FilaConversacion: View {
    let conversacion: Conversacion

    var body: some View {
        let sinLeer = conversacion.noLeidos > 0

        HStack(alignment: .top, spacing: 12) {
            Avatar(nombre: conversacion.contacto, tamano: 44, sinLeer: sinLeer)

            VStack(alignment: .leading, spacing: 4) {
                HStack(alignment: .firstTextBaseline) {
                    Text(conversacion.contacto)
                        .font(.body.weight(sinLeer ? .bold : .semibold))
                        .foregroundStyle(.crema)
                        .lineLimit(1)
                    if conversacion.importante {
                        Image(systemName: "star.fill")
                            .font(.caption2)
                            .foregroundStyle(.ambar)
                            .accessibilityLabel("Importante")
                    }
                    Spacer()
                    Text(Formatos.cuandoChat(conversacion.ultimaFecha))
                        .font(.caption)
                        .monospacedDigit()
                        .foregroundStyle(sinLeer ? Color.cyclo : Color.textoSecundario)
                }

                if let ultimo = conversacion.ultimoMensaje {
                    Text(prefijo(ultimo.autorMensaje) + ultimo.texto)
                        .font(.subheadline)
                        .foregroundStyle(sinLeer ? Color.crema : Color.textoSecundario)
                        .lineLimit(2)
                }

                HStack(spacing: 6) {
                    Etiqueta(texto: conversacion.estadoConversacion.titulo,
                             icono: conversacion.estadoConversacion.icono,
                             color: conversacion.estadoConversacion.color)
                    if sinLeer {
                        Text(conversacion.noLeidos == 1 ? "1 nuevo" : "\(conversacion.noLeidos) nuevos")
                            .font(.caption.weight(.semibold))
                            .foregroundStyle(.cyclo)
                    }
                }
            }
        }
        .padding(.vertical, 4)
    }

    private func prefijo(_ autor: AutorMensaje) -> String {
        switch autor {
        case .asistente: "Asistente: "
        case .equipo: "Tú: "
        default: ""
        }
    }
}

#Preview {
    MensajesView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Navegacion())
        .preferredColorScheme(.dark)
}
