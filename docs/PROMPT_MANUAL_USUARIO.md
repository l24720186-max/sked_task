# Encargo: manual de usuario de Sked & Task

Escribe el manual de usuario completo de la aplicación **Sked & Task** a partir de este documento. No tienes acceso a la app ni a su código: todo lo que necesitas está aquí.

## 1. Datos de portada

<!-- Llena estos datos antes de enviar el archivo. -->

- Aplicación: Sked & Task
- Versión: 1.0.0
- Autor(es):
- Escuela:
- Materia o proyecto:
- Fecha:
- Contacto para dudas:

Si algún dato está vacío, escribe `[POR CONFIRMAR]` en su lugar.

## 2. Cómo debes escribirlo

**Lector:** estudiantes sin conocimientos técnicos que abren la app por primera vez.

**Reglas**
1. Escribe en español de México, de "tú", con frases cortas.
2. Usa solo la información de este documento. No inventes botones, funciones ni pantallas. Si te falta un dato, escribe `[POR CONFIRMAR]`.
3. Los textos entre « » son los que aparecen en la app. Cópialos exactamente, incluidas las mayúsculas, y ponlos en **negritas** sin las comillas « ».
4. Explica cada tarea con pasos numerados: una acción por paso y, al final, qué debe ver el usuario.
5. No uses términos de programación. Si mencionas "archivo .json", explica que es el archivo donde se guarda la copia de seguridad.
6. Destaca con "Importante" lo que pueda causar pérdida de datos y con "Consejo" las recomendaciones.
7. Donde ayude una imagen, deja un espacio como `[CAPTURA: pantalla Tareas con dos tareas de ejemplo]`. La sección 12 trae la lista sugerida.
8. Aclara cuándo algo cambia entre celular y computadora.

**Estructura del manual**
1. Portada
2. Índice
3. Qué es Sked & Task y qué puedes hacer
4. Primeros pasos
5. Conoce la pantalla: pestañas, botones y gestos
6. Materias
7. Horarios y asistencia
8. Tareas
9. Notas
10. Ajustes: tema y recordatorios
11. Respaldos y cuidado de tus datos
12. Preguntas frecuentes
13. Solución de problemas
14. Glosario breve

Entrega el manual completo en Markdown, sin comentarios tuyos antes ni después. Si no cabe en una respuesta, detente al final de un capítulo y continúa cuando te lo pida.

## 3. Ficha de la aplicación

- Sirve para organizar en un solo lugar materias, horario de clases con asistencia, tareas y notas.
- No requiere cuenta ni contraseña, y funciona sin internet.
- Los datos se guardan automáticamente en el dispositivo. No se sincronizan entre dispositivos: para pasarlos a otro se usa un respaldo.
- Está pensada para celular, computadora y navegador web. Algunas funciones dependen del dispositivo (ver sección 10).
- Al abrirla aparece una animación breve con el logo (un calendario con una marca de verificación), el nombre y la frase «Tu semestre, en orden».

## 4. Elementos comunes

**Pestañas inferiores, en este orden:** «Horarios», «Tareas», «Notas», «Materias» y «Ajustes». La app abre en «Horarios».

**En celular (pantalla angosta)**
- Horarios, Tareas, Notas y Materias tienen arriba un selector con dos vistas: la lista y «Resumen».
- El botón para agregar es grande y está abajo a la derecha. Solo aparece en la vista de lista, no en «Resumen».

**En computadora o pantalla ancha**
- La lista y el resumen se ven al mismo tiempo, uno junto al otro.
- El botón para agregar está arriba a la derecha.

**Tarjetas (materias, clases, tareas, notas y carpetas)**
- Deslizar a la derecha muestra «Editar» (en carpetas, «Renombrar»).
- Deslizar a la izquierda muestra «Eliminar».
- También hay iconos: lápiz para editar y bote de basura para eliminar. Las notas solo tienen el bote; se editan al tocarlas. Las carpetas usan un menú de tres puntos.
- Tocar una tarea, clase o nota abre su edición. Tocar una carpeta la abre. Tocar una materia no hace nada: se edita con el lápiz o deslizando.
- Eliminar siempre pide confirmación con «Cancelar» y «Eliminar». Lo eliminado no se puede recuperar, salvo desde un respaldo anterior.

**Listas vacías:** muestran un mensaje y, en la mayoría de los casos, un botón para crear el primer elemento.

## 5. Primeros pasos recomendados

1. Registrar las materias. Las clases, tareas y notas necesitan una.
2. Agregar las clases al horario.
3. Agregar tareas.
4. Activar los recordatorios (Android e iOS).
5. Crear un primer respaldo.

## 6. Materias

Título de la pantalla: «Gestión de Materias». Vistas en celular: «Materias» y «Resumen».

**Agregar una materia**
1. Tocar «Agregar Materia». Se abre «Nueva Materia».
2. Escribir «Nombre de la materia» (obligatorio).
3. Escribir «Nombre del docente / profesor» (opcional).
4. Elegir uno de 8 colores en «Selecciona un color:».
5. Elegir uno de 8 iconos en «Selecciona un icono:».
6. Tocar «Crear». Para salir sin guardar, «Cancelar».

Si el nombre está vacío, «Crear» no hace nada.

**Editar:** lápiz o deslizar a la derecha; se abre «Editar Materia» y se confirma con «Guardar».

**Agregar una tarea desde la materia**
1. Tocar el icono de marca de verificación con un signo más en la tarjeta.
2. Llenar «Título de la tarea» y, si se quiere, «Descripción (opcional)».
3. Elegir «Fecha de entrega». Propone el día siguiente.
4. Tocar «Guardar Tarea».

**Resumen («Panel de Materias»)**
- «Resumen de Materias»: cuántas tienen actividad («Con actividad») y cuántas no («Sin actividad»). Una materia tiene actividad si hay al menos una tarea o clase con su nombre.
- «Distribución de Actividades»: gráfica con el número de tareas y clases de cada materia.

**Importante, debe quedar claro en el manual**
- **Cambiar el nombre** de una materia no actualiza las tareas ni las clases ya creadas: conservan el nombre anterior. Hay que editarlas una por una y elegir la materia con su nuevo nombre. Las notas sí siguen ligadas.
- **Eliminar** una materia no elimina sus tareas, clases ni notas. Se recomienda borrar o cambiar de materia lo relacionado antes de eliminarla.

## 7. Horarios y asistencia

Título: «Horarios de Clase». Vistas en celular: «Horarios» y «Resumen».

**Consultar:** arriba se elige el día, de lunes a domingo. Al abrir se muestra el día actual; en fin de semana, el lunes. Cada tarjeta muestra hora, duración, materia, profesor y aula, ordenadas por hora.

**Agregar una clase**
1. Tocar «Agregar Bloque». Se abre «Agregar Clase / Horario».
2. Elegir la «Materia». Si no existe, el botón «+» abre «Nueva Materia Rápida», que se confirma con «Guardar».
3. En «Repetir los días:», marcar uno o varios días. El botón «Lun - Vie» marca los cinco de una vez.
4. Elegir «Inicio» y «Fin».
5. Escribir «Aula / Salón (ej. Edificio B-201)» y «Docente / Profesor» (opcionales). Si la materia tiene docente registrado, se llena solo al elegirla.
6. Tocar «Guardar Horario». Con varios días marcados, el botón dice «Guardar en N días», donde N es la cantidad.

Se crea una clase independiente por cada día: editar o eliminar una no cambia las demás.

**Mensajes posibles**
- «Selecciona una materia»
- «Selecciona al menos un día»
- «La hora de fin debe ser posterior a la de inicio»

**Editar:** se abre «Editar Clase / Horario», con un solo «Día de la semana», y se confirma con «Actualizar Horario».

**Registrar asistencia**
- En la tarjeta, tocar «+ Asistí» o «+ Falté». Cada toque suma uno.
- Para corregir un error, abrir la clase y usar los botones − y + de «Control de Asistencia», o «Reiniciar» para volver a cero. Después hay que tocar «Actualizar Horario» para guardar.

**Resumen («Control de Asistencia»)**
- «Porcentaje de Asistencia» y «Relación de Asistencia», sumando todas las clases. No hay porcentaje por materia.
- Con 80 % o más aparece «¡Excelente asistencia!». Por debajo de 80 % aparece una alerta. El 80 % es fijo; cada escuela puede pedir otro mínimo.

## 8. Tareas

Título: «Mis Tareas». Vistas en celular: «Tareas» y «Resumen».

**Agregar una tarea**
1. Tocar «Agregar Tarea». Se abre «Nueva Tarea».
2. Escribir «Título de la tarea» (obligatorio) y «Descripción» (opcional).
3. Elegir la «Materia» (obligatoria). El botón «+» permite crear una.
4. En «Repetir tarea», elegir «Sin repetición», «Diariamente», «Semanalmente» o «Mensualmente».
5. Elegir «Fecha de entrega». Propone el día actual. No se puede indicar una hora.
6. Tocar «Crear Tarea».

**Editar:** se abre «Editar Tarea» y se confirma con «Guardar Cambios».

**Completar:** tocar la casilla de la izquierda. El título queda tachado. Tocarla otra vez la marca como pendiente.

**Tareas repetidas:** al completar una, se crea automáticamente la siguiente con la nueva fecha (un día, una semana o un mes después). No se crean por adelantado. Si se desmarca la tarea original, la nueva no se borra.

**Filtrar**
- Por estado: «Todas», «Pendientes» o «Completadas».
- Por materia: solo aparecen las materias que ya tienen tareas.
- Por fecha: «Todas las fechas», «Para hoy», «Esta semana» (de lunes a domingo) o «Seleccionar una fecha específica...».
- Para quitar los filtros, tocar el icono de embudo tachado, «Limpiar filtros». Si no hay resultados se muestra «Sin coincidencias» con el botón «Limpiar Filtros».

La lista sigue el orden en que se crearon las tareas, no el de entrega. Para ver lo más próximo conviene filtrar por fecha.

**Resumen («Panel de Rendimiento»)**
- «Avance General»: porcentaje de tareas completadas.
- «Comparativa Semanal»: tareas con entrega la semana pasada, comparadas con las de esta semana en adelante.

## 9. Notas

Título: «Notas Rápidas». Vistas en celular: «Apuntes» y «Resumen». Requiere al menos una materia.

**Crear una nota**
1. Tocar «Nueva Nota».
2. Elegir la materia.
3. Elegir una carpeta (opcional). Sin carpeta queda en «Notas sueltas».
4. Escribir el «Título» (obligatorio) y el contenido.
5. Activar «Marcar como importante» para que aparezca al inicio (opcional).
6. Tocar «Crear Nota» al final o «Guardar» arriba.

**Dar formato:** seleccionar texto y usar la barra: «Negrita», «Cursiva», «Subrayado», «Resaltar» y «Lista con viñetas».

**Editar:** tocar la nota; se abre «Editar Nota» y se confirma con «Guardar Cambios» o «Guardar».

**Marcar como importante desde la lista:** tocar el icono de chincheta. Las notas importantes van primero y después las modificadas más recientemente.

**Carpetas**
- Para crear una, elegir primero una materia en la fila de arriba. Entonces aparece «Nueva Carpeta». Con «Todas» seleccionado, el botón no se muestra.
- Escribir el nombre y tocar «Crear».
- Cada carpeta pertenece a una sola materia.
- Eliminar una carpeta no borra sus notas: pasan a «Notas sueltas».

**Buscar:** escribir en «Buscar notas…». Busca en el título y el contenido de todas las notas, sin importar la materia elegida.

**Resumen («Resumen de Apuntes»):** «Totales» de notas, carpetas y destacadas, y «Notas por Materia».

## 10. Ajustes

Título: «Configuración». Tiene tres opciones: «Tema visual», «Recordatorios» y «Datos y Almacenamiento».

### 10.1 «Tema visual»

- Modo: «Sistema» (igual que el dispositivo), «Claro» u «Oscuro».
- Color de acento: «Azul», «Índigo», «Turquesa», «Verde», «Ámbar», «Coral», «Rosa» o «Lavanda».
- El cambio se aplica al momento.

### 10.2 «Recordatorios»

Disponible solo en Android e iOS. Viene desactivado.

1. Entrar a «Recordatorios» y activar «Recordatorio del día anterior».
2. Aceptar el permiso de notificaciones.
3. Elegir la hora del aviso. Al inicio es a las 6:00 p. m.
4. Elegir el tono: «Sonido del sistema», «Solo vibración» o «Silencioso».
5. Tocar «Enviar notificación de prueba» para comprobarlo.

**Cómo funcionan**
- Llega un aviso el día anterior, con las tareas pendientes por entregar y las clases del día siguiente.
- Si al día siguiente no hay nada, no llega aviso.
- Puede llegar con unos minutos de diferencia.
- La app programa hasta 14 días hacia adelante. Conviene abrirla al menos una vez cada dos semanas.
- Si se negó el permiso aparece «Permiso de notificaciones denegado». Se activa en los ajustes del teléfono.

### 10.3 «Datos y Almacenamiento»

Muestra cuántas materias, clases, tareas y notas hay guardadas, y las opciones de respaldo de la sección 11.

## 11. Respaldos y cuidado de los datos

**Importante**
- Desinstalar la app, borrar sus datos o, en la versión web, borrar los datos del navegador puede eliminar la información.
- Se recomienda crear un respaldo con frecuencia, y siempre antes de cambiar de dispositivo, desinstalar o reiniciar el ciclo, y guardarlo fuera del dispositivo.
- El respaldo incluye materias, horarios con asistencia, tareas, carpetas y notas. **No** incluye el tema ni los recordatorios.
- El archivo no tiene contraseña: quien lo reciba puede leer su contenido.

**Crear un respaldo en celular**
1. Ir a «Ajustes» y abrir «Datos y Almacenamiento».
2. Tocar «Enviar archivo de respaldo».
3. Elegir dónde guardarlo o enviarlo, por ejemplo Drive, correo o WhatsApp.

**Crear un respaldo en computadora o web**
1. Ir a «Ajustes» y abrir «Datos y Almacenamiento».
2. Tocar «Exportar respaldo (.json)».
3. Elegir la carpeta, si se solicita, y guardar.

El archivo se llama como `sked_task_backup_20261202_0918.json`: fecha (2 de diciembre de 2026) y hora (09:18).

**Restaurar un respaldo**
1. Ir a «Ajustes» y abrir «Datos y Almacenamiento».
2. Tocar «Importar respaldo (.json)» y elegir el archivo.
3. Revisar el aviso «Restaurar Respaldo», que muestra la fecha del respaldo y cuántos elementos contiene.
4. Tocar «Reemplazar datos» para continuar o «Cancelar» para no cambiar nada.
5. Al terminar aparece «Respaldo restaurado con éxito».

**Importante:** restaurar **reemplaza** todos los datos actuales, no los combina. Si hay información que conservar, primero hay que crear un respaldo de ella.

**Abrir un respaldo tocando el archivo (solo Android)**
1. Tocar el archivo `.json` en la app donde esté guardado.
2. Si el teléfono pregunta con qué app abrirlo, elegir Sked & Task. Con la opción "Siempre", las próximas veces se abrirá directo. El texto de esa ventana depende del teléfono.
3. Revisar el aviso «Restaurar Respaldo» y elegir «Reemplazar datos» o «Cancelar».

Si el archivo no es un respaldo de la app, aparece «No se pudo abrir el archivo» y los datos no cambian.

**Pasar los datos a otro dispositivo:** crear un respaldo en el primero, enviarlo al segundo, instalar ahí Sked & Task y restaurarlo.

**Compartir un resumen como mensaje**
1. En «Datos y Almacenamiento», tocar «Compartir como mensaje».
2. Elegir qué incluir: «Materias», «Horario semanal», «Tareas pendientes» o «Notas importantes».
3. Revisar el texto y tocar «Copiar» o «Compartir».

Este mensaje es para leerse. No es un respaldo y no sirve para recuperar los datos.

**Empezar un nuevo ciclo escolar**
1. Crear un respaldo del ciclo que termina.
2. En «Datos y Almacenamiento», tocar «Reiniciar ciclo / Eliminar todo».
3. Leer el aviso y tocar «Continuar».
4. Confirmar con «Sí, eliminar todo» o salir con «No, cancelar».

**Importante:** borra todas las materias, horarios, asistencias, tareas, carpetas y notas. Solo se recuperan con un respaldo. El tema y la configuración de recordatorios se conservan.

## 12. Capturas sugeridas

Deben tomarse con datos de ejemplo, sin nombres reales, conversaciones ni notificaciones.

1. Animación de entrada con el logo
2. Materias con varias materias de ejemplo
3. Ventana «Nueva Materia»
4. Horarios con una clase y los botones «+ Asistí» y «+ Falté»
5. Formulario «Agregar Clase / Horario»
6. Resumen de asistencia
7. Tareas con una pendiente y una completada
8. Formulario «Nueva Tarea»
9. Tarjeta deslizada mostrando «Eliminar»
10. Notas con una carpeta y una nota
11. Editor de notas con la barra de formato
12. «Tema visual»
13. «Recordatorios»
14. «Datos y Almacenamiento»
15. Aviso «Restaurar Respaldo»
16. La misma pantalla en computadora, con lista y resumen juntos

## 13. Base para preguntas frecuentes y solución de problemas

Redacta estas respuestas con tus palabras, sin agregar datos.

| Duda o problema | Respuesta |
|---|---|
| ¿Necesito internet o una cuenta? | No. Solo se necesita internet para enviar un respaldo o mensaje por otra app. |
| ¿Mis datos se ven en otro dispositivo? | No automáticamente. Se pasan con un respaldo. |
| No veo el botón para agregar en el celular. | Se está en «Resumen»; hay que volver a la vista de lista. |
| No aparece «Nueva Carpeta». | Hay que elegir una materia y no estar dentro de una carpeta. |
| No encuentro una tarea. | Revisar los filtros y tocar «Limpiar filtros». |
| Cambié el nombre de una materia y mis clases siguen igual. | Es normal: hay que editar cada clase y tarea y elegir la materia de nuevo. |
| Me equivoqué al marcar asistencia. | Editar la clase, corregir el contador y tocar «Actualizar Horario». |
| No me llegan recordatorios. | Revisar que estén activados, el permiso de notificaciones, que haya algo al día siguiente y probar con «Enviar notificación de prueba». |
| «Recordatorios» aparece deshabilitado. | Solo funciona en Android e iOS. |
| Mi respaldo no se puede importar. | Debe ser el archivo `.json` original, sin modificar. Si está dañado o es de otra app, se rechaza y los datos actuales no cambian. |
| Al tocar el respaldo no aparece Sked & Task. | Abrirlo desde la app con «Importar respaldo (.json)». Tocar el archivo solo funciona en Android. |
| Borré algo por error. | Solo se recupera restaurando un respaldo anterior, lo que reemplaza todos los datos actuales. |

## 14. Lo que la app no hace

No menciones estas funciones como disponibles: cuentas de usuario, sincronización automática, respaldos automáticos, calificaciones, adjuntar fotos o archivos, hora de entrega en las tareas, recordatorios por tarea individual, trabajo en equipo ni papelera para recuperar lo eliminado.

## 15. Revisión final

Antes de entregar, comprueba que:
- Todos los capítulos de la estructura estén incluidos.
- Los nombres de los botones coincidan con este documento.
- Se advierta que restaurar reemplaza todos los datos.
- Se distinga entre celular y computadora donde corresponda.
- No haya funciones inventadas ni términos de programación.
