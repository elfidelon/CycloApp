//
//  Filas.swift
//  Cyclo
//

import SwiftUI

// Encabezado de una sección de List: sin mayúsculas forzadas, en texto secundario
struct EncabezadoSeccion: View {
    let texto: String

    init(_ texto: String) {
        self.texto = texto
    }

    var body: some View {
        Text(texto)
            .font(.footnote)
            .foregroundStyle(Color.textoSecundario)
            .textCase(nil)
    }
}

// Renglón "ícono · título ........ valor"
struct FilaDato: View {
    let icono: String
    let titulo: String
    let valor: String
    var colorValor: Color = .crema

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: icono)
                .foregroundStyle(Color.textoTerciario)
                .frame(width: 22)
                .accessibilityHidden(true)
            Text(titulo)
                .foregroundStyle(Color.textoSecundario)
            Spacer(minLength: 12)
            Text(valor)
                .foregroundStyle(colorValor)
                .multilineTextAlignment(.trailing)
        }
        .font(.subheadline)
        .accessibilityElement(children: .combine)
    }
}

// Renglón de dinero: "IVA ........ $1,759.84"
struct FilaTotal: View {
    let titulo: String
    let monto: Double
    var destacado = false

    init(_ titulo: String, monto: Double, destacado: Bool = false) {
        self.titulo = titulo
        self.monto = monto
        self.destacado = destacado
    }

    var body: some View {
        HStack {
            Text(titulo)
                .foregroundStyle(destacado ? Color.crema : Color.textoSecundario)
            Spacer()
            Text(Formatos.monedaExacta(monto))
                .monospacedDigit()
                .foregroundStyle(.crema)
        }
        .font(destacado ? .cifra(.title3, peso: .semibold) : .subheadline)
        .accessibilityElement(children: .combine)
    }
}

// Línea de la bitácora del asistente, en letra de máquina
struct FilaEvento: View {
    let evento: EventoIA

    // Columnas de ancho fijo (crecen con Dynamic Type) para que todas las filas
    // queden alineadas: la hora cabe completa hasta "10:05 p.m."
    @ScaledMetric(relativeTo: .caption2) private var anchoHora: CGFloat = 72
    @ScaledMetric(relativeTo: .caption) private var anchoIcono: CGFloat = 22

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Text(Formatos.hora(evento.fecha))
                .font(.maquina(.caption2))
                .monospacedDigit()
                .foregroundStyle(Color.textoSecundario)
                .lineLimit(1)
                .frame(width: anchoHora, alignment: .leading)
            Image(systemName: evento.tipoEvento.icono)
                .font(.caption)
                .foregroundStyle(evento.tipoEvento.color)
                .frame(width: anchoIcono)
                .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: 2) {
                Text(evento.tipoEvento.verbo)
                    .font(.maquina(.caption, peso: .semibold))
                    .foregroundStyle(evento.tipoEvento.color)
                Text(evento.detalle)
                    .font(.maquina(.caption))
                    .foregroundStyle(.crema)
                    .fixedSize(horizontal: false, vertical: true)
            }
            Spacer(minLength: 0)
        }
        .accessibilityElement(children: .combine)
    }
}

// Pantalla vacía con ícono, mensaje y botón opcional (ContentUnavailableView de iOS 17)
struct EstadoVacio: View {
    let icono: String
    let titulo: String
    let mensaje: String
    var textoBoton: String? = nil
    var accion: (() -> Void)? = nil

    var body: some View {
        ContentUnavailableView {
            Label {
                Text(titulo)
                    .foregroundStyle(.crema)
            } icon: {
                Image(systemName: icono)
                    .foregroundStyle(Color.textoSecundario)
            }
        } description: {
            Text(mensaje)
                .foregroundStyle(Color.textoSecundario)
        } actions: {
            if let textoBoton, let accion {
                Button(textoBoton, action: accion)
                    .tint(.cyclo)
            }
        }
    }
}

#Preview {
    VStack(spacing: 18) {
        EncabezadoSeccion("Tu WhatsApp")
        FilaDato(icono: "phone.fill", titulo: "Teléfono", valor: "477 000 0001")
        FilaTotal("Subtotal", monto: 10_999)
        FilaTotal("Total", monto: 12_758.84, destacado: true)
        FilaEvento(evento: EventoIA(tipo: .agendo, detalle: "Limpieza dental · Mariana López · 3 dic 5:00 p.m."))
        EstadoVacio(icono: "calendar", titulo: "Sin citas", mensaje: "Cuando tu asistente agende, aparecen aquí.")
    }
    .padding()
    .fondoCyclo()
}
