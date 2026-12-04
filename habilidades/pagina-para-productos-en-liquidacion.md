---
name: "pagina-para-productos-en-liquidacion"
description: "Crea o actualiza la página para clientes de Nanis (cliente.html, Combo Navideño) donde escogen 1 o 2 sandalias por talla, altura y color, con descarga y envío por WhatsApp."
---

# Página para clientes de Nanis (Combo Navideño)

Página dinámica para clientes, móvil primero, publicada en el repo de GitHub `agustingciro-ops/Inventario-Nanis` como `cliente.html`.
Enlace: https://agustingciro-ops.github.io/Inventario-Nanis/cliente.html
Acceso directo anclado en claude.ai: artefacto "Combo Navideño Nanis".

IMPORTANTE: la página NO debe decir "liquidación" en ninguna parte (ni en textos, ni en la descripción, ni en la imagen que se descarga).

## Instrucción de la usuaria (actualizada el 4 dic 2026)

Con la información de la base de datos de inventario, crear una página dinámica donde los clientes vean, en este orden:

1. **Portada "Combo Navideño"** con decoración navideña: etiqueta "🎄 Combo Navideño", luces de colores que titilan, 🎄 y 🎁, franja con los colores de Colombia y el saludo "¡Hola! ¿Estás lista para escoger tus sandalias 100% colombianas de Nanis?". Debajo, las dos ofertas en tarjetas:
   - 2 unidades (sandalias o tenis) por **$99** dólares, envío incluido.
   - 2 unidades (sandalias o tenis) + blusa sorpresa por **$119** dólares, envío incluido.
   Luego 3 fotos al azar de sandalias en stock y el botón **Continuar**.
2. **Selecciona tu talla**: botones interactivos 5, 6, 7, 8, 9, 10.
3. **Altura**: **Flat** (planas), **3 cm**, **6 cm**, **12 y 14 cm** (variante Plataformas) y **Tenis**. Cada botón lleva una FOTO REAL de una sandalia de esa altura (no un dibujo), con la altura sobre la foto y "Ejemplo: [modelo]", para que vean qué altura les gusta:
   - Flat → Mireyas Flat Red (Mireya flat roja)
   - 3 cm → Yera 3cm (si no tiene foto, Bianca – Beige)
   - 6 cm → Mireyas 6cm Multicolor (Mireya dorada multicolor). La Mireya 6 cm se usa SOLO como foto de ejemplo; en los resultados sigue oculta (ver "Productos ocultos"). Si no tiene foto, Luna 6cm.
   - 12 y 14 cm → Doris Traditional (si no, Lucero)
   - Tenis → Brown 2.0 (la foto se sigue usando aunque no tenga stock disponible)
   Si ninguna tiene foto, usar la primera del grupo con foto; un dibujo SVG queda solo como último respaldo.
4. **Modelos**: mostrar las sandalias que corresponden a lo escogido. La clienta puede escoger **1 o 2** como máximo ("Escoge tus sandalias — Puedes escoger 1 o 2"; `MAX_PICKS = 2`). Tocar marca o desmarca (borde rojo y ✓). Si el modelo tiene 2 colores o más, se abre la pantalla de colores (solo colores disponibles) y el botón "Agregar a mi selección" la agrega y vuelve a la lista. Barra fija abajo con miniaturas, "Llevas N de 2" y botón "Ver mi selección". Al escoger la segunda pasa directo al resumen; si intenta una tercera, le pide quitar una.
5. **Resumen**: "¡Felicitaciones! Has escogido 2 sandalias" (o "la sandalia" si es una), lista con foto, nombre, talla · altura · color y una ✕ para quitar. Recuadro del combo: con 2, "¡Aplica para el Combo Navideño!" con las dos ofertas; con 1, invita a agregar otra. Frase corta navideña según cuántas escogió.
6. Botones **Descargar**, **WhatsApp**, **+ Agregar otra sandalia** (solo si lleva 1; vuelve a alturas con la misma talla) y **Escoger otra** (empieza de nuevo y borra la selección; a la usuaria le gusta así, no cambiarlo).

**Botón Atrás**: "← Atrás" arriba a la IZQUIERDA (logo Nanis a la derecha) y además un botón rojo "← Atrás" FLOTANTE abajo a la izquierda, fijo (no se esconde al bajar). Cuando aparece la barra de selección, el flotante se sube para no quedar tapado. En la portada no se muestran. El aviso flotante ("X agregada") va más arriba para no taparlo.

**Nieve**: copos cayendo durante todo el recorrido (canvas fijo encima, sin bloquear toques; no se muestra si el teléfono tiene "reducir movimiento"). Se hace con el mismo código de la página, sin conectar otras apps.

## Productos ocultos en el combo

- Lista `OCULTAR` en la página: modelos que se venden aparte y NO deben salir como resultado (ni en modelos, ni en fotos de portada, ni en los conteos por talla o altura). El dashboard de inventario no cambia.
- Actualmente: **Mireya 6 cm, todos los colores** (`/^Mireyas 6cm/`). Mireya Flat SÍ sigue en el combo.
- Si la usuaria pide ocultar otro modelo, agregarlo a esta lista.

## Fuente de datos (dinámica)

- La página NO lleva datos fijos: al abrir, hace `fetch('index.html')` (el dashboard de inventario del mismo repo) y extrae el objeto `const D = {...};` que está antes de `;\nconst COLORS`.
- `D.items[nombre] = {var, full, sizes:{'5':n,...}, total}`; `D.img[nombre]` = id de la foto en el CDN de TikTok; `D.corte` = hora del corte.
- URL de foto: `https://p16-oec-general-useast5.ttcdn-us.com/tos-useast5-i-omjb5zjo8w-tx/<id>~tplv-fhlh96nyum-resize-jpeg:600:600.jpeg` (permite CORS, sirve para dibujar en canvas).
- Así la página muestra el inventario actualizado cada vez que se corre la habilidad del dashboard (que reemplaza index.html conservando `D.img`, incluso de modelos que hoy no tienen stock). No hay que subir el inventario aparte. El dashboard ya cuenta el disponible real (en stock Davenport − reservado).

## Reglas de agrupación

- La altura sale de la variante del dashboard: Flats y Chinas → Flat; Mireyas Flat → Flat; Mireyas 6cm → 6 cm (pero oculta, ver arriba); 3CM → 3 cm; 6CM → 6 cm (incluye Hailey); Plataformas (incluye Cristi 10cm, Doris 3 en 1 14cm) → 12 y 14 cm; Tenis → Tenis. Si un producto cambia de variante en el dashboard, aquí cambia solo.
- Modelo y color: nombres "Modelo – Color" se separan por " – "; "Mireyas 6cm X" / "Mireyas Flat X" → modelo Mireyas, color X; "Doris Gold/Red/Black" y "Sol Silver/Gold" → modelo Doris/Sol con ese color. Quitar sufijos Flats/6cm/3cm/10cm/14cm del nombre mostrado.
- Mostrar solo modelos y colores con stock > 0 en la talla escogida. Tallas o alturas sin modelos se muestran apagadas ("Agotada").
- Etiqueta "¡Últimos pares!" si el modelo tiene 2 pares o menos en esa talla.
- Colores en español (Black→Negro, Gold→Dorado, Silver→Plateado, Off white→Blanco hueso, etc.).

## Diseño

- Móvil primero, botones grandes, base cálida (crema/terracota) con acentos navideños (rojo, verde, dorado), franja con colores de Colombia, modo claro y oscuro.
- Barra de progreso de pasos.
- Pie: "Inventario actualizado: [corte]".

## Descargar y WhatsApp

- Descargar: tarjeta PNG 1080×1350 generada en canvas: marca Nanis, fotos de las 1 o 2 sandalias escogidas con nombre y talla · altura · color, frase, y abajo "🎄 COMBO NAVIDEÑO 🎄" con "2 unidades $99 · 2 unidades + blusa sorpresa $119 · envío incluido". Nunca "EN LIQUIDACIÓN".
- WhatsApp: debe ser fácil enviar la FOTO. Si `WHATSAPP_NUMERO` está vacío y el navegador permite compartir archivos, abrir el menú de compartir con la imagen y el texto (lista de sandalias escogidas). Si no, abrir `https://wa.me/<WHATSAPP_NUMERO>?text=...` con el resumen y los enlaces de las fotos.
- Pendiente de la usuaria: número de WhatsApp de la tienda (código de país, sin + ni espacios) para fijarlo en `WHATSAPP_NUMERO`.

## Publicación

- Guardar en el repo `agustingciro-ops/Inventario-Nanis`, rama main, siempre el mismo archivo `cliente.html` (reemplazarlo, nunca crear otro), para que el enlace no cambie.
- Si no hay acceso por API a GitHub (push rechazado), usar el navegador ya conectado a github.com: abrir `github.com/agustingciro-ops/Inventario-Nanis/edit/main/cliente.html` (o `/new/main?filename=cliente.html` si no existe), aplicar los cambios en el editor (CodeMirror: `document.querySelector('.cm-content').cmTile.view.dispatch(...)`), verificar con un SHA-256 que el contenido es idéntico al archivo local probado, y "Commit directly to main".
- Probar en vista móvil antes y después de publicar: talla → altura (las fotos de ejemplo cargan) → escoger 2 modelos → color → resumen, que Mireya 6 cm no aparezca en resultados, y que la tarjeta PNG se genere con fotos.
- Guardar también una copia en la carpeta de Descargas de la usuaria.
- Copia de respaldo de esta habilidad: `habilidades/pagina-para-productos-en-liquidacion.md` en el mismo repo.
