<script lang="ts">
	// Balón de adorno. Toma el color de donde esté y, si gira, lo hace muy despacio.
	let { gira = false }: { gira?: boolean } = $props();
</script>

<svg
	class:gira
	viewBox="0 0 64 64"
	fill="none"
	stroke="currentColor"
	stroke-width="2"
	stroke-linejoin="round"
	aria-hidden="true"
>
	<circle cx="32" cy="32" r="29" />
	<path d="M32 13.5 42.5 21l-4 12.3h-13L21.5 21z" fill="currentColor" stroke="none" opacity="0.9" />
	<path d="m32 13.5-10.5 7.4M32 13.5 42.5 21m-4 12.3 7.8 10.5M25.5 33.3 17.7 43.8M32 13.5V3.2" />
	<path d="M21.5 21 10 17.4M42.5 21 54 17.4M45.8 43.8l3.6 11M17.7 43.8l-3.6 11M38.5 33.3l.3.1M25.5 33.3 22 48.7l10 6.4 10-6.4-3.5-15.4" />
</svg>

<style>
	svg {
		width: 100%;
		height: 100%;
	}
	.gira {
		animation: rodar 26s linear infinite;
	}
	@keyframes rodar {
		to {
			transform: rotate(360deg);
		}
	}
	@media (prefers-reduced-motion: reduce) {
		.gira {
			animation: none;
		}
	}
</style>
