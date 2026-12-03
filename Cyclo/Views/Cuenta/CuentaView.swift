//
//  CuentaView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// El negocio, sus números con su plan (suscripciones), sus cobros y los ajustes
struct CuentaView: View {
    @Environment(\.modelContext) private var contexto
    @Environment(Navegacion.self) private var navegacion
    @Query private var cuentas: [Cuenta]
    @Query(sort: \Suscripcion.fechaInicio) private var suscripciones: [Suscripcion]
    @Query(sort: \Cobro.fecha, order: .reverse) private var cobros: [Cobro]

    @State private var mostrarAgregarNumero = false
    @State private var confirmarSalida = false

    var body: some View {
        // Se calcula una sola vez por redibujo
        let cuenta = cuentas.first
        let pendientes = cobros.filter { !$0.pagado }
        let totalPendiente = pendientes.reduce(0) { $0 + $1.total }
        // El límite es del plan de la cuenta: las personas de todos los números se suman
        // y el medidor va solo en el número principal (el primero vigente)
        let vigentes = suscripciones.filter(\.vigente)
        let principal = vigentes.first
        let personasCuenta = vigentes.reduce(0) { $0 + $1.personasEsteMes }

        NavigationStack {
            List {
                if let cuenta {
                    Section {
                        encabezado(cuenta)
                            .filaCyclo()
                    }
                }

                Section {
                    ForEach(suscripciones) { suscripcion in
                        NavigationLink(value: suscripcion) {
                            FilaSuscripcion(suscripcion: suscripcion,
                                            personasCuenta: suscripcion === principal ? personasCuenta : nil)
                        }
                    }
                    .filaCyclo()
                    Button {
                        mostrarAgregarNumero = true
                    } label: {
                        Label("Conectar otro número", systemImage: "plus.circle.fill")
                            .foregroundStyle(.cyclo)
                    }
                    .filaCyclo()
                } header: {
                    EncabezadoSeccion("Tus números y planes")
                } footer: {
                    pie("Útil para otra sucursal. Cada número extra paga \(Formatos.moneda(Marca.instalacionNumeroExtra)) de instalación + IVA.")
                }

                Section {
                    // Con un solo pendiente el resumen repetiría el monto de su fila
                    if pendientes.count >= 2 {
                        LabeledContent {
                            Text(Formatos.monedaExacta(totalPendiente))
                                .monospacedDigit()
                                .foregroundStyle(.crema)
                        } label: {
                            Label("Por pagar", systemImage: "clock.fill")
                                .foregroundStyle(.ambar)
                        }
                        .filaCyclo()
                    }
                    ForEach(cobros) { cobro in
                        NavigationLink(value: cobro) {
                            FilaCobro(cobro: cobro)
                        }
                    }
                    .filaCyclo()
                } header: {
                    EncabezadoSeccion("Cobros")
                } footer: {
                    pie("IVA incluido. \(Marca.avisoMeta)")
                }

                Section {
                    if let cuenta {
                        NavigationLink {
                            AjustesAsistenteView(cuenta: cuenta)
                        } label: {
                            Label("Cómo trabaja tu asistente", systemImage: "slider.horizontal.3")
                                .foregroundStyle(.crema)
                        }
                        .filaCyclo()
                    }
                    NavigationLink {
                        BitacoraView()
                    } label: {
                        Label("Lo que hizo tu asistente", systemImage: "text.alignleft")
                            .foregroundStyle(.crema)
                    }
                    .filaCyclo()
                } header: {
                    EncabezadoSeccion("Tu asistente")
                }

                Section {
                    Link(destination: Marca.whatsapp) {
                        Label("Escribir a Cyclo por WhatsApp", systemImage: "bubble.left.fill")
                            .foregroundStyle(.cyclo)
                    }
                    .filaCyclo()
                    Link(destination: Marca.web) {
                        Label("cycloai.mx", systemImage: "globe")
                            .foregroundStyle(.cyclo)
                    }
                    .filaCyclo()
                    Link(destination: Marca.avisoPrivacidad) {
                        Label("Aviso de privacidad", systemImage: "hand.raised.fill")
                            .foregroundStyle(.cyclo)
                    }
                    .filaCyclo()
                    // Sin role: .destructive para que no salga el rojo del sistema
                    Button {
                        confirmarSalida = true
                    } label: {
                        Label("Cerrar sesión y borrar datos", systemImage: "rectangle.portrait.and.arrow.right")
                            .foregroundStyle(.ambar)
                    }
                    .filaCyclo()
                } header: {
                    EncabezadoSeccion("Ayuda")
                } footer: {
                    Text("\(Marca.nombre) · \(Marca.ciudad) · \(Marca.telefono)")
                        .font(.footnote)
                        .monospacedDigit()
                        .foregroundStyle(.textoSecundario)
                        .frame(maxWidth: .infinity)
                        .padding(.top, 8)
                }
            }
            .listStyle(.insetGrouped)
            .fondoCyclo()
            .navigationTitle("Mi cuenta")
            .sheet(isPresented: $mostrarAgregarNumero) {
                AgregarNumeroView()
            }
            .alert("¿Cerrar sesión?", isPresented: $confirmarSalida) {
                Button("Cerrar sesión y borrar", role: .destructive) {
                    // Para que el portal abra en Inicio después de un alta nueva
                    navegacion.pestana = .inicio
                    Operaciones.borrarTodo(en: contexto)
                }
                Button("Cancelar", role: .cancel) {}
            } message: {
                Text("Se borran todos los datos de este teléfono y regresas a la bienvenida.")
            }
            .destinosCyclo()
        }
    }

    // Negocio, giro, dueño y fecha de alta (como el Apple ID en Ajustes)
    private func encabezado(_ cuenta: Cuenta) -> some View {
        HStack(spacing: 14) {
            ZStack {
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .fill(Color.separador)
                Image(systemName: cuenta.tipoGiro.icono)
                    .font(.title2)
                    .foregroundStyle(.cyclo)
            }
            .frame(width: 56, height: 56)
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 3) {
                Text(cuenta.nombreNegocio)
                    .font(.title3.bold())
                    .foregroundStyle(.crema)
                Text("\(cuenta.tipoGiro.nombre) · \(cuenta.ciudad)")
                    .font(.subheadline)
                    .foregroundStyle(.textoSecundario)
                Text("\(cuenta.dueno) · \(cuenta.correo)")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
                    .lineLimit(1)
                Text("Cliente desde el \(Formatos.fechaCorta(cuenta.fechaRegistro))")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
            }
        }
        .padding(.vertical, 4)
        .accessibilityElement(children: .combine)
    }

    private func pie(_ texto: String) -> some View {
        Text(texto)
            .font(.footnote)
            .foregroundStyle(.textoSecundario)
    }
}

// Renglón de una suscripción: plan, número, estado y uso
struct FilaSuscripcion: View {
    let suscripcion: Suscripcion
    // Personas de toda la cuenta; solo lo recibe el número principal
    var personasCuenta: Int? = nil

    var body: some View {
        let estado = suscripcion.estadoSuscripcion

        VStack(alignment: .leading, spacing: 10) {
            HStack(alignment: .firstTextBaseline) {
                VStack(alignment: .leading, spacing: 2) {
                    Text("Plan \(suscripcion.tipoPlan.nombre)")
                        .font(.headline)
                        .foregroundStyle(.crema)
                    Text(suscripcion.numero)
                        .font(.subheadline)
                        .monospacedDigit()
                        .foregroundStyle(.textoSecundario)
                }
                Spacer()
                Text(estado.titulo)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(estado.color)
            }
            if suscripcion.vigente, let personasCuenta {
                MedidorUso(usado: personasCuenta, limite: suscripcion.tipoPlan.limitePersonas)
                    .font(.subheadline)
            }
        }
        .padding(.vertical, 4)
    }
}

// Renglón de un cobro: concepto, folio, fecha, total y estado
struct FilaCobro: View {
    let cobro: Cobro

    var body: some View {
        let estado = cobro.estado

        HStack(spacing: 12) {
            Image(systemName: estado.icono)
                .font(.title3)
                .foregroundStyle(estado.color)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(cobro.concepto)
                    .font(.subheadline.weight(.semibold))
                    .foregroundStyle(.crema)
                    .lineLimit(2)
                Text("\(Formatos.folio(cobro.folio)) · \(Formatos.fechaCorta(cobro.fecha))")
                    .font(.footnote)
                    .monospacedDigit()
                    .foregroundStyle(.textoSecundario)
            }
            Spacer(minLength: 8)
            VStack(alignment: .trailing, spacing: 2) {
                Text(Formatos.monedaExacta(cobro.total))
                    .font(.subheadline.weight(.semibold))
                    .monospacedDigit()
                    .foregroundStyle(.crema)
                Text(estado.titulo)
                    .font(.caption.weight(.semibold))
                    .foregroundStyle(estado.color)
            }
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    CuentaView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Navegacion())
        .preferredColorScheme(.dark)
}
