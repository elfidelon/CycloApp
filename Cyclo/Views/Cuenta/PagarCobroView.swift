//
//  PagarCobroView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Hoja modal para pagar un cobro por transferencia.
// Es un registro simulado: "Ya hice la transferencia" marca el cobro como pagado.
struct PagarCobroView: View {
    let cobro: Cobro
    @Environment(\.dismiss) private var cerrar
    @Environment(\.modelContext) private var contexto

    @State private var quiereFactura = true
    @State private var rfc = ""
    @State private var listo = false

    private let metodo = MetodoPago.transferencia

    private var rfcLimpio: String { rfc.trimmingCharacters(in: .whitespaces) }
    private var rfcValido: Bool {
        !quiereFactura || (12...13).contains(rfcLimpio.count)
    }

    var body: some View {
        NavigationStack {
            // ZStack: el formulario y la confirmación ocupan el mismo lugar
            ZStack {
                if listo {
                    confirmacion
                        .transition(.opacity)
                } else {
                    formulario
                }
            }
            .fondoCyclo()
            .navigationTitle(listo ? "" : "Pagar")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if !listo {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Cancelar") { cerrar() }
                    }
                }
            }
        }
        .tint(.cyclo)
        .presentationDetents([.large])
        .sensoryFeedback(.success, trigger: listo)
    }

    private var formulario: some View {
        let valido = rfcValido

        return ScrollView {
            VStack(alignment: .leading, spacing: 18) {
                VStack(spacing: 6) {
                    Text(Formatos.monedaExacta(cobro.total))
                        .font(.cifra(.largeTitle, peso: .bold))
                        .monospacedDigit()
                        .foregroundStyle(.crema)
                    Text("\(cobro.concepto) · IVA incluido")
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                        .multilineTextAlignment(.center)
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 12)

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: metodo.icono)
                        .font(.title3)
                        .foregroundStyle(.cyclo)
                        .frame(width: 30)
                        .accessibilityHidden(true)
                    Text(metodo.instrucciones)
                        .font(.subheadline)
                        .foregroundStyle(.textoSecundario)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .tarjeta()

                VStack(alignment: .leading, spacing: 12) {
                    Toggle("Quiero factura", isOn: $quiereFactura.animation(.snappy))
                        .foregroundStyle(.crema)
                        .tint(.cyclo)
                    if quiereFactura {
                        CampoTexto(etiqueta: "RFC", icono: "doc.text.fill", texto: $rfc,
                                   placeholder: "XAXX010101000",
                                   error: !rfc.isEmpty && !valido ? "El RFC tiene 12 o 13 caracteres" : nil)
                            .textInputAutocapitalization(.characters)
                            .autocorrectionDisabled()
                    }
                }
                .tarjeta()

                BotonPrincipal(titulo: "Ya hice la transferencia", icono: "checkmark", accion: registrarPago)
                    .disabled(!valido)

                Label("Pago de demostración: no se hace ningún cargo real.", systemImage: "info.circle")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
            }
            .padding(20)
        }
        .scrollDismissesKeyboard(.interactively)
    }

    private var confirmacion: some View {
        VStack(spacing: 16) {
            Spacer()
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 72))
                .foregroundStyle(.cyclo)
                .accessibilityHidden(true)
            Text("Transferencia registrada")
                .font(.title2.bold())
                .foregroundStyle(.crema)
            VStack(spacing: 4) {
                Text(Formatos.monedaExacta(cobro.total))
                    .monospacedDigit()
                    .foregroundStyle(.crema)
                Text(metodo.instrucciones)
                if quiereFactura {
                    Text("Pediste factura con el RFC \(rfcLimpio.uppercased()).")
                }
            }
            .font(.subheadline)
            .foregroundStyle(.textoSecundario)
            .multilineTextAlignment(.center)
            Spacer()
            BotonPrincipal(titulo: "Listo") { cerrar() }
        }
        .padding(24)
    }

    // Registro simulado del pago, sin espera
    private func registrarPago() {
        Operaciones.pagar(cobro, en: contexto)
        withAnimation(.smooth(duration: 0.25)) { listo = true }
    }
}

#Preview {
    PagarCobroView(cobro: DatosDePrueba.primero(Cobro.self))
        .modelContainer(DatosDePrueba.contenedor)
        .preferredColorScheme(.dark)
}
