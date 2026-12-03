//
//  BurbujaMensaje.swift
//  Cyclo
//

import SwiftUI

// Un mensaje del chat. El recurso de la marca: lo que ve el cliente (burbujas)
// junto a lo que pasa detrás (líneas de máquina del sistema).
struct BurbujaMensaje: View {
    let mensaje: Mensaje

    private var autor: AutorMensaje { mensaje.autorMensaje }
    private var aLaDerecha: Bool { autor == .asistente || autor == .equipo }

    private var fondo: Color {
        switch autor {
        case .cliente: Color.panel
        case .asistente: Color.cyclo.opacity(0.22)
        case .equipo: Color.ambar.opacity(0.2)
        case .sistema: Color.noche
        }
    }

    var body: some View {
        if autor == .sistema {
            lineaDeSistema
        } else {
            burbuja
        }
    }

    // Lo que hizo la máquina: texto centrado en letra monoespaciada.
    // Si no cabe en una línea, baja a las que necesite (no se corta).
    private var lineaDeSistema: some View {
        HStack(alignment: .firstTextBaseline, spacing: 6) {
            Image(systemName: "gearshape.2.fill")
                .accessibilityHidden(true)
            Text(mensaje.texto)
                .fixedSize(horizontal: false, vertical: true)
        }
        .font(.maquina(.caption2))
        .foregroundStyle(.cyclo)
        .multilineTextAlignment(.center)
        .frame(maxWidth: .infinity)
        .padding(.vertical, 4)
    }

    private var burbuja: some View {
        HStack {
            if aLaDerecha { Spacer(minLength: 48) }

            VStack(alignment: aLaDerecha ? .trailing : .leading, spacing: 4) {
                if autor != .cliente {
                    Text(autor == .asistente ? "Asistente" : "Tu equipo")
                        .font(.caption2.weight(.semibold))
                        .foregroundStyle(autor == .asistente ? Color.cyclo : Color.ambar)
                }
                Text(mensaje.texto)
                    .font(.body)
                    .foregroundStyle(.crema)
                    .padding(.horizontal, 14)
                    .padding(.vertical, 10)
                    .background(
                        UnevenRoundedRectangle(
                            topLeadingRadius: 18,
                            bottomLeadingRadius: aLaDerecha ? 18 : 4,
                            bottomTrailingRadius: aLaDerecha ? 4 : 18,
                            topTrailingRadius: 18,
                            style: .continuous
                        )
                        .fill(fondo)
                    )
                Text(Formatos.hora(mensaje.fecha))
                    .font(.caption2)
                    .monospacedDigit()
                    .foregroundStyle(Color.textoTerciario)
            }

            if !aLaDerecha { Spacer(minLength: 48) }
        }
    }
}

#Preview {
    VStack(spacing: 10) {
        BurbujaMensaje(mensaje: Mensaje(texto: "Hola, ¿me dan informes de limpieza dental?", autor: .cliente))
        BurbujaMensaje(mensaje: Mensaje(texto: "¡Hola! Con gusto. ¿Para cuándo lo buscas?", autor: .asistente))
        BurbujaMensaje(mensaje: Mensaje(texto: "agendó · Limpieza dental · 3 dic 5:00 p.m.", autor: .sistema))
        BurbujaMensaje(mensaje: Mensaje(texto: "pasó a una persona · pide precio especial para 6 personas", autor: .sistema))
        BurbujaMensaje(mensaje: Mensaje(texto: "Te esperamos, Mariana.", autor: .equipo))
    }
    .padding()
    .fondoCyclo()
}
