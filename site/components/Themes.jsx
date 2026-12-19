"use client";

import { useState } from "react";
import { motion } from "motion/react";
import WindowMock from "./WindowMock";
import Reveal from "./Reveal";
import { themes, accents, swatch } from "@/lib/themes";

export default function Themes() {
	const [theme, setTheme] = useState("Midnight");
	const [accent, setAccent] = useState("Lilac");

	return (
		<section id="themes" className="scroll-mt-20 border-y border-line bg-ink-2/60">
			<div className="mx-auto grid max-w-6xl items-center gap-12 px-5 py-24 lg:grid-cols-[1fr_1.35fr]">
				<Reveal>
					<div className="mb-3 text-sm font-medium text-berry-2">Themes</div>
					<h2 className="text-[clamp(2rem,4vw,2.9rem)] leading-[1.08] font-semibold tracking-[-0.035em]">
						Pick a theme and an accent colour
					</h2>
					<p className="mt-4 leading-relaxed text-fg-2">
						Free comes with Dark and Light and five accents, or any colour you pass in. Pro adds eight more themes, six
						more accents, and settings for font, corner roundness, transparency and size, which players can save in a
						config. Try them on the preview.
					</p>

					<div className="mt-8">
						<div className="mb-3 text-xs font-medium tracking-wide text-fg-3 uppercase">Theme</div>
						<div className="flex flex-wrap gap-2">
							{themes.map((t) => (
								<button
									key={t.name}
									onClick={() => setTheme(t.name)}
									className={`relative flex h-9 items-center gap-2 rounded-lg border px-3 text-sm transition-colors ${
										theme === t.name ? "border-fg-3 text-fg" : "border-line text-fg-2 hover:border-line-2 hover:text-fg"
									}`}
								>
									{theme === t.name && (
										<motion.span layoutId="theme-chip" className="absolute inset-0 rounded-lg bg-ink-3" transition={{ type: "spring", stiffness: 400, damping: 34 }} />
									)}
									<span className="relative h-3 w-3 rounded-full border border-line-2" style={{ background: swatch(t.c.base) }} />
									<span className="relative">{t.name}</span>
									{t.pro && <span className="relative text-[10px] font-semibold text-berry-2">PRO</span>}
								</button>
							))}
						</div>
					</div>

					<div className="mt-7">
						<div className="mb-3 text-xs font-medium tracking-wide text-fg-3 uppercase">Accent</div>
						<div className="flex flex-wrap gap-2.5">
							{accents.map((a) => (
								<button
									key={a.name}
									title={a.name + (a.pro ? " (Pro)" : "")}
									onClick={() => setAccent(a.name)}
									className="h-8 w-8 rounded-full transition-transform hover:scale-110"
									style={{
										background: swatch(a.c),
										boxShadow: accent === a.name ? `0 0 0 2px #0e0d0d, 0 0 0 4px ${swatch(a.c)}` : "none",
									}}
								/>
							))}
						</div>
					</div>
				</Reveal>
				<Reveal delay={0.1} y={30} className="min-w-0">
					<WindowMock themeName={theme} accentName={accent} onTheme={setTheme} onAccent={setAccent} startTab="settings" />
				</Reveal>
			</div>
		</section>
	);
}
