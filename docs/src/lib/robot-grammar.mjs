// Gramática TextMate mínima para destacar Robot Framework nos blocos de código.
// O Shiki não traz uma; isto cobre o que aparece nos guias.
export default {
	name: 'robotframework',
	scopeName: 'source.robotframework',
	aliases: ['robot'],
	patterns: [
		{ name: 'comment.line.robot', match: '(^|\\s)#.*$' },
		{ name: 'entity.name.section.robot', match: '^\\*{3}\\s*[^*]+?\\s*\\*{3}' },
		{ name: 'keyword.control.setting.robot', match: '\\[(Documentation|Tags|Setup|Teardown|Template|Timeout|Arguments|Return)\\]' },
		{ name: 'keyword.control.setting.robot', match: '^(Library|Resource|Variables|Documentation|Suite Setup|Suite Teardown|Test Setup|Test Teardown|Test Tags|Test Template)(?=\\s{2,}|\\t|$)' },
		{ name: 'variable.other.robot', match: '[$@&%]\\{[^}]*\\}' },
		{ name: 'constant.numeric.robot', match: '(?<=\\s{2}|\\t)-?\\d+(\\.\\d+)?(?=\\s{2}|\\t|$)' },
		{ name: 'entity.name.function.robot', match: '^[^\\s#*].*$' },
		{ name: 'support.function.robot', match: '(?<=^\\s{2,}|^\\t)(?!\\.\\.\\.)[^\\s$@&%#][^\\t]*?(?=\\s{2,}|\\t|$)' },
		{ name: 'punctuation.separator.continuation.robot', match: '^\\s*\\.\\.\\.' },
	],
};
