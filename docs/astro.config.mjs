// @ts-check
import { defineConfig } from 'astro/config';
import starlight from '@astrojs/starlight';
import robot from './src/lib/robot-grammar.mjs';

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
			customCss: [
				'@fontsource-variable/inter',
				'@fontsource-variable/jetbrains-mono',
				'./src/styles/tema.css',
			],
			expressiveCode: {
				themes: ['github-dark-default', 'github-light'],
				shiki: { langs: [robot] },
				styleOverrides: {
					borderRadius: '0.5rem',
					borderColor: 'var(--m-border)',
					codeBackground: 'var(--m-card)',
					codeFontFamily: 'var(--sl-font-mono)',
					codeFontSize: '0.85rem',
					codeLineHeight: '1.65',
					uiFontFamily: 'var(--sl-font)',
					frames: {
						frameBoxShadowCssValue: 'none',
						editorTabBarBackground: 'var(--m-sunken)',
						editorActiveTabBackground: 'var(--m-card)',
						editorActiveTabIndicatorTopColor: 'var(--m-primary)',
						editorTabBarBorderBottomColor: 'var(--m-border)',
						terminalTitlebarBackground: 'var(--m-sunken)',
						terminalTitlebarBorderBottomColor: 'var(--m-border)',
						terminalBackground: 'var(--m-card)',
						inlineButtonBorder: 'var(--m-border)',
					},
				},
			},
			lastUpdated: false,
			social: [{ icon: 'github', label: 'GitHub', href: 'https://github.com/wranglerdev/m3270-agents' }],
			sidebar: [
				{
					label: 'Começar',
					items: [
						{ label: 'Introdução', link: '/' },
						{ label: 'Guia rápido', slug: 'guia-rapido' },
						{ label: 'Instalação corporativa', slug: 'instalacao' },
					],
				},
				{
					label: 'Guias',
					items: [
						{ label: 'Criar um teste com a IA', slug: 'guias/teste-com-ia' },
						{ label: 'Conectar ao host', slug: 'guias/conexao' },
						{ label: 'Explorar telas e dar contexto', slug: 'guias/explorar-e-contexto' },
						{ label: 'Depurar testes', slug: 'guias/debug' },
						{ label: 'Instalar o agente no VS Code', slug: 'guias/instalar-agente' },
					],
				},
				{
					label: 'Conceitos',
					items: [
						{ label: 'Ferramentas do agente', slug: 'ferramentas' },
						{ label: 'Fluxo do agente', slug: 'fluxo-do-agente' },
						{ label: 'Simulador', slug: 'simulador' },
						{ label: 'Segurança', slug: 'seguranca' },
					],
				},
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
