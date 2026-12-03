//
//  CobroDetalleView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Detalle de un cobro de Cyclo, con su desglose de IVA y el botón para pagarlo
struct CobroDetalleView: View {
    let cobro: Cobro
    @State private var mostrarPago = false

    var body: some View {
        let estado = cobro.estado

        ScrollView {
            VStack(spacing: 16) {
                encabezado(estado)

                VStack(spacing: 14) {
                    FilaDato(icono: "number", titulo: "Folio", valor: Formatos.folio(cobro.folio))
                    FilaDato(icono: "calendar", titulo: "Fecha", valor: Formatos.fechaCorta(cobro.fecha))
                    FilaDato(icono: "clock.fill", titulo: "Vence", valor: Formatos.fechaCorta(cobro.vencimiento),
                             colorValor: estado == .vencido ? .ambar : .crema)
                    if let suscripcion = cobro.suscripcion {
                        FilaDato(icono: "phone.fill", titulo: "Número", valor: suscripcion.numero)
                    }
                    if cobro.pagado, let fechaPago = cobro.fechaPago {
                        FilaDato(icono: "checkmark.seal.fill", titulo: "Pagado",
                                 valor: "\(Formatos.fechaCorta(fechaPago)) · \(cobro.metodoPago?.titulo ?? MetodoPago.transferencia.titulo)",
                                 colorValor: .cyclo)
                    }
                }
                .monospacedDigit()
                .tarjeta()

                VStack(spacing: 10) {
                    FilaTotal("Subtotal", monto: cobro.subtotal)
                    FilaTotal("IVA (16%)", monto: cobro.iva)
                    Divider().overlay(Color.separador)
                    FilaTotal("Total", monto: cobro.total, destacado: true)
                }
                .tarjeta()

                if !cobro.pagado {
                    BotonPrincipal(titulo: "Pagar por transferencia", icono: MetodoPago.transferencia.icono) {
                        mostrarPago = true
                    }
                }
            }
            .padding(20)
        }
        .fondoCyclo()
        .navigationTitle(Formatos.folio(cobro.folio))
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $mostrarPago) {
            PagarCobroView(cobro: cobro)
        }
    }

    // Estado, total con IVA y concepto
    private func encabezado(_ estado: EstadoCobro) -> some View {
        VStack(spacing: 8) {
            Image(systemName: estado.icono)
                .font(.largeTitle)
                .foregroundStyle(estado.color)
                .accessibilityHidden(true)
            Text(Formatos.monedaExacta(cobro.total))
                .font(.cifra(.largeTitle, peso: .bold))
                .monospacedDigit()
                .foregroundStyle(.crema)
                .contentTransition(.numericText())
            Text(cobro.concepto)
                .font(.subheadline)
                .foregroundStyle(.textoSecundario)
                .multilineTextAlignment(.center)
            Etiqueta(texto: estado.titulo, icono: estado.icono, color: estado.color)
        }
        .frame(maxWidth: .infinity)
        .tarjeta(relleno: 20)
    }
}

#Preview {
    NavigationStack {
        CobroDetalleView(cobro: DatosDePrueba.primero(Cobro.self))
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
