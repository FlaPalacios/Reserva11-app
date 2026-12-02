# Prompts para generar las imágenes de Reserva11

Reglas que valen para todas: sin ningún texto, letra ni número dentro de la imagen (los modelos los
deforman y además el texto va en HTML). Fondo plano o transparente, nunca degradés sucios. Paleta
cerrada a estos cuatro colores y sus mezclas:

- amarillo `#FFE01B`
- gris claro `#F0F0F0`
- café oscuro `#292424`
- negro `#171717`

Cuando la generes, pídela en PNG al tamaño más grande que te deje y me la dejas en
`assets-fv/imagenes/`. Yo la recorto, la comprimo a WebP y la meto en `src/lib/assets`.

---

## 1. El jugador con el celular (va en la portada)

Es la que pediste, inspirada en las dos referencias que mandaste: la mano con el celular reservando
y el calendario con el reloj. La diferencia es que aquí sí se ve al chico.

> Ilustración plana de estilo vectorial con una influencia sutil de anime deportivo japonés
> (referencia: Aoashi), línea limpia y sombreado en bloques planos, sin degradés.
> Un jugador de fútbol joven, latinoamericano, de unos veinte años, en tres cuartos de perfil,
> de pie y mirando hacia abajo a su celular que sostiene con las dos manos. Lleva camiseta
> deportiva amarilla, short oscuro y medias altas. Expresión tranquila, concentrada, media
> sonrisa. Un balón de fútbol apoyado en el piso junto a su pie derecho.
> Flotando al lado de su celular, dos tarjetas de interfaz muy simplificadas y sin texto: una
> cuadrícula de calendario con algunas casillas rellenas en amarillo y un reloj circular de
> manecillas. Las tarjetas son rectángulos redondeados de color gris muy claro con borde fino.
> Paleta limitada a amarillo #FFE01B, gris claro #F0F0F0, café oscuro #292424 y negro #171717,
> más tonos de piel naturales. Fondo transparente, o si no se puede, un fondo plano #F0F0F0 sin
> ningún elemento.
> Composición vertical, el personaje ocupa dos tercios del alto. Sin texto, sin letras, sin
> números, sin logos, sin marcas de agua.

**Importante:** si el modelo te mete letras dentro del calendario, vuelve a pedirla agregando al
final "las tarjetas de interfaz no llevan ningún texto, solo formas geométricas".

---

## 2. La cuarta cancha: la pequeña

Hoy tengo tres dibujos de cancha (5v5, 7v7 y 11v11) y la aplicación ya maneja cuatro tamaños:
pequeña, mediana, media grande y grande. Como la pequeña no existe, en el selector comparte el
dibujo con la mediana. Con esta la separamos.

Para que calce con las otras tres, **adjunta el archivo `assets-fv/imagenes/canchas/5v5.png`** (o el
que tengas) como referencia de estilo en el mismo mensaje.

> Dibujo de una cancha de fútbol vista desde arriba en perspectiva de tres cuartos, en el mismo
> estilo, mismo grosor de línea y mismo esquema de color que la imagen de referencia adjunta.
> Es una cancha pequeña, claramente más corta y angosta que la de referencia, con proporción
> casi cuadrada: una cancha de barrio para cuatro o cinco jugadores por lado. Dos arcos
> pequeños enfrentados, líneas blancas del campo, cerco perimetral oscuro y simple.
> Mismos colores que la referencia. Fondo transparente. Sin personajes, sin texto, sin números.

---

## 3. La laptop y el celular con el sistema (la que ibas a generar)

Va en la mitad derecha de la sección "En la compu y en el celular", que de momento es solo texto.

> Ilustración plana de estilo vectorial, línea limpia y colores en bloques planos, sin degradés
> ni sombras realistas.
> Una laptop abierta vista de tres cuartos y, delante y a su derecha, un celular parado en
> vertical, apoyado, ligeramente superpuesto a la laptop. En las dos pantallas se ve la misma
> interfaz muy simplificada y sin texto: una barra superior oscura, debajo una cuadrícula de
> casillas rectangulares redondeadas, la mayoría en gris claro y unas pocas rellenas en
> amarillo, y abajo un botón amarillo redondeado. En la pantalla del celular la cuadrícula es de
> tres columnas y en la de la laptop es de cinco columnas.
> Paleta limitada a amarillo #FFE01B, gris claro #F0F0F0, café oscuro #292424 y negro #171717.
> Fondo transparente. Composición horizontal. Sin texto, sin letras, sin números, sin logos.

---

## 4. Fondo para las secciones oscuras (opcional)

Las secciones "Cómo funciona" y "Cuánto cuesta" hoy son café plano. Un fondo muy discreto detrás
les daría profundidad sin quitarle protagonismo al texto. Si no te convence, la portada funciona
igual sin esto.

> Fotografía nocturna de una cancha de fútbol de grass sintético vacía, vista de lejos y en
> ángulo bajo, con los postes de luz encendidos al fondo. Imagen muy oscura y de bajo contraste,
> casi monocroma en tonos café oscuro y negro, con un solo acento cálido amarillo en las luces.
> Mucho espacio vacío y uniforme en la mitad superior para poder escribir encima. Sin personas,
> sin texto, sin marcas.
> Formato horizontal panorámico, mínimo 2000 px de ancho.

---

## Lo que no hace falta generar

El balón del logo, el dibujo del balón sobre césped de la página de error y la foto del atardecer
ya están y funcionan. La foto del celular con la plataforma dentro (el mockup real con capturas de
pantalla) conviene dejarla para cuando la aplicación esté terminada: ahí salen capturas de verdad,
no una ilustración.
