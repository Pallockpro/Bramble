// Line icons on the same 24-unit grid the Luau library draws its glyphs on.

const P = {
	user: <><circle cx="12" cy="8" r="3.5" /><path d="M5.5 20a6.5 6.5 0 0 1 13 0" /></>,
	eye: <><path d="M2.5 12s3.5-6.5 9.5-6.5 9.5 6.5 9.5 6.5-3.5 6.5-9.5 6.5S2.5 12 2.5 12Z" /><circle cx="12" cy="12" r="2.8" /></>,
	keyboard: <><rect x="2.5" y="6" width="19" height="12" rx="2.5" /><path d="M6 10h.01M9.5 10h.01M13 10h.01M16.5 10h.01M8 14h8" /></>,
	settings: <><circle cx="12" cy="12" r="3" /><path d="M12 2.8v2.4M12 18.8v2.4M2.8 12h2.4M18.8 12h2.4M5.5 5.5l1.7 1.7M16.8 16.8l1.7 1.7M5.5 18.5l1.7-1.7M16.8 7.2l1.7-1.7" /></>,
	zap: <path d="M13 2.5 5 13.5h6l-1 8 8-11h-6l1-8Z" />,
	up: <path d="M6 14.5 12 8.5l6 6" />,
	star: <path d="m12 3.5 2.6 5.4 5.9.8-4.3 4.1 1 5.8L12 16.8l-5.2 2.8 1-5.8-4.3-4.1 5.9-.8L12 3.5Z" />,
	right: <path d="M4.5 12h15M14 6.5l5.5 5.5-5.5 5.5" />,
	minus: <path d="M6 12h12" />,
	x: <path d="M6.5 6.5l11 11M17.5 6.5l-11 11" />,
	chevron: <path d="m7 10 5 5 5-5" />,
	palette: <><path d="M12 3a9 9 0 1 0 0 18c1.2 0 1.8-.9 1.8-1.8 0-1.4-1.3-1.7-1.3-3 0-1 .8-1.7 1.8-1.7H17a4 4 0 0 0 4-4C21 6.4 17 3 12 3Z" /><circle cx="7.5" cy="11" r=".9" /><circle cx="10" cy="7" r=".9" /><circle cx="14.5" cy="7" r=".9" /></>,
	copy: <><rect x="8" y="8" width="12" height="12" rx="2.5" /><path d="M16 8V6a2 2 0 0 0-2-2H6a2 2 0 0 0-2 2v8a2 2 0 0 0 2 2h2" /></>,
	check: <path d="m5 12.5 4.5 4.5L19 7.5" />,
	plus: <path d="M12 5v14M5 12h14" />,
	move: <path d="M12 3v18M3 12h18M9.5 5.5 12 3l2.5 2.5M9.5 18.5 12 21l2.5-2.5M5.5 9.5 3 12l2.5 2.5M18.5 9.5 21 12l-2.5 2.5" />,
	pill: <><rect x="3" y="8" width="18" height="8" rx="4" /><path d="M8 12h8" /></>,
	layers: <><path d="m12 3.5 9 5-9 5-9-5 9-5Z" /><path d="m3 13 9 5 9-5" /></>,
	bell: <><path d="M6 16.5V11a6 6 0 0 1 12 0v5.5l1.5 1.5h-15L6 16.5Z" /><path d="M10 20.5a2 2 0 0 0 4 0" /></>,
	puzzle: <path d="M9 4.5a2 2 0 0 1 4 0V6h4v4h1.5a2 2 0 0 1 0 4H17v4.5H6V14h1.5a2 2 0 0 0 0-4H6V6h3V4.5Z" />,
	key: <><circle cx="7.5" cy="15.5" r="4" /><path d="m10.5 12.5 9-9M16.5 6.5 19 9M14 9l2 2" /></>,
	motion: <><path d="M3 12h4l2.5-6 5 12 2.5-6h4" /></>,
	berry: <><circle cx="12" cy="14.6" r="2.5" /><circle cx="16" cy="17" r="2.4" /><circle cx="12" cy="19.3" r="2.4" /><circle cx="8" cy="17" r="2.4" /><circle cx="8" cy="12.3" r="2.4" /><circle cx="12" cy="9.9" r="2.4" /><circle cx="16" cy="12.3" r="2.4" /></>,
	file: <><path d="M6 3.5h8l4 4v13H6v-17Z" /><path d="M14 3.5v4h4" /></>,
	loader: <><rect x="3.5" y="5" width="17" height="3" rx="1.5" /><rect x="3.5" y="10.5" width="12" height="3" rx="1.5" /><rect x="3.5" y="16" width="14" height="3" rx="1.5" /></>,
	home: <><path d="M4 10.5 12 4l8 6.5V20H4v-9.5Z" /><path d="M10 20v-5h4v5" /></>,
	resize: <path d="M20 14v6h-6M20 20l-7-7M4 10V4h6M4 4l7 7" />,
	save: <><path d="M5 4h11l3 3v13H5V4Z" /><path d="M8 4v5h7V4M8 20v-6h8v6" /></>,
	sound: <><path d="M4 9.5h3.5L12 5.5v13l-4.5-4H4v-5Z" /><path d="M15.5 9a4 4 0 0 1 0 6M18 6.5a7.5 7.5 0 0 1 0 11" /></>,
	sparkles: <><path d="M11 4l1.6 6.4L19 12l-6.4 1.6L11 20l-1.6-6.4L3 12l6.4-1.6L11 4Z" /><path d="M19 2.5v4M17 4.5h4" /></>,
	github: <path d="M12 2.8a9.2 9.2 0 0 0-2.9 17.9c.5.1.6-.2.6-.4v-1.6c-2.6.6-3.1-1.1-3.1-1.1-.4-1.1-1-1.4-1-1.4-.8-.6.1-.6.1-.6.9.1 1.4 1 1.4 1 .8 1.4 2.2 1 2.7.8.1-.6.3-1 .6-1.2-2-.2-4.2-1-4.2-4.5 0-1 .4-1.8 1-2.4-.1-.2-.4-1.2.1-2.5 0 0 .8-.2 2.5.9a8.7 8.7 0 0 1 4.6 0c1.8-1.2 2.5-.9 2.5-.9.5 1.3.2 2.2.1 2.5.6.6 1 1.4 1 2.4 0 3.5-2.2 4.3-4.2 4.5.3.3.6.8.6 1.6v2.4c0 .2.2.5.6.4A9.2 9.2 0 0 0 12 2.8Z" />,
	heart: <path d="M12 20s-7.5-4.6-7.5-10A4.3 4.3 0 0 1 12 7.3 4.3 4.3 0 0 1 19.5 10c0 5.4-7.5 10-7.5 10Z" />,
	arrowUpRight: <path d="M7 17 17 7M8.5 7H17v8.5" />,
	menu: <path d="M4 7h16M4 12h16M4 17h16" />,
	chat: <><path d="M4 5.5h16v10.5H9.5L5 19.5V16H4V5.5Z" /><path d="M8.5 10.5h.01M12 10.5h.01M15.5 10.5h.01" /></>,
	rocket: <><path d="M12 2.5c2.6 2 3.5 5 3.5 8.5v4h-7v-4c0-3.5.9-6.5 3.5-8.5Z" /><path d="M8.5 11.5 5.5 15v2.5l3-2M15.5 11.5l3 3.5v2.5l-3-2M12 17.5v4" /><circle cx="12" cy="9.5" r="1.6" /></>,
	crown: <path d="M4 18 3 7.5 8.5 12 12 5l3.5 7L21 7.5 20 18H4Z" />,
};

export default function Icon({ name, size = 18, stroke = 1.6, className = "", filled = false }) {
	const body = P[name];
	if (!body) return null;
	return (
		<svg
			viewBox="0 0 24 24"
			width={size}
			height={size}
			fill={filled ? "currentColor" : "none"}
			stroke={filled ? "none" : "currentColor"}
			strokeWidth={stroke}
			strokeLinecap="round"
			strokeLinejoin="round"
			className={className}
			aria-hidden="true"
		>
			{body}
		</svg>
	);
}
