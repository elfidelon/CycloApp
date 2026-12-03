//
//  AgregarNumeroView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Hoja modal para conectar otro número (por ejemplo, una sucursal).
// Va con el plan de la cuenta y solo se cobra su instalación.
struct AgregarNumeroView: View {
    @Environment(\.dismiss) private var cerrar
    @Environment(\.modelContext) private var contexto
    @Query private var cuentas: [Cuenta]
    @Query(sort: \Suscripcion.fechaInicio) private var suscripciones: [Suscripcion]

    @State private var conexion: Conexion = .nuevo
    @State private var numero = ""
    @State private var nombreVisible = ""
    @State private var intento = false

    private var digitos: String { numero.filter(\.isNumber) }

    // El plan de la cuenta: el del primer número vigente
    private var planCuenta: Plan {
        (suscripciones.first { $0.vigente } ?? suscripciones.first)?.tipoPlan ?? .pro
    }

    var body: some View {
        let plan = planCuenta
        let instalacion = Marca.instalacionNumeroExtra

        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    SelectorConexion(conexion: $conexion)

                    CampoTexto(etiqueta: "Número de WhatsApp", icono: "phone.fill", texto: $numero,
                               placeholder: "477 000 0000", teclado: .phonePad,
                               error: intento && digitos.count != 10 ? "Escribe los 10 dígitos del número" : nil)

                    CampoTexto(etiqueta: "Nombre visible", icono: "person.text.rectangle.fill",
                               texto: $nombreVisible, placeholder: "\(cuentas.first?.nombreNegocio ?? "") Centro")

                    VStack(alignment: .leading, spacing: 10) {
                        FilaTotal("Instalación del número", monto: instalacion)
                        FilaTotal("IVA (16%)", monto: instalacion * Marca.iva)
                        Divider().overlay(Color.separador)
                        FilaTotal("Total", monto: instalacion * (1 + Marca.iva), destacado: true)
                    }
                    .tarjeta()

                    Text("Va con el plan \(plan.nombre) de tu cuenta.")
                        .font(.footnote)
                        .foregroundStyle(.textoSecundario)

                    BotonPrincipal(titulo: "Conectar número", icono: "link") {
                        guardar(plan: plan)
                    }
                }
                .padding(20)
            }
            .scrollDismissesKeyboard(.interactively)
            .fondoCyclo()
            .navigationTitle("Otro número")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancelar") { cerrar() }
                }
            }
        }
        .tint(.cyclo)
        .presentationDragIndicator(.visible)
    }

    private func guardar(plan: Plan) {
        intento = true
        guard digitos.count == 10 else { return }
        let nombre = nombreVisible.trimmingCharacters(in: .whitespaces)
        // agregarNumero ya guarda en la base
        Operaciones.agregarNumero(
            Formatos.telefono(digitos),
            nombreVisible: nombre.isEmpty ? (cuentas.first?.nombreNegocio ?? "") : nombre,
            conexion: conexion,
            plan: plan,
            en: contexto
        )
        cerrar()
    }
}

#Preview {
    AgregarNumeroView()
        .modelContainer(DatosDePrueba.contenedor)
        .preferredColorScheme(.dark)
}
