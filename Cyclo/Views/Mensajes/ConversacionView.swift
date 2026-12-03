//
//  ConversacionView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Un chat completo: burbujas del cliente, del asistente y del equipo,
// con las líneas de la bitácora en medio. El equipo puede contestar desde aquí.
struct ConversacionView: View {
    @Bindable var conversacion: Conversacion
    @Environment(\.modelContext) private var contexto
    @Query private var cuentas: [Cuenta]

    private var pausaHoras: Int { cuentas.first?.pausaHoras ?? 12 }

    // El toggle "asistente contestando" cambia el estado de la conversación
    private var asistenteContesta: Binding<Bool> {
        Binding(
            get: { conversacion.estadoConversacion == .asistente },
            set: { conversacion.estadoConversacion = $0 ? .asistente : .equipo }
        )
    }

    var body: some View {
        // Los mensajes se ordenan una sola vez por cada body
        let mensajes = conversacion.mensajesOrdenados

        ScrollViewReader { lector in
            ScrollView {
                // VStack (no Lazy): un chat tiene pocos mensajes y así el ancla de abajo mide bien desde el inicio
                VStack(spacing: 12) {
                    encabezado
                    ForEach(mensajes) { mensaje in
                        BurbujaMensaje(mensaje: mensaje)
                            .id(mensaje.id)
                    }
                }
                .padding(.horizontal, 20)
                .padding(.vertical, 12)
            }
            // Abre en el último mensaje, como Mensajes de iOS
            .defaultScrollAnchor(.bottom)
            .scrollDismissesKeyboard(.interactively)
            .onAppear {
                // Solo se escribe si hace falta: escribir 0 sobre 0 también redibuja el badge y las listas
                if conversacion.noLeidos > 0 {
                    conversacion.noLeidos = 0
                }
            }
            .onChange(of: mensajes.count) {
                bajar(a: mensajes.last, con: lector)
            }
        }
        .safeAreaInset(edge: .bottom) {
            BarraRespuesta(pausaHoras: pausaHoras,
                           avisarPausa: conversacion.estadoConversacion == .asistente) { texto in
                contestar(texto)
            }
        }
        .fondoCyclo()
        .navigationTitle(conversacion.contacto)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Menu {
                    Toggle(isOn: asistenteContesta) {
                        Label("Asistente contestando", systemImage: "waveform")
                    }
                    Toggle(isOn: $conversacion.importante) {
                        Label("Importante", systemImage: "star.fill")
                    }
                    Button {
                        conversacion.estadoConversacion = .resuelta
                        conversacion.importante = false
                    } label: {
                        Label("Marcar como resuelta", systemImage: "checkmark.circle")
                    }
                    if let enlace = Marca.enlaceWhatsApp(conversacion.telefono) {
                        Link(destination: enlace) {
                            Label("Abrir en WhatsApp", systemImage: "arrow.up.forward.app")
                        }
                    }
                } label: {
                    Image(systemName: "ellipsis.circle")
                }
                .accessibilityLabel("Opciones del chat")
            }
        }
    }

    // Tarjeta arriba del chat: estado, motivo y acceso a la ficha del prospecto
    private var encabezado: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack(spacing: 8) {
                Etiqueta(texto: conversacion.estadoConversacion.titulo,
                         icono: conversacion.estadoConversacion.icono,
                         color: conversacion.estadoConversacion.color)
                Spacer()
                Text(conversacion.telefono)
                    .font(.footnote.monospacedDigit())
                    .foregroundStyle(.textoSecundario)
            }

            if conversacion.importante && !conversacion.motivo.isEmpty {
                Label(conversacion.motivo, systemImage: "exclamationmark.bubble.fill")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.ambar)
            }

            if let prospecto = conversacion.prospecto {
                NavigationLink(value: prospecto) {
                    HStack(spacing: 12) {
                        AnilloPuntaje(puntaje: prospecto.puntaje, tamano: 40)
                        VStack(alignment: .leading, spacing: 2) {
                            Text("Busca \(Formatos.minuscula(prospecto.interes))")
                                .font(.subheadline.weight(.semibold))
                                .foregroundStyle(.crema)
                                .lineLimit(1)
                            Text("Ver ficha del prospecto")
                                .font(.caption)
                                .foregroundStyle(.cyclo)
                        }
                        Spacer()
                        Image(systemName: "chevron.right")
                            .font(.caption.weight(.bold))
                            .foregroundStyle(.textoTerciario)
                            .accessibilityHidden(true)
                    }
                }
                .buttonStyle(.plain)
            }
        }
        .tarjeta()
        .padding(.bottom, 6)
    }

    // La respuesta del equipo se guarda en el chat y el asistente se pausa con este cliente
    private func contestar(_ texto: String) {
        withAnimation(.snappy) {
            Operaciones.contestarComoEquipo(texto, en: conversacion, pausaHoras: pausaHoras, contexto: contexto)
        }
    }

    // Al llegar un mensaje nuevo baja hasta él (al abrir, ya lo hace defaultScrollAnchor)
    private func bajar(a ultimo: Mensaje?, con lector: ScrollViewProxy) {
        guard let ultimo else { return }
        withAnimation(.snappy) { lector.scrollTo(ultimo.id, anchor: .bottom) }
    }
}

// Barra para contestar como tu equipo. Tiene su propio @State:
// cada tecla solo redibuja esta barra, no todo el chat.
private struct BarraRespuesta: View {
    let pausaHoras: Int
    let avisarPausa: Bool
    let enviar: (String) -> Void

    @State private var respuesta = ""

    var body: some View {
        let vacia = respuesta.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty

        VStack(spacing: 6) {
            if avisarPausa {
                Text("Si contestas tú, tu asistente se pausa \(pausaHoras) h con este cliente")
                    .font(.caption2)
                    .foregroundStyle(.textoSecundario)
                    .multilineTextAlignment(.center)
            }
            HStack(alignment: .bottom, spacing: 10) {
                TextField("Contesta como tu equipo", text: $respuesta,
                          prompt: Text("Contesta como tu equipo…").foregroundStyle(Color.textoTerciario),
                          axis: .vertical)
                    .lineLimit(1...4)
                    .foregroundStyle(.crema)
                    .tint(.cyclo)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(Color.panel, in: RoundedRectangle(cornerRadius: 20, style: .continuous))

                Button {
                    enviar(respuesta)
                    respuesta = ""
                } label: {
                    Image(systemName: "arrow.up")
                        .font(.headline.weight(.bold))
                        .foregroundStyle(.noche)
                        .frame(width: 40, height: 40)
                        .background(Color.cyclo, in: Circle())
                }
                .disabled(vacia)
                .opacity(vacia ? 0.4 : 1)
                .accessibilityLabel("Enviar")
            }
        }
        .padding(.horizontal, 20)
        .padding(.vertical, 8)
        .background(Color.noche)
    }
}

#Preview {
    NavigationStack {
        ConversacionView(conversacion: DatosDePrueba.conversacion)
            .destinosCyclo()
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
