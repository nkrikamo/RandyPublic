# C11 · Comunicación A · Insumos por plano

Copia de trabajo. No equivale a una autorización para publicar ni a un proyecto de edición completo.

Empieza en `indice.json`: cada ficha usa el ID nativo del plano y el número sólo ordena la lectura. Resuelve sus rutas desde el JSON del plano. El PNG de fondo está una sola vez; la ilustración RGBA es el recorte original sin cambios, no la placa de intercambio ni una miniatura. Todas las coordenadas son píxeles de un lienzo 1280×720 (origen arriba a la izquierda). El tamaño de cada ilustración es el tamaño de su PNG.

La voz A es sintética, generada con el preset F4 de Supertonic 2. Está en WAV PCM mono 44,1 kHz, 16 bits, cortada por muestras del archivo maestro. Los rangos son semiabiertos; las pausas originales pertenecen al final de cada clip que las tiene. Al concatenar el PCM de las 13 pistas en orden se recupera exactamente el PCM maestro. El ZIP no repite el maestro. Los milisegundos son un cotejo técnico redondeado, no anclas de palabras aprobadas; los cuadros a 30 fps son las fronteras del intercambio, no del audio.

Cada `ilustracion.svg` editable se enlaza por el mismo ID y tiene su propia huella. Contiene sólo el grupo original de la ilustración en el lienzo completo 1280×720, con posición ya aplicada; no se le vuelve a sumar el desplazamiento del PNG recortado. No reemplaza el PNG exacto automáticamente. Cada plano conserva la locución literal vigente de Comunicación A en `locucion.txt`. No se incluyen textos de pantalla distintos de la locución, cartelas, fuentes tipográficas, otras variantes, notas, PowerPoint ni proyectos de edición.

Las huellas de todos los archivos de contenido están en `sha256sums.txt`; valida que el conjunto exacto de archivos y huellas coincida antes de reutilizarlo. Marca gráfica, ilustraciones y voz permanecen sujetas a revisión de derechos y autorización de difusión.
