//
//  CycloApp.swift
//  Cyclo
//
//  Portal para los clientes de Cyclo (León, Gto.): negocios que conectan su
//  WhatsApp Business a un asistente con IA que contesta, agenda y da seguimiento.
//  Aquí el dueño elige su plan, conecta su número y ve todo organizado:
//  prospectos calificados, agenda, mensajes importantes, suscripciones y cobros.
//  Todo se guarda en el teléfono con SwiftData (base de datos local).
//

import SwiftUI
import SwiftData
import UIKit

@main
struct CycloApp: App {
    @State private var navegacion = Navegacion()

    init() {
        let crema = UIColor(Color.crema)
        let panel = UIColor(Color.panel)
        let noche = UIColor(Color.noche)
        let ambar = UIColor(Color.ambar)

        // Títulos de la barra de navegación en crema, con la letra del sistema
        // (sin tamaño fijo, así respetan el tamaño de letra que elija la persona)
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: crema]
        UINavigationBar.appearance().titleTextAttributes = [.foregroundColor: crema]

        // Pickers segmentados discretos: fondo panel, seleccionado crema tenue, texto crema
        let segmentado = UISegmentedControl.appearance()
        segmentado.backgroundColor = panel
        segmentado.selectedSegmentTintColor = crema.withAlphaComponent(0.2)
        segmentado.setTitleTextAttributes([.foregroundColor: crema], for: .normal)
        segmentado.setTitleTextAttributes([.foregroundColor: crema], for: .selected)

        // Barra de pestañas: número en ámbar con texto noche (en lugar del rojo del sistema)
        // y pestañas no seleccionadas en crema tenue (la seleccionada va en teal con .tint).
        // El número solo se respeta en iOS 26 si va dentro de UITabBarAppearance.
        // (En iOS 26 el sistema deja blancas las pestañas no seleccionadas; en iOS 17 y 18 salen crema.)
        let crema50 = crema.withAlphaComponent(0.5)
        func aparienciaPestanas(fondoTransparente: Bool) -> UITabBarAppearance {
            let apariencia = UITabBarAppearance()
            if fondoTransparente {
                apariencia.configureWithTransparentBackground()
            } else {
                apariencia.configureWithDefaultBackground()
            }
            for estilo in [apariencia.stackedLayoutAppearance, apariencia.inlineLayoutAppearance, apariencia.compactInlineLayoutAppearance] {
                estilo.normal.badgeBackgroundColor = ambar
                estilo.normal.badgeTextAttributes = [.foregroundColor: noche]
                estilo.normal.iconColor = crema50
                estilo.normal.titleTextAttributes = [.foregroundColor: crema50]
            }
            return apariencia
        }
        UITabBar.appearance().standardAppearance = aparienciaPestanas(fondoTransparente: false)
        UITabBar.appearance().scrollEdgeAppearance = aparienciaPestanas(fondoTransparente: true)
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environment(navegacion)
                // La marca de Cyclo es de fondo oscuro
                .preferredColorScheme(.dark)
        }
        .modelContainer(for: Esquema.modelos)
    }
}
