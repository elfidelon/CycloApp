//
//  SuscripcionDetalleView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Detalle de un número conectado: su plan, uso del mes, conexión, beneficios y cobros
struct SuscripcionDetalleView: View {
    @Bindable var suscripcion: Suscripcion
    @Environment(\.modelContext) private var contexto
    @Query(sort: \Suscripcion.fechaInicio) private var suscripciones: [Suscripcion]

    @State private var mostrarCambioPlan = false
    @State private var confirmarCancelacion = false

    private var plan: Plan { suscripcion.tipoPlan }

    // El plan es de toda la cuenta y lo lleva el número principal
    // (el primero vigente, igual que en AgregarNumeroView)
    private var esPrincipal: Bool {
        (suscripciones.first { $0.vigente } ?? suscripciones.first) === suscripcion
    }

    // El toggle de pausa cambia el estado de la suscripción
    private var enPausa: Binding<Bool> {
        Binding(
            get: { suscripcion.estadoSuscripcion == .pausada },
            set: { pausar in
                if pausar {
                    suscripcion.estadoSuscripcion = .pausada
                } else {
                    // Si era una prueba y no ha pagado la instalación, regresa a prueba
                    let tuvoPrueba = suscripcion.cobros.contains { $0.concepto.hasPrefix("Prueba") }
                    let pagoInstalacion = suscripcion.cobros.contains { $0.pagado && $0.concepto.hasPrefix("Instalación") }
                    suscripcion.estadoSuscripcion = (tuvoPrueba && !pagoInstalacion) ? .prueba : .activa
                }
                Operaciones.registrar(.ajuste, "\(pausar ? "asistente en pausa" : "asistente activo") · \(suscripcion.numero)", en: contexto)
            }
        )
    }

    var body: some View {
        // Se calcula una sola vez por redibujo
        let cobros = suscripcion.cobrosOrdenados
        let instalacionPendiente = cobros.contains { !$0.pagado && $0.concepto.hasPrefix("Instalación") }
        let principal = esPrincipal
        // Las personas de todos los números se suman contra el límite del plan
        let personasCuenta = suscripciones.filter(\.vigente).reduce(0) { $0 + $1.personasEsteMes }

        List {
            seccionPlan(principal: principal)

            if suscripcion.estadoSuscripcion == .prueba {
                seccionPrueba(instalacionPendiente: instalacionPendiente)
            }

            if principal && suscripcion.vigente {
                Section {
                    MedidorUso(usado: personasCuenta, limite: plan.limitePersonas)
                        .filaCyclo()
                } header: {
                    EncabezadoSeccion("Uso de este mes")
                } footer: {
                    pie(Marca.avisoMeta)
                }
            }

            seccionNumero(principal: principal)

            Section {
                ForEach(plan.beneficios, id: \.self) { beneficio in
                    Label {
                        Text(beneficio)
                            .foregroundStyle(.crema)
                    } icon: {
                        Image(systemName: "checkmark")
                            .foregroundStyle(.cyclo)
                            .accessibilityHidden(true)
                    }
                    .font(.subheadline)
                }
                .filaCyclo()
            } header: {
                EncabezadoSeccion("Incluye")
            }

            if !cobros.isEmpty {
                Section {
                    ForEach(cobros) { cobro in
                        NavigationLink(value: cobro) {
                            FilaCobro(cobro: cobro)
                        }
                    }
                    .filaCyclo()
                } header: {
                    EncabezadoSeccion("Cobros de este número")
                }
            }

            if suscripcion.vigente {
                Section {
                    // Texto ámbar, sin role: .destructive (el rojo del sistema queda solo en la alerta)
                    Button {
                        confirmarCancelacion = true
                    } label: {
                        Text("Cancelar suscripción")
                            .foregroundStyle(.ambar)
                    }
                    .filaCyclo()
                }
            }
        }
        .listStyle(.insetGrouped)
        .fondoCyclo()
        .navigationTitle("Plan \(plan.nombre)")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $mostrarCambioPlan) {
            CambiarPlanView(suscripcion: suscripcion)
        }
        .alert("¿Cancelar el plan de \(suscripcion.numero)?", isPresented: $confirmarCancelacion) {
            Button("Cancelar suscripción", role: .destructive) {
                suscripcion.estadoSuscripcion = .cancelada
                Operaciones.registrar(.ajuste, "suscripción cancelada · \(suscripcion.numero)", en: contexto)
            }
            Button("No", role: .cancel) {}
        } message: {
            Text("Tu asistente deja de contestar en este número. Tus datos son tuyos.")
        }
    }

    // Estado, plan, lema, precio y el botón para cambiarlo.
    // Un número extra va con el plan de la cuenta: no muestra mensualidad ni cambio de plan propios.
    private func seccionPlan(principal: Bool) -> some View {
        Section {
            VStack(alignment: .leading, spacing: 10) {
                Etiqueta(texto: suscripcion.estadoSuscripcion.titulo,
                         icono: suscripcion.estadoSuscripcion.icono,
                         color: suscripcion.estadoSuscripcion.color)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Plan \(plan.nombre)")
                        .font(.title.bold())
                        .foregroundStyle(.crema)
                    Text(plan.lema)
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                }
                if principal && plan.mensualidad > 0 {
                    HStack(alignment: .firstTextBaseline, spacing: 4) {
                        Text(Formatos.moneda(plan.mensualidad))
                            .font(.cifra(.title2, peso: .bold))
                            .monospacedDigit()
                            .foregroundStyle(.crema)
                        Text("/ mes + IVA")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
            }
            .padding(.vertical, 6)
            .filaCyclo()

            if principal && suscripcion.vigente {
                Button {
                    mostrarCambioPlan = true
                } label: {
                    Label("Cambiar plan", systemImage: "arrow.up.arrow.down")
                        .foregroundStyle(.cyclo)
                }
                .filaCyclo()
            }
        }
    }

    // Días que le quedan a la prueba y el pago para quedarse
    private func seccionPrueba(instalacionPendiente: Bool) -> some View {
        Section {
            let dias = suscripcion.diasDePrueba
            Label(dias == 1 ? "Te queda 1 día de prueba" : "Te quedan \(dias) días de prueba", systemImage: "hourglass")
                .foregroundStyle(.ambar)
                .filaCyclo()
            // Si ya hay una instalación por pagar, el botón se oculta: el cobro aparece abajo
            if !instalacionPendiente {
                Button {
                    Operaciones.pagarInstalacionDePrueba(suscripcion, en: contexto)
                } label: {
                    Label("Quedarme con Cyclo", systemImage: "checkmark")
                        .foregroundStyle(.cyclo)
                }
                .filaCyclo()
            }
        } footer: {
            pie("Para quedarte, pagas la instalación menos los \(Formatos.moneda(Marca.precioPrueba)) de la prueba: \(Formatos.moneda(max(0, plan.instalacion - Marca.precioPrueba))) + IVA.")
        }
    }

    // Datos del número de WhatsApp y la pausa del asistente.
    // El próximo cobro es de la cuenta: solo sale en el número principal.
    private func seccionNumero(principal: Bool) -> some View {
        Section {
            FilaDato(icono: "phone.fill", titulo: "Número", valor: suscripcion.numero)
                .monospacedDigit()
                .filaCyclo()
            FilaDato(icono: "person.text.rectangle.fill", titulo: "Nombre visible", valor: suscripcion.nombreVisible)
                .filaCyclo()
            FilaDato(icono: suscripcion.tipoConexion.icono, titulo: "Conexión", valor: suscripcion.tipoConexion.corto)
                .filaCyclo()
            FilaDato(icono: "calendar", titulo: "Conectado", valor: Formatos.fechaCorta(suscripcion.fechaInicio))
                .filaCyclo()
            if principal {
                FilaDato(icono: "creditcard.fill", titulo: "Próximo cobro", valor: Formatos.fechaCorta(suscripcion.proximoCobro))
                    .filaCyclo()
            }
            if suscripcion.vigente {
                Toggle(isOn: enPausa.animation(.snappy)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Pausar asistente en este número")
                            .foregroundStyle(.crema)
                        Text("Los mensajes los contesta tu equipo")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
                .tint(.cyclo)
                .filaCyclo()
            }
        } header: {
            EncabezadoSeccion("Tu WhatsApp")
        }
    }

    private func pie(_ texto: String) -> some View {
        Text(texto)
            .font(.footnote)
            .foregroundStyle(.textoSecundario)
    }
}

#Preview {
    NavigationStack {
        SuscripcionDetalleView(suscripcion: DatosDePrueba.primero(Suscripcion.self))
            .destinosCyclo()
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
