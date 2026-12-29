# Cambios

## 0.2.13

### Opciones y navegación

- **Opciones** reúne Interfaz general, Llamado a las armas, Celebración de nivel, Sonido de muerte y Ajustes de mapa en una sola vista con desplazamiento vertical. Se ajustaron el ancho, la alineación de los controles, los márgenes y los cinco separadores horizontales.
- **Reclutar** aparece debajo de Honor y muestra «En desarrollo».
- **Restablecer opciones y posiciones** recupera los valores predeterminados y avisa que vuelve a compartir tu ubicación.

### Alertas y celebración

- **Recibir alertas** permite activar o desactivar por separado los llamados entrantes, las celebraciones de nivel y el sonido de muerte. Las tres opciones vienen activadas y se guardan entre sesiones.
- Al desmarcar una casilla, los controles de esa sección se atenúan y quedan bloqueados. Se detienen las pruebas en curso y se conservan las preferencias. Desactivar las celebraciones también cierra el editor y vacía la cola de festejos.
- El cartel de los niveles **40, 50 y 60** se puede ajustar del 25 % al 150 % en pasos de 5 %. El tamaño se guarda, se aplica a la vista previa y al festejo y se limita al espacio de la pantalla. Los controles de posición siguen legibles al reducirlo.
- **Sonido de muerte** integra la selección de audio fijo o aleatorio, el volumen y la prueba en Opciones. La elección del audio aparece antes del botón de prueba.

### Mapa y llamados

- La antigua pestaña Mapa se integró en **Opciones → Ajustes de mapa**. Allí se controla el envío de ubicación y se consultan el estado, las ubicaciones recientes, los marcadores y los llamados. Se mantienen los pedidos de grupo, las invitaciones y el cierre del llamado propio. La lista indica cuándo está vacía.
- Al desactivar las alertas de llamados, se silencian el sonido y la ventana de avisos entrantes. Los llamados quedan disponibles en Ajustes de mapa y se pueden lanzar llamados propios.
- La prueba del sonido del llamado indica que usa SFX. La ayuda explica cómo se utiliza el volumen general durante una alerta.

### Integración de codex/infernus-confirmacion

- **/tartarollamado** y el botón de Llamado a las armas abren la misma ventana de confirmación. Muestra zona, coordenadas, rango y límite diario. Identifica la ubicación del cadáver cuando corresponde.
- Al confirmar, se vuelven a comprobar las condiciones del llamado. Si cambia el mapa o el estado de espíritu, se solicita una nueva confirmación. Se muestran los errores de preparación y envío.
- Se corrigió el arrastre del botón bloqueado para conservar la acción de clic.
- Se documentó en AGENTS.md la comprobación de ramas, versiones y cambios locales antes de integrar o publicar.

## 0.2.12

### Buscar grupo

- Al publicar o volver a publicar una búsqueda, el anuncio de hermandad incluye el campo **Lugar**, la actividad o el enlace de misión y los roles pendientes. Si el anuncio supera los 250 bytes, Tártaro acorta el texto sin cortar el enlace.
- El organizador recupera su búsqueda activa tras `/reload` en las cinco categorías. Se conservan los datos del formulario, los inscritos de BG y el vencimiento original de 30 minutos. La recuperación no repite el anuncio de hermandad.

### Llamado a las armas

- Tras liberar espíritu en mundo abierto, podés lanzar el llamado desde la posición de tu cadáver. Tártaro vuelve a comprobar la ubicación al confirmar.
- El llamado requiere que Tártaro haya registrado la muerte en la sesión actual y que WoW devuelva coordenadas válidas. Se mantienen los permisos, los cupos diarios y la espera de 30 segundos.

## 0.2.11

- Los enlaces HTTP, HTTPS y www del mensaje del día, avisos, eventos y actividades abren una ventana para copiar únicamente la dirección seleccionada.
- General elimina las entradas de texto vacío que desplazaban los mensajes visibles. Se conservan los mensajes con contenido, los espacios y los valores protegidos.

## 0.2.10

### Edición navideña

- El demonio del menú principal y el botón del minimapa estrenan gorritos navideños.
- Ramas de pino con luces y esferas rojas y doradas decoran la cabecera del menú.
- Dos guirnaldas enmarcan el botón de Llamado a las armas y se ajustan a su tamaño y posición.

Reiniciá el juego después de actualizar para cargar las nuevas texturas.

## 0.2.9

### Mejoras del botón Copiar

- El botón Copiar se ubica encima de las pestañas del chat, alineado a la derecha, para dejar libre toda la fila de canales.
- Su posición se ajusta al mover o cambiar el tamaño del chat.
- Si falta espacio arriba, el botón se coloca dentro del chat.
- Las nuevas ventanas de chat también incorporan el botón. El comando /copiarchat sigue disponible.

## 0.2.8

- Corregido el problema que volvía a abrir un llamado a las armas ya visto al terminar cada combate.
- Si está activada la opción de ocultar ventanas en combate, los llamados pendientes se muestran al salir, siempre que sigan vigentes. Cerrar el aviso conserva el marcador del mapa.
- Durante el combate, el mapa usa marcadores alternativos para evitar bloqueos de interfaz. Al salir, recupera los marcadores habituales. El minimapa no cambia.

## 0.2.7

### Posición del cartel de subida de nivel

- En Opciones, pulsá **Mover cartel**, arrastrá la vista previa y elegí **Listo**.
- La posición se guarda para las celebraciones de nivel 40, 50 y 60 y se conserva entre sesiones.
- El botón **Posición original** permite recuperar la ubicación inicial sin cambiar los demás ajustes.
- Durante las celebraciones, el cartel deja pasar los clics a los elementos de la interfaz que estén debajo.

## 0.2.6

Se corrigió Mayús + clic izquierdo en Profesiones. La función anunciada anteriormente faltaba en la versión publicada.

- Compartí enlaces desde la lista de recetas, el objeto fabricado y sus materiales.
- Si el chat está abierto, el enlace se inserta en el mensaje. Si está cerrado, se abre con el enlace preparado. Presioná Enter para enviarlo.
- Las recetas sin objeto pueden compartir el enlace del hechizo cuando el juego lo proporciona.

Gracias a Walter Núñez por la implementación original.

## 0.2.5

- Los botones de celebración y muerte ahora usan el estilo cobre de Tártaro. El sonido elegido queda resaltado y los botones de prueba se muestran en naranja.
- Se retiraron los comandos /tartaro40, /tartaro50 y /tartaro60. Podés probar el cartel desde Opciones.
- Las celebraciones automáticas de nivel 40, 50 y 60 siguen activas.

## 0.2.4

- Tártaro celebra los niveles 40, 50 y 60 con un cartel personalizado y sonido. Probá los carteles con /tartaro40, /tartaro50 y /tartaro60. La prueba es local y ya no muestra texto debajo del cartel.
- En Profesiones, Mayús + clic izquierdo inserta enlaces de recetas, objetos y materiales en el chat. Gracias a Walter Núñez por esta mejora.
- Copiá mensajes de la pestaña activa con el botón Copiar o /copiarchat.
- Cada muerte puede reproducir uno de tres audios. En Opciones podés elegir uno fijo o aleatorio, probarlo y ajustar el volumen. Con volumen cero queda silenciado.
- Usá /tartarobloqueo para consultar el último bloqueo de interfaz registrado.

## 0.2.3

Permisos permite definir llamados diarios por personaje de cada rango. El cupo se renueva a medianoche del servidor. Cero conserva el uso sin límite diario.

## 0.2.2

Nueva numeración para el paquete de CurseForge. Conserva las funciones y correcciones de la versión 0.2.1.

## 0.2.1 — integración

El llamado se puede lanzar antes de liberar espíritu. Se bloquea como fantasma tanto al abrir como al confirmar.

## 0.2.1 — actualización del PR #16: bloquear posición del llamado

- Añadir casilla en Opciones para impedir arrastre del botón Llamado a las Armas, conservando clic y tamaño. Desmarcada por defecto, persistente entre sesiones e incluida en Restablecer configuración.
- Evitar que un intento de arrastre bloqueado abra el llamado. Ajustar altura de Opciones para contener nueva casilla y reset.
- Verificación estática realizada e instalación previa comprobada con 40 SHA256 coincidentes. Nueva función enviada a QA del encargado mediante PR #16; sin merge o auto-merge. No se registra prueba real confirmada de esta casilla.

## 0.2.1 — consolidación para PR #16, 26/11/2026

- Reunir marco y banner Horda de ancho completo, calavera conservada y fondo rojo con emblema cubriendo el header; mantener posición de textos aprobados y menú dentro de la ventana.
- Añadir eliminación de eventos desde tarjetas con confirmación y permisos; acciones verticales de cancelación/recuperación de pedidos, fecha original y sincronización AQ periódica; resaltar HOY con borde, fondo y etiqueta.
- Documentación y criterios de verificación incluidos. Versión 0.2.1 conservada; comprobaciones estáticas realizadas. Instalación previa con 40 archivos verificados; pruebas visuales finales y multicliente pendientes. Commit y actualización del PR autorizados, sin merge o auto-merge. Entradas siguientes conservan el historial de implementación.

## 0.2.1 — ajuste local: resaltar hoy en el calendario

- Añadir borde dorado, fondo ámbar y etiqueta HOY a la celda del día actual. Diferenciar cuando hoy también está seleccionado y conservar el estilo de selección de otros días.
- Sin cambios de fecha local, selección o eventos; sin timers nuevos. Verificación estática realizada, revisión visual pendiente. Sin instalación o publicación por este ajuste.

## 0.2.1 — ajuste local: fondo completo de cabecera

- Extender tela roja y emblema a todo el interior del header, eliminando la franja vacía y el recuadro inferior. Conservar marco, calavera y posición efectiva de ambos textos.
- Usar texturas de fondo del mismo frame para no tapar la calavera. Sin cambios de altura del menú, datos o sincronización. Pendiente instalación y revisión visual; sin commit o publicación por este ajuste.

## 0.2.1 — cambios locales: eventos y recuperación de pedidos

- Añadir Eliminar evento en tarjetas futuras y vencidas, con permisos y confirmación existentes; revalidar contexto/revisión antes de borrar. Inscripciones vencidas conservadas en solo lectura.
- Mostrar Recuperar pedido en copias propias recibidas de otros miembros y Cancelar pedido en toda tarjeta propia activa, con acciones verticales. Confirmación del propietario requerida antes de republicar; conservar ID/fecha y cierre sincronizado.
- Mantener vencimiento de siete días y comprobarlo también al consultar capacidad de fabricación. Conservar cierres compartidos para no reabrir candidatos y rechazar que terceros publiquen OR como autor.
- Repetir AQ cada 60 segundos mediante el ticker existente, conservando inicio 3/18, formatos y cola; mayor tráfico pendiente de medición. Pruebas reales multicliente pendientes.
- Incluye corrección local pendiente del marco de Horda y menú. Sin instalación, commit o publicación por estos cambios.

## 0.2.1 — cambio local: banner de la Horda

- Conservar la calavera y añadir debajo marco superior de la Horda, tela roja, emblema lateral y textos centrados «Tartaro»/«For The Horde!».
- Corregir el primer intento rechazado: marco superior de ancho completo con extremos/centro proporcionados y tramos planos extensibles del lado Horda. Restaurar cabecera a 132 y asegurar altura mínima según entradas del menú para mantener Opciones dentro.
- Usar recursos nativos directamente, sin dependencia de Overlord o imágenes nuevas; alternativa si faltan atlas, sin timers o cambios de negocio.
- Primer intento instalado para pruebas y rechazado por el usuario. Corrección comprobada estáticamente, pendiente instalación y revisión visual. Sin commit o publicación por este cambio.

## 0.2.1 — commit local: llamado desde cadáver

- Permitir preparar el llamado como fantasma usando exclusivamente coordenadas del cadáver y contexto de muerte observado en esta sesión; rechazar cuerpos de instancia, datos ausentes o cambios de estado/destino antes de enviar.
- Identificar el cadáver en la confirmación. Conservar protocolo, permisos, llamado vivo, cooldown, duración y recepción. Sin temporizadores o SavedVariables nuevas.
- Login/reload ya fantasma sin contexto de muerte: rechazo explícito. Verificación estática realizada; instalado posteriormente para pruebas con 40 archivos verificados por SHA256. Pruebas reales en Forever pendientes; sin publicación remota de este cambio.

## 0.2.1 — ampliación local del 26/11/2026

- Ventana: opción de mantener el centro horizontal y crecer hacia abajo, con persistencia propia de posición y coordinación con el apilado de avisos. Incluida en Restablecer configuración.
- Miembros: columna Overlord e informes de versiones/fechas de ambos addons, con distinción entre estado confirmado e histórico y campos opcionales del protocolo V.
- Miembros/Permisos: menú y acciones administrativas limitados a rangos 0/1 o rango 8 llamado exactamente Dev; sin autorización por modo debug.
- Optimización de filas bajo demanda, catálogo por objeto/perfiles del roster, colas de envío y liberación de paquetes, mapa y limpieza de posiciones, transferencias vencidas, avisos ordenados y refrescos por datos/vencimientos. Reutilización de ofertas/asistencia y fichas del roster.
- Diagnóstico: 17 llamadas evitan preparar datos costosos con debug apagado; registros de carga/errores/operaciones conservados. Las etiquetas de traza reflejan las líneas actuales.
- Verificación estática: 19 módulos compilados con LuaJIT compatible Lua 5.1; XML, TOC/recursos y 40 archivos. Revisión de cableado sin conexiones obligatorias ausentes detectadas. Ejecución real y consumo siguen pendientes de validación; puntos 1/3/8 del plan parcialmente mitigados.
- Entrega en commit local autorizado; sin publicación remota ni nueva instalación por el commit. Las entradas siguientes son el historial de implementación previo a su consolidación.

## Cambio local en revisión — menú administrativo

- Miembros y Permisos solo figuran en el navegador para rangos 0 y 1; el resto de entradas se compactan sin huecos. Se bloquean acceso y renderizado no autorizados.
- Revalidación por roster/permisos, también desde Opciones. Al perder acceso se cierra el contenido administrativo y se vuelve a Inicio; acciones pendientes de Miembros revalidan autorización.
- Sin excepción de desarrollador basada en debug, ni cambios de datos, protocolo o permisos de negocio. Pendiente prueba manual; sin commit, push o instalación de este filtro. Versión conservada 0.2.1.

## Cambio local en revisión — Overlord y versiones en Miembros

- Nueva columna Overlord con estado comunicado por el cliente: Cargado, Desactivado, Sin cargar, Instalado, No instalado, Sin datos o Histórico. Sin informe compatible no se afirma que esté ausente. Miembros se amplía para alojarla sin eliminar columnas.
- Tooltip de fila con versiones de Tártaro y Overlord, fecha local del informe y distinción de dato local/remoto e histórico. Se conserva conexión del roster, clasificación y acciones.
- Mensaje V ampliado con campos opcionales, compatible con lectores anteriores. Emisión automática al reconocer la hermandad, tras login/reload y a los 5 segundos; renovación cada 60 segundos sobre el request existente. Sin acciones manuales, temporizador nuevo o mensajes visibles adicionales.
- Informes históricos persistentes; vigencia de 150 segundos con reloj monotónico y expiración independiente de otros mensajes de Tártaro. Solo se registra el remitente validado, con estado y versiones acotados.
- Versión local 0.2.1 conservada; sin commit ni push, con reinstalación autorizada para pruebas. Verificación estática correcta; pendiente prueba manual en Forever.

## Cambio local en revisión — anclaje opcional de ventana

- Opciones: «Mantener centro horizontal y crecer hacia abajo», desmarcada por defecto. Conserva la posición del centro del emblema al navegar entre tamaños, con compensación de escala y apilado de avisos; sigue sujeto a los límites de pantalla.
- El arrastre actualiza el punto de referencia. Desactivar recupera el tipo de anclaje previo en la posición visible; Restablecer configuración desactiva la preferencia. Sin nuevos módulos, temporizadores o mensajes.
- Cambio posterior al commit 07155cd, sin commit ni publicación; instalación autorizada para pruebas, versión conservada 0.2.1. Verificación estática correcta; pendiente comprobación manual en Forever.

## 0.2.1 — entrega local para pruebas

- Mensaje del día una vez al día local o cuando cambia el contenido, con registro persistente por personaje/hermandad. Los popups no se reinician por /reload.
- Avisos diarios de eventos pendientes solo en su fecha local; un recordatorio único en la ventana -30/+30 minutos, incluidos inscritos, sin doble popup al entrar directamente en esa ventana. Más de 30 minutos después no se muestra.
- Popups y resumen local de eventos bloqueados en combate, mazmorra, banda, BG y arena. Avisos pendientes se reevalúan al salir; se conservan autorización, hora local y anuncios manuales UTC.
- Resumen de eventos de hoy en chat local una vez por evento y carga, sin envío a hermandad. Calendario presenta todas las tarjetas del día por horario, sin selector, con fecha/conteo fijos y scroll solo de tarjetas; conserva foco y acciones por evento.

- Separa la conexión de WoW de la presencia de Tártaro y conserva la detección histórica. Activo, Sin confirmar, Histórico y Sin detectar; tooltip con último mensaje recibido en hora local y registro local identificado para el propio personaje.
- Caducidad de confirmación de 150 segundos con reloj monotónico en memoria; no reutiliza confirmaciones de una sesión anterior. Desconexión/cambio de hermandad invalidan la confirmación, sin borrar el historial.
- Reutiliza mensajes y temporizadores existentes; sin tráfico periódico adicional. Refresco de Miembros al cambiar el estado, incluido vencimiento con la tabla abierta. Conserva orden histórico, susurro/invitación, permisos y protocolo.
- Versión local 0.2.1 confirmada por el propietario. Verificación estática; pendiente comprobación manual en Forever. Commit local e instalación autorizados para pruebas; sin publicación remota.

## 0.2.0 — propuesta de integración

- Inicio: acceso directo a pedidos por ID, resaltado/desplazamiento y aviso si dejaron de estar disponibles. Separación de pedidos propios y aquellos para los que el personaje se ofreció.
- Pedidos: conserva propios y ofertas propias; añade receta conocida a los ajenos disponibles sin ofertas de miembros actuales. Filtrar no borra datos ni cambia sincronización, cierre o caducidad.
- Calendario mensual de 42 celdas, navegación, selección, resúmenes contenidos y acceso al exceso por día. Detalle lateral desplazable en tarjeta, con título destacado, fecha/hora local, tipo, descripción, cupos e inscritos y acciones al final; vencidos conservados en solo lectura con inscritos. Se mantiene fecha/hora local por cliente y anuncio UTC.
- Buscar grupo y Donaciones reutilizan las tarjetas de Pedidos. BG muestra necesidades restantes y el organizador accede a invitaciones revalidadas; Donaciones conserva creación desde ingredientes.
- Avisos con tarjetas; editor con comprobación anticipada de 250 bytes, sin perder texto y conservando validación final.
- Profesiones distingue lectura/recepción/metadatos pendientes, catálogo vacío y ausencia de coincidencias. Objetos con icono/tooltip compartidos; encantamientos sin objeto conservan el nombre.
- Honor y Miembros comparten celdas, muestran su orden y desplazan solo el cuerpo de la tabla. Miembros reutiliza menús de susurro/invitación con revalidación.
- Mapa organiza Ubicación/Estado/Llamados y permite al autor gestionar invitaciones de solicitantes vigentes. Permisos aclara creación y reglas de edición de eventos sin modificar su autorización.
- Opciones distingue prueba del archivo SFX y alerta completa. Botón nativo «Llamado a las Armas», marco metálico, espadas a ambos lados y escala del 50% al 150% guardada, en pasos de 5%.
- Componentes visuales por instancia y ciclo de vida compartido; consultas de ofertas, cupos y límite de mensajes unificados; estados de profesiones separados de los textos.
- Corregida la creación de FontString para botones vacíos que interrumpía la carga al construir Calendario.
- Trazabilidad de carga y ejecución apagada por defecto, controlada por /tartarodebug, con buffers/contadores limitados y reenvío de errores. Se retiran ventana, botones y ejecutor de pruebas guiadas; se conservan únicamente logs.
- Pruebas/simulaciones externas retirados por instrucción del propietario; sus documentos permanecen como historial. Verificación actual estática de sintaxis Lua 5.1, XML, caracteres, TOC y recursos. No equivale a validación completa dentro de Forever.
- Propuesta pendiente de revisión e integración explícita; sin merge automático, tag, Release, ZIP ni publicación en CurseForge.

## 0.1.60

Los llamados a las armas se silencian en mazmorras, campos de batalla y raids. Al entrar se cierra el cartel, se descarta cualquier aviso pendiente y se detiene el sonido del llamado.

## 0.1.59

- Mapa y minimapa distinguen a la hermandad fuera del grupo con aros huecos del color de clase. Al entrar a tu grupo o banda se usa el marcador nativo de WoW. La leyenda está en Mapa.

## 0.1.58

- El mapa del mundo y OpenMap muestran dos espadas cruzadas en la ubicación de cada llamado a las armas.
- En Buscar grupo, el organizador puede editar una búsqueda activa, incluido el lugar y los cupos por rol. Se conservan los anotados y el vencimiento original. Los cupos de una BG deben cubrir a quienes ya están anotados.
- Con un grupo o banda reunido para un llamado, los nuevos llamados de sus miembros se registran en el mapa sin repetir la ventana ni el sonido. Los avisos de otros miembros de la hermandad siguen apareciendo.

## 0.1.57

- El llamado a las armas comprueba al abrir y al confirmar que el personaje esté fuera de instancias. Si entra a una raid, BG o mazmorra con la ventana abierta, el llamado se bloquea. Como fantasma también se bloquea en ambos pasos.

## 0.1.56 — Versión estable

- El llamado admite personajes muertos antes de liberar espíritu. Como fantasma se bloquea tanto al abrir la confirmación como al enviarla.

- Ofertas sobre pedidos compartidos con solicitante desconectado, conservando autoría del fabricante, ID, fecha original y estado de copia.
- Fechas de publicación y caducidad visibles en pedidos de fabricación y donaciones.
- Purga automática por fecha, al cargar el contexto y cada minuto, de registros caducados y ofertas asociadas. Conserva cierres todavía necesarios y la retención anterior de treinta días de eventos/avisos.
- Pruebas simuladas de oferta con solicitante desconectado, recarga, reconexión y límite exacto de siete días. Pendiente de prueba manual; no cambia el estado del issue #6.

## 0.1.55 — prueba de replicación

- Caché y retransmisión de eventos e inscripciones con el mismo ID, aunque el creador esté desconectado y el miembro que conserva la copia no se haya anotado.
- Copias compartidas identificadas, sin sobrescribir datos confirmados ni suplantar acciones del autor. Los pedidos de fabricación compartidos siguen pendientes de confirmación directa para ofrecerse.
- Persistencia y retransmisión de pedidos y donaciones compartidos, con registros de cierre para evitar reactivaciones antiguas.
- Edición y eliminación de eventos limitadas a creador, líder y sublíderes, tanto en UI como en mensajes recibidos.
- Prueba local con entrega duplicada, recarga de datos, varios saltos entre miembros y 180 eventos. Pendiente de validación manual de esta versión en Forever; no resuelve ni cierra el issue #6.

## 0.1.54

- Buscar grupo: botón **Volver a publicar** para repetir el anuncio sin reiniciar vencimiento, participantes o cupos. Las BG anuncian los roles que aún faltan; las misiones conservan su enlace.
- Donaciones: creación exclusivamente desde **Buscar recetas → Materiales → Solicitar**, con el ingrediente visible y cantidad. Se retiran la entrada manual y el botón independiente; el listado y cierre se conservan.
- Se documenta la licencia elegida y el estado de procedencia de los recursos.
- Se preparan documentación de distribución y verificaciones del paquete. La publicación en CurseForge está aplazada.

## 0.1.53 — candidata de pruebas

- Issue #2: acceso exclusivo a una hermandad cuyo nombre sea exactamente `Tartaro`, en cualquier reino. Espera durante la carga de pertenencia y cierre del estado transitorio al salir, conservando los datos guardados.
- Issue #3: categoría **Quest (Misiones)** desde el diario, revalidación de la selección y enlace nativo en el anuncio de hermandad.
- Issue #4: solicitudes de donación por enlace o ingrediente, cantidad, cierre del propietario, vencimiento a siete días, persistencia de solicitudes recibidas y nombres de solicitantes en tooltips.
- Corrección de la lectura del tipo de vínculo de objetos para los filtros de recetas.

## 0.1.49–0.1.52 — base publicada

- Issue #1: categorías, destinos del cliente, necesidades numéricas y cupos por rol en búsquedas de BG.
- Correcciones de caracteres de botones y carga del selector de destinos.

El 19/11/2026 el propietario confirmó que las pruebas manuales de #1–#4 pasaron en Forever con dos personajes. Se registra como confirmación del usuario, sin atribuir al agente ejecución real ni un build no capturado. El ajuste final de la entrada de donaciones pasó las pruebas locales con APIs simuladas. #5 permanece abierto y CurseForge aplazado.
