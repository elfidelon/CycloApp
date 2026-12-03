//
//  ElegirPlanView.swift
//  Cyclo
//

import SwiftUI

// Paso 1 del alta: elegir el plan y si empieza con la prueba de 30 días
struct ElegirPlanView: View {
    @Bindable var borrador: BorradorAlta
    let continuar: () -> Void

    // Lo que dicen las notas de Ilimitado, tal cual vienen en el modelo
    private static let detalleIlimitado = Plan.ilimitado.beneficios.joined(separator: ". ") + "."

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                VStack(alignment: .leading, spacing: 8) {
                    PasosAlta(actual: 1)
                    Text("Mes a mes, sin plazo forzoso. Precios más IVA. \(Marca.avisoMeta)")
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                        .fixedSize(horizontal: false, vertical: true)
                }

                ForEach(Plan.contratables) { plan in
                    Button {
                        withAnimation(.snappy) { borrador.plan = plan }
                    } label: {
                        TarjetaPlan(plan: plan, seleccionado: borrador.plan == plan)
                    }
                    .buttonStyle(EfectoPresion())
                }

                filaIlimitado

                Toggle(isOn: $borrador.conPrueba.animation(.snappy)) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("Empezar con la prueba de 30 días")
                            .font(.headline)
                            .foregroundStyle(.crema)
                        Text("\(Formatos.moneda(Marca.precioPrueba)) que se descuentan de la instalación")
                            .font(.footnote)
                            .foregroundStyle(.textoSecundario)
                    }
                }
                .tint(.cyclo)
                .tarjeta()

                resumen

                BotonPrincipal(titulo: "Continuar con \(borrador.plan.nombre)", icono: "arrow.right", accion: continuar)
            }
            .padding(20)
        }
        .fondoCyclo()
        .navigationTitle("Elige tu plan")
        .navigationBarTitleDisplayMode(.large)
    }

    // Ilimitado no se contrata aquí: se cotiza en una cita
    private var filaIlimitado: some View {
        HStack(spacing: 12) {
            Image(systemName: Plan.ilimitado.icono)
                .font(.title3)
                .foregroundStyle(.cyclo)
                .frame(width: 28)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(Plan.ilimitado.nombre)
                    .font(.headline)
                    .foregroundStyle(.crema)
                Text(Self.detalleIlimitado)
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 8)
            Link("Cotizar", destination: Marca.whatsapp)
                .font(.subheadline.weight(.semibold))
                .foregroundStyle(.cyclo)
        }
        .tarjeta()
    }

    // Lo que paga hoy: la prueba de 30 días o solo la instalación, más IVA
    private var resumen: some View {
        let plan = borrador.plan
        let subtotal = borrador.pagoInicial
        return VStack(spacing: 10) {
            if borrador.conPrueba {
                FilaTotal("Prueba de 30 días", monto: Marca.precioPrueba)
            } else {
                FilaTotal("Instalación", monto: plan.instalacion)
            }
            FilaTotal("IVA (16%)", monto: subtotal * Marca.iva)
            Divider().overlay(Color.separador)
            FilaTotal("Pagas hoy", monto: subtotal * (1 + Marca.iva), destacado: true)
            if borrador.conPrueba {
                Text("Si te quedas, pagas la instalación menos la prueba y la mensualidad de \(Formatos.moneda(plan.mensualidad)) + IVA.")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .tarjeta()
    }
}

#Preview {
    NavigationStack {
        ElegirPlanView(borrador: BorradorAlta()) {}
    }
    .preferredColorScheme(.dark)
}
