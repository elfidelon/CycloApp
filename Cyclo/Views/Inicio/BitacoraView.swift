//
//  BitacoraView.swift
//  Cyclo
//

import SwiftUI
import SwiftData

// Todo lo que hizo el asistente, agrupado por día (la "bitácora" de la marca)
struct BitacoraView: View {
    @Query(BitacoraView.recientes) private var eventos: [EventoIA]

    // Los eventos más recientes primero, con un tope para que la lista no crezca sin límite
    private static var recientes: FetchDescriptor<EventoIA> {
        var descriptor = FetchDescriptor<EventoIA>(sortBy: [SortDescriptor(\.fecha, order: .reverse)])
        descriptor.fetchLimit = 200
        return descriptor
    }

    // Agrupa por día en una sola pasada: los eventos ya vienen ordenados del más reciente al más viejo
    private var dias: [(dia: Date, eventos: [EventoIA])] {
        let calendario = Calendar.current
        var grupos: [(dia: Date, eventos: [EventoIA])] = []
        for evento in eventos {
            let dia = calendario.startOfDay(for: evento.fecha)
            if let ultimo = grupos.indices.last, grupos[ultimo].dia == dia {
                grupos[ultimo].eventos.append(evento)
            } else {
                grupos.append((dia: dia, eventos: [evento]))
            }
        }
        return grupos
    }

    var body: some View {
        let dias = self.dias

        List {
            ForEach(dias, id: \.dia) { grupo in
                Section {
                    ForEach(grupo.eventos) { evento in
                        FilaEvento(evento: evento)
                    }
                    .filaCyclo()
                } header: {
                    let total = grupo.eventos.count
                    EncabezadoSeccion("\(Formatos.conMayuscula(Formatos.dia(grupo.dia))) · \(total) \(total == 1 ? "acción" : "acciones")")
                }
            }
        }
        .listStyle(.insetGrouped)
        .fondoCyclo()
        .navigationTitle("Lo que hizo tu asistente")
        .navigationBarTitleDisplayMode(.inline)
        .overlay {
            if eventos.isEmpty {
                EstadoVacio(icono: "text.alignleft", titulo: "Sin actividad",
                            mensaje: "Aquí verás lo que hace tu asistente detrás de cada chat.")
            }
        }
    }
}

#Preview {
    NavigationStack {
        BitacoraView()
    }
    .modelContainer(DatosDePrueba.contenedor)
    .preferredColorScheme(.dark)
}
