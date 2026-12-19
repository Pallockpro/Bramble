// The same colours the Luau library uses, so the web preview matches the real window.

const rgb = (r, g, b) => [r, g, b];
const lerp = (a, b, t) => a.map((v, i) => Math.round(v + (b[i] - v) * t));
const BLACK = [0, 0, 0];
const WHITE = [255, 255, 255];

function dark(base, tint, text, sub, muted) {
	const at = (k) => lerp(base, tint, k);
	return {
		base, content: at(0.035), surface: at(0.065), surfaceHover: at(0.095), control: at(0.12),
		navActive: at(0.075), thumb: at(0.22), stroke: at(0.1), strokeStrong: at(0.175),
		text, sub, muted, light: false,
	};
}

function light(paper, ink, text, sub, muted) {
	const at = (k) => lerp(paper, ink, k);
	return {
		base: at(0.07), content: at(0.03), surface: paper, surfaceHover: at(0.035), control: at(0.11),
		navActive: at(0.13), thumb: lerp(paper, WHITE, 0.5), stroke: at(0.11), strokeStrong: at(0.19),
		text, sub, muted, light: true,
	};
}

export const themes = [
	{
		name: "Dark", pro: false,
		c: {
			base: rgb(22, 21, 20), content: rgb(29, 28, 26), surface: rgb(36, 34, 32), surfaceHover: rgb(43, 41, 38),
			control: rgb(49, 47, 44), navActive: rgb(38, 36, 34), thumb: rgb(72, 68, 63), stroke: rgb(45, 43, 40),
			strokeStrong: rgb(62, 59, 55), text: rgb(238, 234, 227), sub: rgb(170, 163, 153), muted: rgb(120, 114, 106),
			light: false,
		},
	},
	{
		name: "Light", pro: false,
		c: {
			base: rgb(234, 231, 226), content: rgb(244, 242, 238), surface: rgb(251, 250, 247), surfaceHover: rgb(243, 241, 236),
			control: rgb(224, 220, 213), navActive: rgb(218, 214, 207), thumb: rgb(252, 251, 248), stroke: rgb(223, 219, 212),
			strokeStrong: rgb(203, 198, 190), text: rgb(33, 30, 27), sub: rgb(96, 90, 83), muted: rgb(140, 134, 126),
			light: true,
		},
	},
	{ name: "Midnight", pro: true, c: dark(rgb(14, 16, 24), rgb(150, 170, 230), rgb(228, 232, 244), rgb(150, 158, 182), rgb(100, 108, 132)) },
	{ name: "Mocha", pro: true, c: dark(rgb(26, 20, 17), rgb(230, 190, 160), rgb(240, 228, 216), rgb(178, 160, 144), rgb(124, 110, 98)) },
	{ name: "Forest", pro: true, c: dark(rgb(15, 21, 17), rgb(170, 220, 180), rgb(226, 238, 228), rgb(150, 172, 156), rgb(104, 122, 108)) },
	{ name: "Ocean", pro: true, c: dark(rgb(12, 20, 24), rgb(150, 210, 225), rgb(224, 238, 242), rgb(146, 172, 180), rgb(98, 120, 128)) },
	{ name: "Plum", pro: true, c: dark(rgb(22, 15, 24), rgb(215, 170, 230), rgb(240, 228, 244), rgb(176, 154, 182), rgb(122, 104, 128)) },
	{ name: "OLED", pro: true, c: dark(rgb(0, 0, 0), rgb(255, 255, 255), rgb(236, 236, 236), rgb(160, 160, 160), rgb(110, 110, 110)) },
	{ name: "Paper", pro: true, c: light(rgb(252, 249, 242), rgb(60, 44, 28), rgb(40, 34, 28), rgb(104, 94, 82), rgb(150, 140, 128)) },
	{ name: "Frost", pro: true, c: light(rgb(246, 249, 252), rgb(30, 50, 80), rgb(24, 30, 38), rgb(86, 96, 110), rgb(134, 144, 158)) },
];

export const accents = [
	{ name: "Bramble", c: rgb(196, 82, 136), pro: false },
	{ name: "Apricot", c: rgb(236, 160, 90), pro: false },
	{ name: "Moss", c: rgb(136, 176, 96), pro: false },
	{ name: "Tide", c: rgb(90, 160, 210), pro: false },
	{ name: "Bone", c: rgb(210, 198, 176), pro: false },
	{ name: "Lilac", c: rgb(170, 140, 230), pro: true },
	{ name: "Ember", c: rgb(226, 96, 60), pro: true },
	{ name: "Mint", c: rgb(96, 200, 160), pro: true },
	{ name: "Gold", c: rgb(222, 176, 64), pro: true },
	{ name: "Sky", c: rgb(100, 170, 240), pro: true },
	{ name: "Coral", c: rgb(240, 120, 120), pro: true },
];

const css = (c) => `rgb(${c[0]} ${c[1]} ${c[2]})`;

// CSS custom properties for one theme + accent, applied to the preview window's root.
export function themeVars(theme, accent) {
	const c = theme.c;
	const onAccent = accent[0] * 0.299 + accent[1] * 0.587 + accent[2] * 0.114 > 170 ? BLACK : WHITE;
	return {
		"--w-base": css(c.base),
		"--w-content": css(c.content),
		"--w-surface": css(c.surface),
		"--w-surface-hover": css(c.surfaceHover),
		"--w-control": css(c.control),
		"--w-nav-active": css(c.navActive),
		"--w-thumb": css(c.thumb),
		"--w-stroke": css(c.stroke),
		"--w-stroke-strong": css(c.strokeStrong),
		"--w-text": css(c.text),
		"--w-sub": css(c.sub),
		"--w-muted": css(c.muted),
		"--w-accent": css(accent),
		"--w-on-accent": css(onAccent),
		"--w-shadow": c.light ? "0 30px 80px -20px rgb(0 0 0 / 0.35)" : "0 40px 100px -20px rgb(0 0 0 / 0.75)",
	};
}

export const swatch = css;
