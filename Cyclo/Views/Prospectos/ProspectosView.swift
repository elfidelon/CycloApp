//
//  ProspectosView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Todos los contactos que la IA guardó y calificó, del mejor al peor puntaje
struct ProspectosView: View {
    @Environment(\.modelContext) private var contexto
    @Query(sort: \Prospecto.puntaje, order: .reverse) private var prospectos: [Prospecto]

    @State private var filtro: Temperatura? = nil
    @State private var busqueda = ""
    @State private var verCerrados = false
    @State private var porBorrar: Prospecto?

    // Se filtra una sola vez por redibujo. El @Query ya viene ordenado por puntaje.
    private func filtrar() -> [Prospecto] {
        let texto = busqueda.trimmingCharacters(in: .whitespaces)
        return prospectos.filter { prospecto in
            (filtro == nil || prospecto.temperatura == filtro)
                && (verCerrados || prospecto.abierto)
                && (texto.isEmpty
                    || prospecto.nombre.localizedCaseInsensitiveContains(texto)
                    || prospecto.interes.localizedCaseInsensitiveContains(texto))
        }
    }

    var body: some View {
        let lista = filtrar()

        NavigationStack {
            List {
                // Filtro por temperatura, en una fila sin fondo
                Section {
                    Picker("Temperatura", selection: $filtro.animation(.snappy)) {
                        Text("Todos").tag(Temperatura?.none)
                        ForEach(Temperatura.allCases) { temperatura in
                            Text(temperatura.plural).tag(Temperatura?.some(temperatura))
                        }
                    }
                    .pickerStyle(.segmented)
                    .listRowBackground(Color.noche)
                    .listRowInsets(EdgeInsets())
                }

                Section {
                    Toggle("Mostrar clientes y perdidos", isOn: $verCerrados.animation(.snappy))
                        .foregroundStyle(.crema)
                        .filaCyclo()
                }

                // Sin resultados solo queda el estado vacío, sin el encabezado "0 prospectos"
                if !lista.isEmpty {
                    Section {
                        ForEach(lista) { prospecto in
                            NavigationLink(value: prospecto) {
                                FilaProspecto(prospecto: prospecto)
                            }
                            .swipeActions(edge: .leading) {
                                Button {
                                    prospecto.favorito.toggle()
                                } label: {
                                    Label(prospecto.favorito ? "Quitar" : "Favorito",
                                          systemImage: prospecto.favorito ? "star.slash" : "star.fill")
                                }
                                .tint(.ambar)
                            }
                            .swipeActions(edge: .trailing) {
                                Button(role: .destructive) {
                                    porBorrar = prospecto
                                } label: {
                                    Label("Borrar", systemImage: "trash")
                                }
                                .tint(.ambar)   // sin el rojo del sistema
                            }
                            .filaCyclo()
                        }
                    } header: {
                        EncabezadoSeccion(lista.count == 1 ? "1 prospecto" : "\(lista.count) prospectos")
                    }
                }
            }
            .listStyle(.insetGrouped)
            .listSectionSpacing(.compact)
            .fondoCyclo()
            .navigationTitle("Prospectos")
            .searchable(text: $busqueda, prompt: "Nombre o lo que busca")
            .overlay {
                if lista.isEmpty {
                    EstadoVacio(icono: "person.crop.circle.badge.questionmark",
                                titulo: "Sin prospectos aquí",
                                mensaje: "Cambia el filtro o espera a que tu asistente califique a alguien nuevo.")
                        .allowsHitTesting(false)   // no tapa el filtro de arriba
                }
            }
            .alert("¿Borrar a \(porBorrar?.nombre ?? "")?",
                   isPresented: Binding(get: { porBorrar != nil }, set: { if !$0 { porBorrar = nil } })) {
                Button("Borrar prospecto", role: .destructive) {
                    if let porBorrar {
                        contexto.delete(porBorrar)
                    }
                    porBorrar = nil
                }
                Button("Cancelar", role: .cancel) { porBorrar = nil }
            } message: {
                Text("Se borra de tu lista. La conversación de WhatsApp se queda.")
            }
            .destinosCyclo()
        }
    }
}

// Renglón de un prospecto en la lista
struct FilaProspecto: View {
    let prospecto: Prospecto

    var body: some View {
        HStack(spacing: 12) {
            Avatar(nombre: prospecto.nombre, tamano: 40)

            VStack(alignment: .leading, spacing: 2) {
                HStack(spacing: 4) {
                    Text(prospecto.nombre)
                        .font(.body.weight(.semibold))
                        .foregroundStyle(.crema)
                        .lineLimit(1)
                    if prospecto.favorito {
                        Image(systemName: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.ambar)
                            .accessibilityLabel("Favorito")
                    }
                }
                Text(prospecto.interes)
                    .font(.subheadline)
                    .foregroundStyle(.textoSecundario)
                    .lineLimit(1)
                Text("\(prospecto.etapaProspecto.titulo) · \(prospecto.paraCuando)")
                    .font(.footnote)
                    .foregroundStyle(.textoSecundario)
                    .lineLimit(1)
            }

            Spacer(minLength: 4)

            AnilloPuntaje(puntaje: prospecto.puntaje, tamano: 36)
        }
        .padding(.vertical, 2)
        .accessibilityElement(children: .combine)
    }
}

#Preview {
    ProspectosView()
        .modelContainer(DatosDePrueba.contenedor)
        .environment(Navegacion())
        .preferredColorScheme(.dark)
}
