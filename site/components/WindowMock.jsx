"use client";

import { useEffect, useId, useRef, useState } from "react";
import { AnimatePresence, LayoutGroup, motion } from "motion/react";
import Icon from "./Icon";
import { themes, accents, themeVars } from "@/lib/themes";

const EASE = [0.22, 1, 0.36, 1];
const DESIGN_W = 760;
const DESIGN_H = 500;

// Scales a fixed-size design to whatever width it is given, like the library does on small screens.
function useFit() {
	const ref = useRef(null);
	const [scale, setScale] = useState(1);
	useEffect(() => {
		const el = ref.current;
		if (!el) return;
		const ro = new ResizeObserver(([e]) => setScale(Math.min(1, e.contentRect.width / DESIGN_W)));
		ro.observe(el);
		return () => ro.disconnect();
	}, []);
	return [ref, scale];
}

function Toggle({ on, onChange }) {
	return (
		<button
			onClick={() => onChange(!on)}
			className="relative h-[22px] w-[42px] shrink-0 rounded-full border"
			style={{
				background: on ? "var(--w-accent)" : "var(--w-control)",
				borderColor: on ? "var(--w-accent)" : "var(--w-stroke-strong)",
			}}
			aria-pressed={on}
		>
			<motion.span
				className="absolute top-1/2 block rounded-full"
				animate={{ left: on ? 23 : 4, width: on ? 14 : 12, height: on ? 14 : 12 }}
				transition={{ type: "spring", stiffness: 520, damping: 32 }}
				style={{ y: "-50%", background: on ? "var(--w-on-accent)" : "var(--w-sub)" }}
			/>
		</button>
	);
}

function Slider({ value, min, max, step = 1, onChange }) {
	const track = useRef(null);
	const pct = (value - min) / (max - min);
	const set = (clientX) => {
		const r = track.current.getBoundingClientRect();
		const k = Math.min(1, Math.max(0, (clientX - r.left) / r.width));
		const v = Math.round((min + k * (max - min)) / step) * step;
		onChange(Number(v.toFixed(2)));
	};
	return (
		<div
			ref={track}
			className="relative h-5 cursor-pointer touch-none"
			onPointerDown={(e) => {
				e.currentTarget.setPointerCapture(e.pointerId);
				set(e.clientX);
			}}
			onPointerMove={(e) => e.buttons && set(e.clientX)}
		>
			<div className="absolute top-1/2 h-[5px] w-full -translate-y-1/2 rounded-full" style={{ background: "var(--w-control)" }} />
			<div
				className="absolute top-1/2 h-[5px] -translate-y-1/2 rounded-full"
				style={{ width: `${pct * 100}%`, background: "var(--w-accent)", transition: "background-color .45s" }}
			/>
			<div
				className="absolute top-1/2 h-[18px] w-[18px] -translate-x-1/2 -translate-y-1/2 rounded-full border"
				style={{ left: `${pct * 100}%`, background: "var(--w-thumb)", borderColor: "var(--w-stroke-strong)", transition: "background-color .45s" }}
			>
				<div className="absolute inset-[4px] rounded-full" style={{ background: "var(--w-accent)" }} />
			</div>
		</div>
	);
}

function Row({ icon, title, desc, children, below, last }) {
	return (
		<div className="px-4" style={{ borderBottom: last ? "none" : "1px solid var(--w-stroke)" }}>
			<div className="flex min-h-[54px] items-center gap-3 py-2.5">
				{icon && (
					<span style={{ color: "var(--w-sub)" }}>
						<Icon name={icon} size={16} />
					</span>
				)}
				<div className="min-w-0 flex-1">
					<div className="text-[13.5px] font-medium" style={{ color: "var(--w-text)" }}>
						{title}
					</div>
					{desc && (
						<div className="text-[11.5px]" style={{ color: "var(--w-sub)" }}>
							{desc}
						</div>
					)}
				</div>
				{children}
			</div>
			{below && <div className="pb-3">{below}</div>}
		</div>
	);
}

function Chip({ children }) {
	return (
		<span
			className="rounded-[calc(5px*var(--wr))] border px-2 py-[2px] font-mono text-[10.5px]"
			style={{ borderColor: "var(--w-stroke-strong)", color: "var(--w-sub)", background: "var(--w-control)" }}
		>
			{children}
		</span>
	);
}

function Dropdown({ value, values, onChange, swatches }) {
	const [open, setOpen] = useState(false);
	return (
		<div className="relative">
			<button
				onClick={() => setOpen((o) => !o)}
				className="flex h-[30px] w-[150px] items-center justify-between rounded-[calc(6px*var(--wr))] border px-3 text-[12.5px]"
				style={{ background: "var(--w-control)", borderColor: "var(--w-stroke)", color: "var(--w-text)" }}
			>
				{value}
				<motion.span animate={{ rotate: open ? 180 : 0 }} style={{ color: "var(--w-sub)" }}>
					<Icon name="chevron" size={14} />
				</motion.span>
			</button>
			<AnimatePresence>
				{open && (
					<motion.div
						initial={{ opacity: 0, y: -6, scale: 0.98 }}
						animate={{ opacity: 1, y: 0, scale: 1 }}
						exit={{ opacity: 0, y: -4, scale: 0.98 }}
						transition={{ duration: 0.2, ease: EASE }}
						className="absolute top-[36px] right-0 z-20 max-h-[190px] w-[150px] overflow-y-auto rounded-[calc(7px*var(--wr))] border p-1"
						style={{ background: "var(--w-surface)", borderColor: "var(--w-stroke-strong)", boxShadow: "0 12px 30px rgb(0 0 0 / .35)" }}
					>
						{values.map((v) => (
							<button
								key={v.name || v}
								onClick={() => {
									onChange(v.name || v);
									setOpen(false);
								}}
								className="flex w-full items-center gap-2 rounded-[calc(5px*var(--wr))] px-2.5 py-1.5 text-left text-[12.5px]"
								style={{
									color: (v.name || v) === value ? "var(--w-text)" : "var(--w-sub)",
									background: (v.name || v) === value ? "var(--w-nav-active)" : "transparent",
								}}
							>
								{swatches && (
									<span
										className="h-2.5 w-2.5 rounded-full border"
										style={{ background: `rgb(${v.c.base.join(" ")})`, borderColor: "var(--w-stroke-strong)" }}
									/>
								)}
								<span className="flex-1">{v.name || v}</span>
								{v.pro && (
									<span className="text-[9.5px] font-semibold tracking-wide" style={{ color: "var(--w-accent)" }}>
										PRO
									</span>
								)}
							</button>
						))}
					</motion.div>
				)}
			</AnimatePresence>
		</div>
	);
}

const TABS = [
	{ id: "player", label: "Player", icon: "user", group: "Game" },
	{ id: "visuals", label: "Visuals", icon: "eye", group: "Game" },
	{ id: "controls", label: "Controls", icon: "keyboard", group: "Game" },
	{ id: "settings", label: "Settings", icon: "settings", group: "Menu" },
];

export default function WindowMock({ themeName, accentName, onTheme, onAccent, startTab = "player" }) {
	const [ref, scale] = useFit();
	const groupId = useId();
	const [tab, setTab] = useState(startTab);
	const [dir, setDir] = useState(1);
	const [speed, setSpeed] = useState(16);
	const [jump, setJump] = useState(7.2);
	const [dbl, setDbl] = useState(false);
	const [sprint, setSprint] = useState(true);
	const [esp, setEsp] = useState(true);
	const [espColor, setEspColor] = useState(3);
	const [box, setBox] = useState("Corners");
	const [dist, setDist] = useState(600);
	const [toast, setToast] = useState(null);
	const [localTheme, setLocalTheme] = useState("Dark");
	const [localAccent, setLocalAccent] = useState("Bramble");
	const [round, setRound] = useState(100);

	const tName = themeName ?? localTheme;
	const aName = accentName ?? localAccent;
	const setT = onTheme ?? setLocalTheme;
	const setA = onAccent ?? setLocalAccent;
	const theme = themes.find((t) => t.name === tName) || themes[0];
	const accent = (accents.find((a) => a.name === aName) || accents[0]).c;

	useEffect(() => {
		if (!toast) return;
		const id = setTimeout(() => setToast(null), 2600);
		return () => clearTimeout(id);
	}, [toast]);

	const go = (id) => {
		if (id === tab) return;
		setDir(TABS.findIndex((t) => t.id === id) > TABS.findIndex((t) => t.id === tab) ? 1 : -1);
		setTab(id);
	};

	const espSwatches = ["#ff5c5c", "#ffd166", "#7bd389", "#4fb0ff", "#c792ea", "#ffffff"];

	const page = {
		player: (
			<>
				<SectionTitle>Movement</SectionTitle>
				<Card>
					<Row
						icon="zap"
						title="Walk speed"
						desc="Studs per second. Roblox's default is 16."
						below={<Slider value={speed} min={0} max={100} onChange={setSpeed} />}
					>
						<Value>{speed}</Value>
					</Row>
					<Row icon="up" title="Jump height" below={<Slider value={jump} min={0} max={30} step={0.1} onChange={setJump} />}>
						<Value>{jump.toFixed(1)} studs</Value>
					</Row>
					<Row icon="star" title="Double jump" desc="Jump again in mid-air.">
						<Toggle on={dbl} onChange={setDbl} />
					</Row>
					<Row icon="right" title="Auto sprint" desc="Run whenever you move, no key held." last>
						<Chip>F</Chip>
						<Toggle
							on={sprint}
							onChange={(v) => {
								setSprint(v);
								setToast(v ? "Auto sprint on" : "Auto sprint off");
							}}
						/>
					</Row>
				</Card>
			</>
		),
		visuals: (
			<>
				<SectionTitle>Players</SectionTitle>
				<Card>
					<Row icon="eye" title="Player ESP" desc="Outline everyone through walls.">
						<Toggle on={esp} onChange={setEsp} />
					</Row>
					<Row
						icon="palette"
						title="ESP colour"
						below={
							<div className="flex gap-2">
								{espSwatches.map((c, i) => (
									<button
										key={c}
										onClick={() => setEspColor(i)}
										className="h-6 w-6 rounded-full"
										style={{ background: c, boxShadow: i === espColor ? "0 0 0 2px var(--w-content), 0 0 0 3.5px var(--w-text)" : "none" }}
									/>
								))}
							</div>
						}
					>
						<span className="h-[22px] w-[40px] rounded-[calc(5px*var(--wr))] border" style={{ background: espSwatches[espColor], borderColor: "var(--w-stroke-strong)" }} />
					</Row>
					<Row icon="layers" title="Box style">
						<Dropdown value={box} values={["Corners", "Full box", "Outline", "None"]} onChange={setBox} />
					</Row>
					<Row title="Render distance" below={<Slider value={dist} min={50} max={2000} step={50} onChange={setDist} />} last>
						<Value>{dist} studs</Value>
					</Row>
				</Card>
			</>
		),
		controls: (
			<>
				<SectionTitle>Key binds</SectionTitle>
				<Card>
					<Row icon="keyboard" title="Show or hide menu" desc="Click the key, then press a new one.">
						<Chip>RightShift</Chip>
					</Row>
					<Row icon="right" title="Auto sprint">
						<Chip>F</Chip>
					</Row>
					<Row icon="eye" title="Player ESP">
						<Chip>G</Chip>
					</Row>
					<Row icon="zap" title="Speed boost" desc="Hold to use." last>
						<Chip>LeftAlt · hold</Chip>
					</Row>
				</Card>
			</>
		),
		settings: (
			<>
				<SectionTitle>Appearance</SectionTitle>
				<Card>
					<Row icon="palette" title="Theme">
						<Dropdown value={tName} values={themes} onChange={setT} swatches />
					</Row>
					<Row
						title="Accent colour"
						desc="Buttons, switches and highlights."
						below={
							<div className="flex flex-wrap gap-2">
								{accents.map((a) => (
									<button
										key={a.name}
										title={a.name}
										onClick={() => setA(a.name)}
										className="h-6 w-6 rounded-full"
										style={{
											background: `rgb(${a.c.join(" ")})`,
											boxShadow: a.name === aName ? "0 0 0 2px var(--w-content), 0 0 0 3.5px var(--w-text)" : "none",
										}}
									/>
								))}
							</div>
						}
					/>
					<Row
						title="Corner roundness"
						desc="Pro"
						below={<Slider value={round} min={0} max={200} step={10} onChange={setRound} />}
						last
					>
						<Value>{round}%</Value>
					</Row>
				</Card>
			</>
		),
	};

	let lastGroup = null;
	const current = TABS.find((t) => t.id === tab);

	return (
		<LayoutGroup id={groupId}>
		<div ref={ref} className="relative w-full min-w-0" style={{ height: DESIGN_H * scale }}>
			<div
				className="w-root absolute top-0 left-0 origin-top-left overflow-hidden rounded-[calc(11px*var(--wr))] border select-none"
				style={{
					...themeVars(theme, accent),
					"--wr": round / 100,
					width: DESIGN_W,
					height: DESIGN_H,
					transform: `scale(${scale})`,
					background: "var(--w-base)",
					borderColor: "var(--w-stroke-strong)",
					boxShadow: "var(--w-shadow)",
				}}
			>
				{/* Title bar */}
				<div className="flex h-[46px] items-center gap-2.5 px-4">
					<span style={{ color: "var(--w-accent)" }}>
						<Icon name="berry" filled size={17} />
					</span>
					<span className="text-[13.5px] font-semibold" style={{ color: "var(--w-text)" }}>
						Bramble
					</span>
					<span className="text-[12px]" style={{ color: "var(--w-muted)" }}>
						v1.0.0
					</span>
					<span
						className="rounded-full px-2 py-[1px] text-[10.5px] font-semibold"
						style={{ background: "var(--w-accent)", color: "var(--w-on-accent)" }}
					>
						Premium
					</span>
					<div className="ml-auto flex items-center gap-5" style={{ color: "var(--w-sub)" }}>
						<Icon name="minus" size={14} />
						<Icon name="x" size={14} />
					</div>
				</div>

				<div className="flex h-[calc(100%-46px)]">
					{/* Sidebar */}
					<div className="relative flex w-[210px] flex-col px-2 pb-2">
						<div className="flex-1">
							{TABS.map((t) => {
								const header = t.group !== lastGroup;
								lastGroup = t.group;
								const active = t.id === tab;
								return (
									<div key={t.id}>
										{header && (
											<div className="px-3 pt-3 pb-1.5 text-[11px] font-medium" style={{ color: "var(--w-muted)" }}>
												{t.group}
											</div>
										)}
										<button
											onClick={() => go(t.id)}
											className="relative flex h-[38px] w-full items-center gap-3 rounded-[calc(7px*var(--wr))] px-3 text-left text-[13px]"
											style={{ color: active ? "var(--w-text)" : "var(--w-sub)" }}
										>
											{active && (
												<motion.span
													layoutId="w-nav"
													className="absolute inset-0 rounded-[calc(7px*var(--wr))]"
													style={{ background: "var(--w-nav-active)" }}
													transition={{ type: "spring", stiffness: 420, damping: 36 }}
												/>
											)}
											{active && (
												<motion.span
													layoutId="w-ind"
													className="absolute top-1/2 left-0 h-[16px] w-[3px] -translate-y-1/2 rounded-full"
													style={{ background: "var(--w-accent)" }}
													transition={{ type: "spring", stiffness: 420, damping: 36 }}
												/>
											)}
											<span className="relative">
												<Icon name={t.icon} size={16} />
											</span>
											<span className="relative">{t.label}</span>
										</button>
									</div>
								);
							})}
						</div>
						{/* Profile */}
						<div className="flex items-center gap-2.5 border-t px-2 pt-2.5" style={{ borderColor: "var(--w-stroke)" }}>
							<div
								className="flex h-9 w-9 items-center justify-center rounded-full"
								style={{ background: "var(--w-control)", color: "var(--w-accent)" }}
							>
								<Icon name="user" size={18} />
							</div>
							<div className="min-w-0 flex-1 leading-tight">
								<div className="truncate text-[12.5px] font-medium" style={{ color: "var(--w-text)" }}>
									You
								</div>
								<div className="truncate text-[11px]" style={{ color: "var(--w-muted)" }}>
									@you
								</div>
							</div>
							<Chip>RShift</Chip>
						</div>
					</div>

					{/* Content */}
					<div
						className="relative flex-1 overflow-hidden rounded-tl-[calc(11px*var(--wr))] border-t border-l"
						style={{ background: "var(--w-content)", borderColor: "var(--w-stroke)" }}
					>
						<AnimatePresence mode="wait" custom={dir} initial={false}>
							<motion.div
								key={tab}
								custom={dir}
								initial={{ opacity: 0, y: dir * 14, filter: "blur(3px)" }}
								animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
								exit={{ opacity: 0, y: dir * -8, filter: "blur(2px)" }}
								transition={{ duration: 0.26, ease: EASE }}
								className="h-full overflow-y-auto px-6 pt-5 pb-6"
							>
								<div className="mb-3 text-[20px] font-semibold tracking-tight" style={{ color: "var(--w-text)" }}>
									{current.label}
								</div>
								{page[tab]}
							</motion.div>
						</AnimatePresence>

						<AnimatePresence>
							{toast && (
								<motion.div
									initial={{ opacity: 0, x: 30 }}
									animate={{ opacity: 1, x: 0 }}
									exit={{ opacity: 0, x: 30 }}
									transition={{ duration: 0.3, ease: EASE }}
									className="absolute right-4 bottom-4 flex w-[230px] items-start gap-2.5 rounded-[calc(8px*var(--wr))] border p-3"
									style={{ background: "var(--w-surface)", borderColor: "var(--w-stroke-strong)", boxShadow: "0 12px 30px rgb(0 0 0 / .3)" }}
								>
									<span className="mt-[3px] h-2 w-2 shrink-0 rounded-full" style={{ background: "var(--w-accent)" }} />
									<div>
										<div className="text-[12.5px] font-medium" style={{ color: "var(--w-text)" }}>
											{toast}
										</div>
										<div className="text-[11px]" style={{ color: "var(--w-sub)" }}>
											Bound to F. Works with the menu hidden.
										</div>
									</div>
								</motion.div>
							)}
						</AnimatePresence>
					</div>
				</div>
			</div>
		</div>
		</LayoutGroup>
	);
}

function SectionTitle({ children }) {
	return (
		<div className="mt-2 mb-2 text-[12.5px] font-semibold" style={{ color: "var(--w-text)" }}>
			{children}
		</div>
	);
}

function Card({ children }) {
	return (
		<div className="rounded-[calc(8px*var(--wr))] border" style={{ background: "var(--w-surface)", borderColor: "var(--w-stroke)" }}>
			{children}
		</div>
	);
}

function Value({ children }) {
	return (
		<span className="font-mono text-[12px]" style={{ color: "var(--w-sub)" }}>
			{children}
		</span>
	);
}
