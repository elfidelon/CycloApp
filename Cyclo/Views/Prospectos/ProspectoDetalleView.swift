//
//  ProspectoDetalleView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Ficha de un prospecto: su puntaje, lo que busca, el resumen de la IA,
// la etapa, notas del equipo y accesos a su chat y su agenda.
struct ProspectoDetalleView: View {
    @Bindable var prospecto: Prospecto
    @Query private var suscripciones: [Suscripcion]

    @State private var mostrarNuevaCita = false
    // Copia local de las notas: se pasa al prospecto al dejar de escribir, no en cada tecla
    @State private var notas: String

    init(prospecto: Prospecto) {
        _prospecto = Bindable(wrappedValue: prospecto)
        _notas = State(initialValue: prospecto.notas)
    }

    private var incluyeAgenda: Bool {
        suscripciones.contains { $0.vigente && $0.tipoPlan.incluyeAgenda }
    }

    var body: some View {
        // Se ordenan una sola vez por redibujo
        let citas = prospecto.citas.sorted { $0.fecha > $1.fecha }

        ScrollView {
            VStack(spacing: 16) {
                encabezado
                resumenIA
                datos
                acciones
                etapaYNotas
                if !citas.isEmpty {
                    seccionCitas(citas)
                }
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
        .fondoCyclo()
        // Sin título, como Contactos: el nombre ya sale grande en el encabezado
        .navigationTitle("")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button {
                    prospecto.favorito.toggle()
                } label: {
                    Image(systemName: prospecto.favorito ? "star.fill" : "star")
                        .foregroundStyle(.ambar)
                }
                .accessibilityLabel(prospecto.favorito ? "Quitar de favoritos" : "Marcar como favorito")
            }
        }
        .sheet(isPresented: $mostrarNuevaCita) {
            NuevaCitaView(prospecto: prospecto)
        }
        .task(id: notas) {
            try? await Task.sleep(for: .milliseconds(600))
            guard !Task.isCancelled else { return }
            guardarNotas()
        }
        .onDisappear(perform: guardarNotas)
    }

    private func guardarNotas() {
        if prospecto.notas != notas {
            prospecto.notas = notas
        }
    }

    // Anillo con el puntaje sobre un degradado suave del color de la temperatura
    private var encabezado: some View {
        ZStack {
            Circle()
                .fill(RadialGradient(colors: [prospecto.temperatura.color.opacity(0.14),
                                              prospecto.temperatura.color.opacity(0)],
                                     center: .center, startRadius: 0, endRadius: 110))
                .frame(width: 220, height: 220)
                .accessibilityHidden(true)

            VStack(spacing: 10) {
                AnilloPuntaje(puntaje: prospecto.puntaje, tamano: 96)
                Text(prospecto.nombre)
                    .font(.title2.bold())
                    .foregroundStyle(.crema)
                    .multilineTextAlignment(.center)
                Etiqueta(texto: prospecto.temperatura.titulo, icono: prospecto.temperatura.icono,
                         color: prospecto.temperatura.color)
            }
        }
        .frame(maxWidth: .infinity)
    }

    private var resumenIA: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label("Resumen de tu asistente", systemImage: "sparkles")
                .font(.footnote.weight(.semibold))
                .foregroundStyle(.cyclo)
            Text(prospecto.resumenIA)
                .font(.callout)
                .foregroundStyle(.crema)
                .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarjeta()
    }

    private var datos: some View {
        VStack(spacing: 14) {
            FilaDato(icono: "magnifyingglass", titulo: "Busca", valor: prospecto.interes)
            FilaDato(icono: "clock.fill", titulo: "Para cuándo", valor: prospecto.paraCuando)
            FilaDato(icono: "phone.fill", titulo: "Teléfono", valor: prospecto.telefono)
            FilaDato(icono: "person.badge.plus", titulo: "Primer mensaje", valor: Formatos.relativa(prospecto.fechaContacto))
            FilaDato(icono: "bolt.fill", titulo: "Última actividad", valor: Formatos.relativa(prospecto.ultimaActividad))
            if let proxima = prospecto.proximaCita {
                FilaDato(icono: "calendar", titulo: "Próxima cita",
                         valor: "\(Formatos.dia(proxima.fecha)) \(Formatos.hora(proxima.fecha))", colorValor: .cyclo)
            }
        }
        .tarjeta()
    }

    private var acciones: some View {
        VStack(spacing: 10) {
            HStack(spacing: 10) {
                if let conversacion = prospecto.conversacion {
                    NavigationLink(value: conversacion) {
                        etiquetaBoton("Ver chat", icono: "bubble.left.and.bubble.right.fill", principal: true)
                    }
                    .buttonStyle(EfectoPresion())
                }
                if let enlace = Marca.enlaceWhatsApp(prospecto.telefono) {
                    Link(destination: enlace) {
                        etiquetaBoton("WhatsApp", icono: "arrow.up.forward.app.fill", principal: false)
                    }
                    .buttonStyle(EfectoPresion())
                }
            }
            if incluyeAgenda {
                BotonPrincipal(titulo: "Agendar cita", icono: "calendar.badge.plus", estilo: .suave, color: .cyclo) {
                    mostrarNuevaCita = true
                }
            }
        }
    }

    // Mismo dibujo que BotonPrincipal (radio 12, SF Pro), para enlaces
    private func etiquetaBoton(_ titulo: String, icono: String, principal: Bool) -> some View {
        Label(titulo, systemImage: icono)
            .font(.body.weight(.semibold))
            .lineLimit(1)
            .minimumScaleFactor(0.8)
            .frame(maxWidth: .infinity)
            .padding(.vertical, 15)
            .foregroundStyle(principal ? Color.noche : Color.cyclo)
            .background(principal ? Color.crema : Color.cyclo.opacity(0.14),
                        in: RoundedRectangle(cornerRadius: 12, style: .continuous))
    }

    private var etapaYNotas: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack {
                Text("Etapa")
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.crema)
                Spacer()
                Picker("Etapa", selection: $prospecto.etapaProspecto) {
                    ForEach(EtapaProspecto.allCases) { etapa in
                        Label(etapa.titulo, systemImage: etapa.icono).tag(etapa)
                    }
                }
                .pickerStyle(.menu)
                .tint(.cyclo)
            }

            Toggle(isOn: $prospecto.favorito) {
                Label("Seguirlo de cerca", systemImage: "star.fill")
                    .font(.subheadline)
                    .foregroundStyle(.crema)
            }

            CampoTexto(etiqueta: "Notas de tu equipo", icono: "note.text",
                       texto: $notas, placeholder: "Lo que tu equipo debe saber de esta persona…",
                       multilinea: true)
        }
        .tarjeta()
    }

    private func seccionCitas(_ citas: [Cita]) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text("Citas")
                .font(.headline)
                .foregroundStyle(.crema)
                .padding(.bottom, 6)
            ForEach(citas) { cita in
                NavigationLink(value: cita) {
                    HStack(spacing: 8) {
                        FilaCita(cita: cita, mostrarDia: true)
                        // Aquí no es List, así que la flecha se dibuja a mano
                        Image(systemName: "chevron.right")
                            .font(.footnote.weight(.semibold))
                            .foregroundStyle(.textoTerciario)
                            .accessibilityHidden(true)
                    }
                    .padding(.vertical, 8)
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .tarjeta()
    }
}

#Preview {
    NavigationStack {
        ProspectoDetalleView(prospecto: DatosDePrueba.prospecto)
            .destinosCyclo()
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
