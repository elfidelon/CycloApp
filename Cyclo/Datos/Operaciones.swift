//
//  Operaciones.swift
//  Cyclo
//
//  Todo lo que cambia la base de datos en más de un modelo a la vez.
//  Regla de SwiftData: primero contexto.insert(objeto) y después se conecta la relación.
//

import Foundation
import SwiftData

enum Operaciones {

    // MARK: - Alta

    // Crea la cuenta, la suscripción del primer número y sus cobros.
    // Después carga la actividad de ejemplo del asistente (chats copiados y calificados).
    static func crearCuenta(con borrador: BorradorAlta, en contexto: ModelContext) {
        let giro = borrador.giro
        let ciudad = borrador.ciudad.trimmingCharacters(in: .whitespaces)
        let cierre = ciudad.hasSuffix(".") ? "" : "."
        let cuenta = Cuenta(
            nombreNegocio: borrador.nombreNegocio.trimmingCharacters(in: .whitespaces),
            giro: giro,
            dueno: borrador.dueno.trimmingCharacters(in: .whitespaces),
            correo: borrador.correo.trimmingCharacters(in: .whitespaces),
            ciudad: ciudad,
            hablaDeUsted: borrador.hablaDeUsted,
            infoNegocio: "Servicios: \(giro.servicios.joined(separator: ", ")).\nHorario: lunes a viernes de 9:00 a 19:00 y sábado de 9:00 a 14:00.\nUbicación: \(ciudad)\(cierre)",
            pasarAPersona: "Quejas, pagos, descuentos y cualquier caso especial."
        )
        contexto.insert(cuenta)

        let suscripcion = nuevaSuscripcion(
            plan: borrador.plan,
            conPrueba: borrador.conPrueba,
            numero: borrador.numeroCompleto,
            nombreVisible: borrador.nombreVisible.isEmpty ? cuenta.nombreNegocio : borrador.nombreVisible,
            conexion: borrador.conexion,
            en: contexto
        )

        DatosDemo.cargar(cuenta: cuenta, suscripcion: suscripcion, en: contexto)
        try? contexto.save()
    }

    // Conecta el primer número con su plan y genera el primer cobro:
    // la prueba de 30 días o la instalación (sin mensualidad)
    @discardableResult
    static func nuevaSuscripcion(plan: Plan,
                                 conPrueba: Bool,
                                 numero: String,
                                 nombreVisible: String,
                                 conexion: Conexion,
                                 en contexto: ModelContext) -> Suscripcion {
        let hoy = Date.now
        let suscripcion = Suscripcion(
            plan: plan,
            estado: conPrueba ? .prueba : .activa,
            numero: numero,
            nombreVisible: nombreVisible,
            conexion: conexion,
            fechaInicio: hoy,
            proximoCobro: Calendar.current.date(byAdding: .day, value: 30, to: hoy) ?? hoy
        )
        contexto.insert(suscripcion)

        if conPrueba {
            agregarCobro("Prueba de 30 días · plan \(plan.nombre)", subtotal: Marca.precioPrueba, a: suscripcion, en: contexto)
        } else {
            agregarCobro("Instalación · plan \(plan.nombre)", subtotal: plan.instalacion, a: suscripcion, en: contexto)
        }
        registrar(.ajuste, "número conectado · \(numero) · plan \(plan.nombre)", en: contexto)
        return suscripcion
    }

    // Conecta otro número (por ejemplo, una sucursal). Va con el mismo plan de la cuenta
    // (las personas de todas las sucursales se suman) y solo se cobra su instalación.
    @discardableResult
    static func agregarNumero(_ numero: String,
                              nombreVisible: String,
                              conexion: Conexion,
                              plan: Plan,
                              en contexto: ModelContext) -> Suscripcion {
        let hoy = Date.now
        let suscripcion = Suscripcion(
            plan: plan,
            estado: .activa,
            numero: numero,
            nombreVisible: nombreVisible,
            conexion: conexion,
            fechaInicio: hoy,
            proximoCobro: Calendar.current.date(byAdding: .day, value: 30, to: hoy) ?? hoy
        )
        contexto.insert(suscripcion)
        agregarCobro("Instalación · número extra", subtotal: Marca.instalacionNumeroExtra, a: suscripcion, en: contexto)
        registrar(.ajuste, "número extra conectado · \(numero) · plan \(plan.nombre)", en: contexto)
        try? contexto.save()
        return suscripcion
    }

    // MARK: - Cobros

    static func siguienteFolio(en contexto: ModelContext) -> Int {
        let cobros = (try? contexto.fetch(FetchDescriptor<Cobro>())) ?? []
        return (cobros.map(\.folio).max() ?? 1_000) + 1
    }

    @discardableResult
    static func agregarCobro(_ concepto: String,
                             subtotal: Double,
                             diasParaPagar: Int = 3,
                             a suscripcion: Suscripcion,
                             en contexto: ModelContext) -> Cobro {
        let cobro = Cobro(
            folio: siguienteFolio(en: contexto),
            concepto: concepto,
            subtotal: subtotal,
            vencimiento: Calendar.current.date(byAdding: .day, value: diasParaPagar, to: .now) ?? .now
        )
        contexto.insert(cobro)
        cobro.suscripcion = suscripcion
        return cobro
    }

    // Registro simulado de "Ya hice la transferencia"
    static func pagar(_ cobro: Cobro, con metodo: MetodoPago = .transferencia, en contexto: ModelContext) {
        cobro.pagado = true
        cobro.fechaPago = .now
        cobro.metodo = metodo.rawValue
        // Al pagar la instalación, la prueba pasa a ser una suscripción activa
        if let suscripcion = cobro.suscripcion,
           suscripcion.estadoSuscripcion == .prueba,
           cobro.concepto.hasPrefix("Instalación") {
            suscripcion.estadoSuscripcion = .activa
        }
        try? contexto.save()
    }

    // MARK: - Planes

    // Cambia el plan de la cuenta (todos sus números vigentes). No genera cobro:
    // la nueva mensualidad aplica desde el próximo cobro.
    static func cambiarPlan(_ suscripcion: Suscripcion, a nuevo: Plan, en contexto: ModelContext) {
        let anterior = suscripcion.tipoPlan
        guard nuevo != anterior else { return }
        let todas = (try? contexto.fetch(FetchDescriptor<Suscripcion>())) ?? [suscripcion]
        for numero in todas where numero.vigente {
            numero.tipoPlan = nuevo
        }
        registrar(.ajuste, "plan cambiado · \(anterior.nombre) → \(nuevo.nombre)", en: contexto)
        try? contexto.save()
    }

    // Instalación del plan cuando termina la prueba (se descuenta lo de la prueba)
    static func pagarInstalacionDePrueba(_ suscripcion: Suscripcion, en contexto: ModelContext) {
        let plan = suscripcion.tipoPlan
        let restante = max(0, plan.instalacion - Marca.precioPrueba)
        agregarCobro("Instalación · plan \(plan.nombre) (menos la prueba)", subtotal: restante, a: suscripcion, en: contexto)
        try? contexto.save()
    }

    // MARK: - Conversaciones

    // El equipo contesta desde la app: el asistente se calla con ese cliente unas horas
    static func contestarComoEquipo(_ texto: String, en conversacion: Conversacion, pausaHoras: Int, contexto: ModelContext) {
        let limpio = texto.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !limpio.isEmpty else { return }

        let mensaje = Mensaje(texto: limpio, autor: .equipo)
        contexto.insert(mensaje)
        mensaje.conversacion = conversacion

        if conversacion.estadoConversacion == .asistente {
            let aviso = Mensaje(texto: "contestó tu equipo · el asistente se pausa \(pausaHoras) h con este cliente",
                                autor: .sistema,
                                fecha: Date.now.addingTimeInterval(1))
            contexto.insert(aviso)
            aviso.conversacion = conversacion
            conversacion.estadoConversacion = .equipo
        }
        conversacion.ultimaFecha = .now
        conversacion.noLeidos = 0
        conversacion.prospecto?.ultimaActividad = .now
        try? contexto.save()
    }

    // MARK: - Bitácora

    static func registrar(_ tipo: TipoEvento, _ detalle: String, fecha: Date = .now, en contexto: ModelContext) {
        contexto.insert(EventoIA(tipo: tipo, detalle: detalle, fecha: fecha))
    }

    // MARK: - Cerrar sesión

    // Borra todo y la app regresa a la pantalla de bienvenida.
    // delete(model:) borra cada tabla completa sin cargar los objetos (iOS 17).
    // El orden importa: primero los modelos que borran en cascada a sus hijos
    // (Conversación → Mensajes, Suscripción → Cobros), luego Prospecto y después Cita.
    // Al revés, SwiftData rechaza el borrado por la relación inversa.
    static func borrarTodo(en contexto: ModelContext) {
        borrarTabla(Conversacion.self, en: contexto)
        borrarTabla(Mensaje.self, en: contexto)
        borrarTabla(Suscripcion.self, en: contexto)
        borrarTabla(Cobro.self, en: contexto)
        borrarTabla(Prospecto.self, en: contexto)
        borrarTabla(Cita.self, en: contexto)
        borrarTabla(EventoIA.self, en: contexto)
        // La cuenta se borra objeto por objeto: delete(model:) no avisa a los @Query,
        // y así el de ContentView se entera y regresa a la bienvenida.
        for cuenta in (try? contexto.fetch(FetchDescriptor<Cuenta>())) ?? [] {
            contexto.delete(cuenta)
        }
        try? contexto.save()
    }

    // Si SwiftData no puede borrar la tabla completa, se borra uno por uno
    private static func borrarTabla<T: PersistentModel>(_ tipo: T.Type, en contexto: ModelContext) {
        do {
            try contexto.delete(model: tipo)
        } catch {
            for objeto in (try? contexto.fetch(FetchDescriptor<T>())) ?? [] {
                contexto.delete(objeto)
            }
        }
    }
}
