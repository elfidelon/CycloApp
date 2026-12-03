//
//  Tarjetas.swift
//  Cyclo
//

import SwiftUI

// Tarjeta (CardView) de un plan, para elegirlo en el alta o al cambiar de plan.
// Sin borde: la selección se marca con la palomita.
struct TarjetaPlan: View {
    let plan: Plan
    var seleccionado = false
    var esActual = false

    // Ilimitado no tiene precio publicado: se cotiza en una cita
    private var enCita: Bool { plan.mensualidad == 0 }

    // Ancho fijo del ícono (crece con Dynamic Type) para que el de Max, que es
    // más ancho, quede centrado igual que los demás
    @ScaledMetric(relativeTo: .title3) private var anchoIcono: CGFloat = 36

    var body: some View {
        VStack(alignment: .leading, spacing: 14) {
            HStack(alignment: .top, spacing: 12) {
                Image(systemName: plan.icono)
                    .font(.title3)
                    .foregroundStyle(.cyclo)
                    .frame(width: anchoIcono, alignment: .center)
                    .padding(.top, 2)
                    .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 3) {
                    HStack(spacing: 6) {
                        Text(plan.nombre)
                            .font(.texto(.title3, peso: .bold))
                            .foregroundStyle(.crema)
                        if esActual {
                            Etiqueta(texto: "Tu plan", color: .cyclo)
                        } else if plan.recomendado {
                            Etiqueta(texto: "Recomendado", icono: "star.fill", color: .cyclo)
                        }
                    }
                    Text(plan.lema)
                        .font(.subheadline)
                        .foregroundStyle(Color.textoSecundario)
                }

                Spacer(minLength: 0)

                Image(systemName: seleccionado ? "checkmark.circle.fill" : "circle")
                    .font(.title2)
                    .foregroundStyle(seleccionado ? Color.cyclo : Color.textoTerciario)
                    .accessibilityHidden(true)
            }

            // En una línea si cabe; con letra grande, las personas bajan a otra línea
            ViewThatFits(in: .horizontal) {
                HStack(alignment: .firstTextBaseline, spacing: 4) {
                    precio
                    Spacer(minLength: 6)
                    personas
                }
                VStack(alignment: .leading, spacing: 4) {
                    HStack(alignment: .firstTextBaseline, spacing: 4) { precio }
                    personas
                }
            }

            if seleccionado {
                VStack(alignment: .leading, spacing: 8) {
                    ForEach(plan.beneficios, id: \.self) { beneficio in
                        HStack(alignment: .top, spacing: 8) {
                            Image(systemName: "checkmark")
                                .font(.caption.weight(.bold))
                                .foregroundStyle(.cyclo)
                                .padding(.top, 3)
                                .accessibilityHidden(true)
                            Text(beneficio)
                                .font(.subheadline)
                                .foregroundStyle(.crema)
                        }
                    }
                }
                if !enCita {
                    Text("Instalación: \(Formatos.moneda(plan.instalacion)) + IVA")
                        .font(.footnote)
                        .monospacedDigit()
                        .foregroundStyle(Color.textoSecundario)
                }
            }
        }
        .multilineTextAlignment(.leading)
        .tarjeta()
        .contentShape(Rectangle())
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(seleccionado ? .isSelected : [])
    }

    // Mensualidad, o "En cita" en Ilimitado
    @ViewBuilder
    private var precio: some View {
        if enCita {
            Text("En cita")
                .font(.cifra(.title2, peso: .bold))
                .foregroundStyle(.crema)
        } else {
            Text(Formatos.moneda(plan.mensualidad))
                .font(.cifra(.title2, peso: .bold))
                .monospacedDigit()
                .foregroundStyle(.crema)
            Text("/ mes + IVA")
                .font(.footnote)
                .foregroundStyle(Color.textoSecundario)
                .lineLimit(1)
        }
    }

    private var personas: some View {
        Text(plan.limitePersonas > 0 ? "\(Formatos.numero(plan.limitePersonas)) personas/mes" : "Sin límite")
            .font(.footnote)
            .monospacedDigit()
            .foregroundStyle(Color.textoSecundario)
            .lineLimit(1)
            .minimumScaleFactor(0.75)
    }
}

// Indicador de los pasos del alta: "Paso 2 de 3"
struct PasosAlta: View {
    let actual: Int
    var total = 3

    var body: some View {
        HStack(spacing: 10) {
            HStack(spacing: 4) {
                ForEach(1...total, id: \.self) { paso in
                    Capsule()
                        .fill(paso <= actual ? Color.cyclo : Color.crema.opacity(0.15))
                        .frame(width: paso == actual ? 28 : 14, height: 6)
                }
            }
            .accessibilityHidden(true)
            Text("Paso \(actual) de \(total)")
                .font(.footnote)
                .monospacedDigit()
                .foregroundStyle(Color.textoSecundario)
        }
    }
}

#Preview {
    ScrollView {
        VStack(spacing: 14) {
            PasosAlta(actual: 2)
            TarjetaPlan(plan: .pro, seleccionado: true)
            TarjetaPlan(plan: .basico)
            TarjetaPlan(plan: .ilimitado, seleccionado: true)
        }
        .padding()
    }
    .fondoCyclo()
}
