// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';

export default defineConfig({
	// GitHub Pages: https://wranglerdev.github.io/m3270-agents/
	site: 'https://wranglerdev.github.io',
	base: '/m3270-agents',
	integrations: [
		starlight({
			title: 'm3270-agents',
			description: 'Testes de mainframe 3270 criados por agentes Copilot supervisionados.',
			defaultLocale: 'root',
			locales: { root: { label: 'Português', lang: 'pt-BR' } },
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/wranglerdev/m3270-agents' }],
			sidebar: [
				{ label: 'Introdução', link: '/' },
				{ label: 'Guia rápido', slug: 'guia-rapido' },
				{ label: 'Instalação corporativa', slug: 'instalacao' },
				{ label: 'Fluxo do agente', slug: 'fluxo-do-agente' },
				{ label: 'Simulador', slug: 'simulador' },
				{ label: 'Segurança', slug: 'seguranca' },
				{
					label: 'Referência',
					items: [
						{ label: 'CLI m3270', link: '/referencia/cli/' },
						{ label: 'Keywords Mainframe3270', link: '/referencia/keywords/' },
					],
				},
			],
		}),
	],
});
