//
//  CambiarPlanView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Hoja modal para subir o bajar de plan. El cambio no genera cobro:
// la nueva mensualidad aplica desde el próximo cobro.
struct CambiarPlanView: View {
    let suscripcion: Suscripcion
    @Environment(\.dismiss) private var cerrar
    @Environment(\.modelContext) private var contexto

    @State private var elegido: Plan

    init(suscripcion: Suscripcion) {
        self.suscripcion = suscripcion
        // Propone el siguiente plan hacia arriba
        let actual = suscripcion.tipoPlan
        _elegido = State(initialValue: actual == .basico ? .pro : (actual == .pro ? .max : actual))
    }

    private var actual: Plan { suscripcion.tipoPlan }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    // El cambio es de toda la cuenta, no de un solo número
                    ForEach(Plan.contratables) { plan in
                        Button {
                            withAnimation(.snappy) { elegido = plan }
                        } label: {
                            TarjetaPlan(plan: plan, seleccionado: elegido == plan, esActual: actual == plan)
                        }
                        .buttonStyle(EfectoPresion())
                    }

                    resumen

                    BotonPrincipal(titulo: elegido == actual ? "Ya tienes este plan" : "Cambiar a \(elegido.nombre)",
                                   icono: "checkmark") {
                        Operaciones.cambiarPlan(suscripcion, a: elegido, en: contexto)
                        cerrar()
                    }
                    .disabled(elegido == actual)
                }
                .padding(20)
            }
            .fondoCyclo()
            .navigationTitle("Cambiar plan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cerrar") { cerrar() }
                }
            }
        }
        .tint(.cyclo)
        .presentationDragIndicator(.visible)
    }

    // Mensualidad actual → nueva
    @ViewBuilder
    private var resumen: some View {
        if elegido != actual {
            VStack(alignment: .leading, spacing: 8) {
                LabeledContent {
                    Text("\(Formatos.moneda(actual.mensualidad)) → \(Formatos.moneda(elegido.mensualidad))")
                        .font(.subheadline.weight(.semibold))
                        .monospacedDigit()
                        .foregroundStyle(.crema)
                } label: {
                    Text("Mensualidad")
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                }
                Text("La nueva mensualidad aplica desde tu próximo cobro.")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
            }
            .frame(maxWidth: .infinity, alignment: .leading)
            .tarjeta()
        }
    }
}

#Preview {
    CambiarPlanView(suscripcion: DatosDePrueba.primero(Suscripcion.self))
        .modelContainer(DatosDePrueba.contenedor)
        .preferredColorScheme(.dark)
}
