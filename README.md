# Cyclo (app iOS)

Proyecto final de la materia de SwiftUI (Universidad La Salle Bajío, 2026).

Cyclo es una agencia de León, Guanajuato, que pone un asistente de inteligencia artificial en el WhatsApp Business de los negocios. Esta app es el portal del cliente: el dueño del negocio ve lo que hizo su asistente (personas atendidas, prospectos, citas y mensajes que necesitan a su equipo) y maneja su plan y sus cobros.

## Pantallas

- **Alta:** eliges un plan, escribes los datos de tu negocio y conectas tu número.
- **Inicio:** las respuestas de hoy, el cobro pendiente, el uso del plan y quién te necesita.
- **Prospectos:** contactos ordenados por puntaje, con búsqueda y filtros.
- **Agenda:** las citas de cada día; puedes agregar citas a mano.
- **Mensajes:** los chats importantes; al contestar tú, el asistente se pausa con ese cliente.
- **Mi cuenta:** números, plan, cobros con IVA desglosado y ajustes del asistente.

## Cómo correrla

1. Abre `Cyclo.xcodeproj` en Xcode 26 o más nuevo.
2. Elige un simulador de iPhone (iOS 17 o más nuevo).
3. Corre con ⌘R.

No necesita cuenta ni servidor. Los datos se guardan solo en el iPhone con SwiftData, y al terminar el alta se cargan datos de ejemplo para recorrer todas las pantallas.

## Cómo está hecha

- SwiftUI y SwiftData, sin librerías externas.
- `Cyclo/Models`: los modelos de SwiftData.
- `Cyclo/Datos`: los datos de ejemplo, la navegación y las operaciones que cambian varios modelos a la vez.
- `Cyclo/Views`: una carpeta por sección (Alta, Inicio, Prospectos, Agenda, Mensajes, Cuenta).
- `Cyclo/Components`: piezas reutilizables (tarjetas, filas, burbujas de chat, campos).
- `Cyclo/Tema`: la paleta de colores y los formatos de dinero y fechas.

Es una demo: «Conectar mi WhatsApp» no conecta un número real y el pago es simulado.

Luis Fidel Reynoso Castellanos, 2026.
