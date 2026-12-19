"use client";

import Link from "next/link";
import { useRef } from "react";
import { motion, useScroll, useTransform, useReducedMotion } from "motion/react";
import WindowMock from "./WindowMock";
import BuyButton from "./BuyButton";
import CopyButton from "./CopyButton";
import Icon from "./Icon";
import { site } from "@/lib/site";

const EASE = [0.22, 1, 0.36, 1];
const TITLE = ["Roblox", "menus", "that", "feel", "finished."];

export default function Hero() {
	const stage = useRef(null);
	const reduce = useReducedMotion();
	const { scrollYProgress } = useScroll({ target: stage, offset: ["start end", "start 0.25"] });
	const rotateX = useTransform(scrollYProgress, [0, 1], reduce ? [0, 0] : [22, 0]);
	const scale = useTransform(scrollYProgress, [0, 1], reduce ? [1, 1] : [0.92, 1]);
	const loader = `local Bramble = loadstring(game:HttpGet("${site.raw}"))()`;

	return (
		<section className="relative overflow-hidden">
			<div className="dots pointer-events-none absolute inset-0 -z-10" />
			<div className="glow pointer-events-none absolute inset-x-0 top-0 -z-10 h-[620px]" />

			<div className="mx-auto max-w-6xl px-5 pt-20 text-center sm:pt-28">
				<motion.a
					href="#pricing"
					initial={{ opacity: 0, y: 10 }}
					animate={{ opacity: 1, y: 0 }}
					transition={{ duration: 0.6, ease: EASE }}
					className="mx-auto mb-7 inline-flex items-center gap-2 rounded-full border border-line-2 bg-ink-2/80 py-1 pr-3 pl-1 text-[13px] text-fg-2 transition-colors hover:border-fg-3"
				>
					<span className="rounded-full bg-berry px-2 py-0.5 text-[11px] font-semibold text-white">New</span>
					Bramble Pro: 8 themes, configs, colour picker and more
					<Icon name="right" size={14} />
				</motion.a>

				<h1 className="mx-auto max-w-4xl text-[clamp(2.6rem,7.4vw,5.6rem)] leading-[1.02] font-semibold tracking-[-0.045em]">
					{TITLE.map((w, i) => (
						<motion.span
							key={i}
							className="inline-block"
							initial={{ opacity: 0, y: 24, filter: "blur(12px)" }}
							animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
							transition={{ duration: 0.9, delay: 0.08 + i * 0.07, ease: EASE }}
						>
							{w === "finished." ? <span className="text-berry-2">{w}</span> : w}
							{i < TITLE.length - 1 && "\u00a0"}
						</motion.span>
					))}
				</h1>

				<motion.p
					initial={{ opacity: 0, y: 14, filter: "blur(6px)" }}
					animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
					transition={{ duration: 0.8, delay: 0.45, ease: EASE }}
					className="mx-auto mt-6 max-w-xl text-[17px] leading-relaxed text-fg-2"
				>
					Bramble is a UI library for Roblox scripts in a single Luau file. It has tabs, sliders, key binds, a
					key system and addons, and runs entirely on the client. You load it with one line.
				</motion.p>

				<motion.div
					initial={{ opacity: 0, y: 12 }}
					animate={{ opacity: 1, y: 0 }}
					transition={{ duration: 0.7, delay: 0.6, ease: EASE }}
					className="mt-9 flex flex-wrap items-center justify-center gap-3"
				>
					<BuyButton toPricing />
					<Link
						href="/docs/"
						className="inline-flex h-11 items-center gap-2 rounded-lg border border-line-2 px-5 text-[15px] font-medium transition-all hover:border-fg-3 hover:bg-ink-3 active:scale-[0.97]"
					>
						<Icon name="file" size={16} />
						Documentation
					</Link>
					<a
						href={site.repo}
						target="_blank"
						rel="noreferrer"
						className="inline-flex h-11 items-center gap-2 rounded-lg border border-line-2 px-5 text-[15px] font-medium transition-all hover:border-fg-3 hover:bg-ink-3 active:scale-[0.97]"
					>
						<Icon name="github" filled size={16} />
						Free on GitHub
					</a>
				</motion.div>

				<motion.div
					initial={{ opacity: 0, y: 10 }}
					animate={{ opacity: 1, y: 0 }}
					transition={{ duration: 0.7, delay: 0.72, ease: EASE }}
					className="mx-auto mt-6 flex max-w-[760px] items-center gap-2 rounded-xl border border-line bg-ink-2/80 py-1.5 pr-1.5 pl-4 text-left backdrop-blur"
				>
					<span className="font-mono text-xs text-berry-2">$</span>
					<code className="min-w-0 flex-1 truncate font-mono text-[12.5px] text-fg-2">{loader}</code>
					<CopyButton text={loader} label="Copy" />
				</motion.div>
				<motion.p
					initial={{ opacity: 0 }}
					animate={{ opacity: 1 }}
					transition={{ duration: 0.7, delay: 0.8, ease: EASE }}
					className="mx-auto mt-3 max-w-xl text-[13px] leading-relaxed text-fg-3"
				>
					The free version. Put it at the top of your script, run it in your executor, then build your window from{" "}
					<code className="font-mono text-fg-2">Bramble</code>.{" "}
					<Link href="/docs/#loading-bramble" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
						Quick start
					</Link>
					{" · "}
					<Link href="/pro/" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
						Pro loadstring
					</Link>
				</motion.p>
			</div>

			<div ref={stage} className="mx-auto mt-16 max-w-[820px] px-5 pb-24 [perspective:1400px] sm:mt-20">
				<motion.div
					initial={{ opacity: 0, y: 60 }}
					animate={{ opacity: 1, y: 0 }}
					transition={{ duration: 1.1, delay: 0.55, ease: EASE }}
				>
					<motion.div style={{ rotateX, scale, transformOrigin: "50% 0%" }}>
						<WindowMock />
					</motion.div>
				</motion.div>
				<p className="mt-5 text-center text-[13px] text-fg-3">
					This preview runs in your browser with the same colours as the real window. You can drag the sliders, switch tabs and use the toggles.
				</p>
			</div>
		</section>
	);
}
