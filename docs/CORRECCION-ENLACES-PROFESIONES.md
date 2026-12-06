# Enlaces de profesiones mediante Mayús + clic — 05/12/2026

## Alcance y causa comprobada

Proyecto Tartaro, rama local `mejora-pve-pvp-social`, base 0.2.3 (`40979a0`). El usuario solicita corregir e instalar localmente, sin publicación.

En la lista izquierda, `recipeRow` solo seleccionaba la receta y refrescaba el detalle. Las filas `recipeDetail` eran frames con tooltip, sin manejador de clic. `A.professionItem` consultaba GetItemInfo pero descartaba su enlace. Esto explica la ausencia de una ruta para insertar enlaces desde los controles señalados; no es una reproducción ejecutada dentro de WoW.

## Corrección

- `Professions.lua`: expone el enlace como quinto resultado de la consulta existente. Conserva los cuatro resultados anteriores, la carga de información y sus límites de petición.
- `UI.lua`: una función compartida atiende clic izquierdo con el modificador nativo `CHATLINK` (Mayús en la asignación habitual) e inserta el enlace mediante `ChatEdit_InsertLink`.
- La lista izquierda conserva el clic normal de selección. El clic modificado inserta el enlace sin seleccionar otra receta ni reiniciar el scroll.
- Las filas de detalle pasan a Button y comparten ese manejador: objeto fabricado y materiales. Los controles Solicitar/Susurrar conservan sus callbacks propios.
- Cuando una receta no produce objeto (item 0), utiliza el enlace de hechizo que ofrezca el cliente. No inventa enlaces de objeto, nombres o recetas.
- Al reutilizar filas se actualizan sus identificadores y se limpian al ocultarse. No se guarda un enlace antiguo en el control.
- Si falta información, informa para volver a intentar. Ajuste posterior solicitado por el usuario: si hay entrada de chat activa, inserta el enlace en ella; si no, abre la entrada con `ChatFrame_OpenChat(link)`. No envía automáticamente ni fuerza un canal o destinatario. No vacía el texto de una entrada ya activa.

No se copió el código de la interfaz de profesiones del personaje. Se contrastó el uso de las APIs con el addon instalado ForeverDungeonJournal; no se añadieron dependencias ni se copiaron sus implementaciones.

## Verificación realizada

- 19 módulos compilados con LuaJIT compatible Lua 5.1 (biblioteca local de OBS), sin ejecutar código del addon ni APIs de WoW.
- Revisión directa de reutilización, claridad, eficiencia y alcance: consulta existente, un único manejador, sin timers, cachés nuevas, protocolo o cambios de permisos.
- Revisados consumidores de `A.professionItem`, eventos de los controles y ciclo de reutilización de filas. Los primeros cuatro resultados conservan su significado.
- XML, TOC, 7 referencias literales de recursos y diff comprobados. Instalados UI.lua, Professions.lua y CHANGELOG.md; 40 archivos coincidentes por SHA256, sin extras. El resultado también se registra en el maestro.

Estas comprobaciones no validan la ejecución dentro de Forever. No se crearon simuladores ni pruebas automatizadas externas.

## Prueba manual pendiente del usuario

1. Recargar la interfaz para cargar los dos Lua corregidos. No hay módulos nuevos ni cambio del TOC.
2. Abrir Profesiones → Buscar recetas y seleccionar una receta con objeto y materiales, por ejemplo la indicada en la captura.
3. Con el chat cerrado, usar Mayús izquierdo + clic izquierdo por separado en receta, objeto y materiales: debe abrir la entrada con el enlace correspondiente, sin enviarlo. Repetir con el chat abierto y un texto previo: debe insertar el enlace sin borrar ese texto y conservando canal/destinatario.
4. Con otro resultado seleccionado, probar Mayús + clic sobre una receta diferente de la lista: debe enlazarla sin cambiar el detalle seleccionado. El clic normal debe continuar seleccionándola.
5. Cambiar receta, página y sección; repetir para comprobar que no aparecen enlaces de filas anteriores. Probar también una receta de encantamiento sin objeto fabricado: debe ofrecer el enlace de hechizo si el cliente lo proporciona.
6. Verificar que Solicitar abre su formulario y Susurrar conserva su comportamiento normal. Revisar que los tooltips sigan correspondiendo al objeto.
7. Si todavía faltan datos, debe informar para reintentar. Con el chat cerrado y enlace disponible no debe exigir abrirlo manualmente: debe abrir la entrada con el enlace. Ninguna variante debe enviar anuncios, fabricar objetos o crear solicitudes.

## Ajuste posterior: apertura automática

El usuario reportó que la versión anterior exigía abrir el chat. Se sustituye ese aviso por la bifurcación nativa entrada activa/inactiva. El addon Questie instalado usa las mismas APIs; el [código de chat de Blizzard publicado en su espejo](https://github.com/Gethe/wow-ui-source/blob/live/Interface/AddOns/Blizzard_ChatFrameBase/Shared/ChatFrameUtil.lua) también distingue insertar en entrada activa de abrirla con el enlace. Esta referencia no acredita ejecución de la variante del cliente Forever.

La apertura automática queda pendiente de prueba manual después de actualizar la instalación. No se añaden timers, mensajes automáticos, cambios de versión ni nuevos módulos.

Si el usuario personalizó el modificador CHATLINK, el código respeta esa configuración nativa. La garantía de clics reales, datos de enlaces y compatibilidad con otros addons depende de la prueba en el cliente.
