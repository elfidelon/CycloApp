//
//  ConectandoView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Último paso: se "conecta" el número y la IA revisa los chats.
// Es una simulación (no hay servidor), con la voz de máquina de la marca.
struct ConectandoView: View {
    let borrador: BorradorAlta
    @Environment(\.modelContext) private var contexto
    @State private var paso = 0

    private var pasos: [String] {
        [
            "conectando \(borrador.numeroCompleto)",
            borrador.conexion == .coexistencia ? "copiando contactos y chats" : "verificando el número por SMS",
            "leyendo la información de \(borrador.nombreNegocio)",
            "calificando a tus contactos",
            "asistente listo · plan \(borrador.plan.nombre)"
        ]
    }

    var body: some View {
        // Se arma la lista una sola vez por redibujo
        let pasos = self.pasos
        let terminado = paso >= pasos.count
        let avance = Double(min(paso, pasos.count)) / Double(pasos.count)

        VStack(spacing: 28) {
            Spacer()

            // Anillo de avance con el logo al centro
            ZStack {
                Circle()
                    .stroke(Color.separador, lineWidth: 10)
                Circle()
                    .trim(from: 0, to: avance)
                    .stroke(Color.cyclo, style: StrokeStyle(lineWidth: 10, lineCap: .round))
                    .rotationEffect(.degrees(-90))
                LogoCyclo(tamano: 76)
            }
            .frame(width: 160, height: 160)
            .accessibilityHidden(true)

            VStack(spacing: 8) {
                Text(terminado ? "Tu asistente ya está contestando" : "Conectando tu WhatsApp…")
                    .font(.texto(.title2, peso: .bold))
                    .foregroundStyle(.crema)
                    .multilineTextAlignment(.center)
                    .contentTransition(.opacity)
                    .accessibilityAddTraits(.isHeader)
                Text(terminado ? "Revisamos tus chats y calificamos a tus contactos." : "No cierres la app.")
                    .font(.subheadline)
                    .foregroundStyle(.textoSecundario)
                    .multilineTextAlignment(.center)
            }

            VStack(alignment: .leading, spacing: 12) {
                ForEach(pasos.indices, id: \.self) { indice in
                    HStack(spacing: 10) {
                        Image(systemName: icono(indice))
                            .foregroundStyle(indice < paso ? Color.cyclo : Color.textoTerciario)
                            .frame(width: 18)
                            .accessibilityHidden(true)
                        Text(pasos[indice])
                            .font(.maquina(.footnote))
                            .foregroundStyle(indice <= paso ? Color.crema : Color.textoTerciario)
                        Spacer(minLength: 0)
                    }
                }
            }
            .tarjeta()

            Spacer()

            BotonPrincipal(titulo: "Entrar a mi portal", icono: "arrow.right") {
                Operaciones.crearCuenta(con: borrador, en: contexto)
            }
            .disabled(!terminado)
        }
        .padding(24)
        .fondoCyclo()
        .navigationBarBackButtonHidden()
        .sensoryFeedback(.success, trigger: terminado)
        .task {
            // Avanza un paso cada 250 ms (la simulación completa dura poco más de un segundo)
            let total = pasos.count
            while paso < total {
                try? await Task.sleep(for: .milliseconds(250))
                withAnimation(.snappy) { paso += 1 }
            }
        }
    }

    private func icono(_ indice: Int) -> String {
        if indice < paso { return "checkmark.circle.fill" }
        if indice == paso { return "circle.dotted" }
        return "circle"
    }
}

#Preview {
    let borrador = BorradorAlta()
    borrador.nombreNegocio = "Clínica Dental Sonrisa"
    borrador.numero = "4770000001"
    return NavigationStack {
        ConectandoView(borrador: borrador)
    }
    .modelContainer(for: Esquema.modelos, inMemory: true)
    .preferredColorScheme(.dark)
}
