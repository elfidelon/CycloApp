//
//  Indicadores.swift
//  Cyclo
//

import SwiftUI

// Anillo con el puntaje que la IA le dio al prospecto (0 a 100)
struct AnilloPuntaje: View {
    let puntaje: Int
    var tamano: CGFloat = 48

    private var color: Color { Temperatura(puntaje: puntaje).color }
    private var grosor: CGFloat { max(3, tamano * 0.08) }

    var body: some View {
        ZStack {
            Circle()
                .stroke(Color.separador, lineWidth: grosor)
            Circle()
                .trim(from: 0, to: CGFloat(puntaje) / 100)
                .stroke(color, style: StrokeStyle(lineWidth: grosor, lineCap: .round))
                .rotationEffect(.degrees(-90))
            Text("\(puntaje)")
                .font(.cifra(tamano: tamano * 0.32, peso: .bold))
                .monospacedDigit()
                .foregroundStyle(.crema)
                .contentTransition(.numericText())
        }
        .frame(width: tamano, height: tamano)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Puntaje \(puntaje) de 100")
    }
}

// Uso del mes: personas atendidas contra el límite del plan (Gauge nativo)
struct MedidorUso: View {
    let usado: Int
    let limite: Int              // 0 = sin límite

    private var fraccion: Double {
        guard limite > 0 else { return 0 }
        return min(1, Double(usado) / Double(limite))
    }

    private var valor: String {
        limite > 0
            ? "\(Formatos.numero(usado)) de \(Formatos.numero(limite))"
            : "\(Formatos.numero(usado)) · sin límite"
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            LabeledContent {
                Text(valor)
                    .monospacedDigit()
                    .foregroundStyle(Color.textoSecundario)
            } label: {
                Text("Personas atendidas")
                    .foregroundStyle(.crema)
            }
            if limite > 0 {
                // Sin etiqueta visible: el texto ya va arriba (labelsHidden no la oculta en este estilo)
                Gauge(value: fraccion) {
                    EmptyView()
                }
                .gaugeStyle(.linearCapacity)
                .tint(fraccion >= 0.85 ? Color.ambar : Color.cyclo)
                .accessibilityLabel("Personas atendidas")
                .accessibilityValue(valor)
            }
        }
    }
}

#Preview {
    VStack(spacing: 24) {
        HStack(spacing: 20) {
            AnilloPuntaje(puntaje: 94, tamano: 64)
            AnilloPuntaje(puntaje: 62)
            AnilloPuntaje(puntaje: 21)
        }
        MedidorUso(usado: 216, limite: 600)
        MedidorUso(usado: 540, limite: 600)
        MedidorUso(usado: 38, limite: 0)
    }
    .padding()
    .fondoCyclo()
}
