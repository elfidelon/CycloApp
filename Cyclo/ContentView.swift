//
//  ContentView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Si todavía no hay cuenta, se muestra el alta. Si ya hay, el portal.
struct ContentView: View {
    @Query private var cuentas: [Cuenta]

    var body: some View {
        ZStack {
            if cuentas.isEmpty {
                AltaView()
                    .transition(.opacity)
            } else {
                PortalView()
                    .transition(.opacity)
            }
        }
        .animation(.smooth(duration: 0.25), value: cuentas.isEmpty)
    }
}

// Las 5 secciones del portal. Cada pestaña tiene su propio NavigationStack.
struct PortalView: View {
    @Environment(Navegacion.self) private var navegacion

    // Solo los chats con mensajes sin leer (para el número de la pestaña Mensajes)
    @Query(filter: #Predicate<Conversacion> { $0.noLeidos > 0 })
    private var conNoLeidos: [Conversacion]

    private var sinLeer: Int {
        conNoLeidos.reduce(0) { $0 + $1.noLeidos }
    }

    var body: some View {
        @Bindable var navegacion = navegacion

        TabView(selection: $navegacion.pestana) {
            InicioView()
                .tabItem { Label("Inicio", systemImage: "square.grid.2x2.fill") }
                .tag(Pestana.inicio)

            ProspectosView()
                .tabItem { Label("Prospectos", systemImage: "person.crop.circle.badge.checkmark") }
                .tag(Pestana.prospectos)

            AgendaView()
                .tabItem { Label("Agenda", systemImage: "calendar") }
                .tag(Pestana.agenda)

            MensajesView()
                .tabItem { Label("Mensajes", systemImage: "bubble.left.and.bubble.right.fill") }
                .badge(sinLeer)
                .tag(Pestana.mensajes)

            CuentaView()
                .tabItem { Label("Mi cuenta", systemImage: "person.crop.circle") }
                .tag(Pestana.cuenta)
        }
        .tint(.cyclo)
    }
}

#Preview("Portal") {
    ContentView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Navegacion())
        .preferredColorScheme(.dark)
}
