<!-- Dibujo de la constancia de Yape con una lupa sobre el número de operación: el jugador suele
     confundirlo con el código de seguridad o con el monto. No copia la aplicación de Yape, solo
     muestra en qué línea mirar. -->
<svg
	viewBox="0 0 210 170"
	width="210"
	height="170"
	role="img"
	aria-label="Dibujo de una constancia de Yape: el número de operación es la última línea, la de abajo."
>
	<defs>
		<clipPath id="r11-lupa"><circle cx="150" cy="98" r="46" /></clipPath>
		<g id="r11-operacion">
			<rect x="16" y="104" width="78" height="22" rx="6" fill="var(--color-sol)" />
			<text x="55" y="120" text-anchor="middle" font-size="11" font-weight="700" fill="var(--color-noche)">09042926</text>
		</g>
	</defs>

	<rect x="6" y="6" width="140" height="140" rx="10" fill="var(--color-blanco)" stroke="var(--bloque-hover)" stroke-width="2" />
	<text x="16" y="28" font-size="10" fill="var(--tenue)">Constancia de tu Yape</text>
	<line x1="6" y1="36" x2="146" y2="36" stroke="var(--bloque-hover)" stroke-width="2" />

	<rect x="16" y="48" width="74" height="7" rx="3.5" fill="var(--bloque-hover)" />
	<rect x="16" y="62" width="100" height="7" rx="3.5" fill="var(--bloque-hover)" />
	<rect x="16" y="76" width="56" height="7" rx="3.5" fill="var(--bloque-hover)" />

	<text x="16" y="99" font-size="9.5" fill="var(--color-cafe)">Nro. de operación</text>
	<use href="#r11-operacion" />

	<g clip-path="url(#r11-lupa)">
		<circle cx="150" cy="98" r="46" fill="var(--color-blanco)" />
		<g transform="translate(150 98) scale(1.6) translate(-55 -115)">
			<use href="#r11-operacion" />
		</g>
	</g>
	<circle cx="150" cy="98" r="46" fill="none" stroke="var(--color-noche)" stroke-width="3" />
	<line x1="183" y1="131" x2="200" y2="148" stroke="var(--color-noche)" stroke-width="5" stroke-linecap="round" />
</svg>
