# Bitácora de reflexiones — Agente de Talleres

Una entrada breve por sesión de clase: qué se aprendió o qué costó más, escrita al cierre de cada
sesión. **No es la bitácora del curso** (esa la lleva el profesor, en `bitacora_sesiones_curso.csv`,
fuera de esta carpeta) — esta es la reflexión personal del estudiante sobre su propio proceso.

## 2026-08-20

Hoy entendí la diferencia entre declarar una variable con `let` y usarla sin declararla — el
`ReferenceError` dejó de sentirse aleatorio en cuanto vi que siempre es la misma causa: un nombre
que nunca definí.

## 2026-08-22

Me costó organizar las referencias visuales por tema en vez de por sitio de origen. Al principio
quería agruparlas por dónde las encontré, pero agruparlas por lo que inspiran (color, tipografía,
layout) tiene más sentido para el proyecto.

## 2026-09-18

Me costó entender por qué lo que agregaba en `gestion.html` no aparecía en `index.html`: cada
página carga su propia copia del array de `data.js`, así que sin algo que las conecte, los cambios
se quedan solo en esa pestaña. Aprendí a usar `localStorage` para que ambas páginas lean y escriban
el mismo estado. También terminé de entender la diferencia entre "crear" (agregar al final del
array) y "actualizar" (reemplazar por índice) armando el flujo de editar del CRUD.

## 2026-10-30

**Hasta aquí fue todo el proceso de login del proyecto** (`supabase-base/cliente.html`). Quedó
armado el registro con `db.auth.signUp()` + insert del perfil en `clientes_practca` usando el
mismo `id` de Auth, el inicio de sesión con `db.auth.signInWithPassword()`, los estilos modernos de
la página (`css/client.css`) y el botón de modo claro/oscuro (`js/theme.js`). El nombre de la tabla
en el código tiene que coincidir letra por letra con el de Supabase (`clientes_practca`).

## 2026-11-19

**El carrito de la galería ya vive en Supabase** (`supabase-base/galeria.html`). Agregar y quitar
productos escribe en `detalles_pedidos`, el carrito sobrevive a la recarga (un solo select anidado
`pedidos` + `detalles_pedidos`) y "Finalizar compra" llama a la función `confirmar_pedido` con
`db.rpc()`, usando la dirección y el teléfono que el cliente da al registrarse.
Lo que más me costó: no me dejaba agregar al carrito y el código estaba bien — **estaba en una
cuenta de admin**. `pedidos.cliente_id` es llave foránea a `clientes_practca`, así que un admin no
puede tener pedidos. Aprendí que las políticas RLS dicen *quién puede* hacer algo, pero la llave
foránea decide *si el dato tiene sentido*. También que un `update`/`delete` bloqueado por RLS no da
error: devuelve 0 filas, por eso se pide `.select()` y se revisa `data.length`.
