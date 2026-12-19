"use client";

import Link from "next/link";
import { useEffect, useState } from "react";
import { motion } from "motion/react";

// Sidebar: the three doc pages, and the sections of the open page with a scroll-spy marker.
export default function DocsNav({ pages, current, headings }) {
	const [active, setActive] = useState(headings[0]?.id);

	useEffect(() => {
		const els = headings.map((h) => document.getElementById(h.id)).filter(Boolean);
		const onScroll = () => {
			let id = els[0]?.id;
			for (const el of els) {
				if (el.getBoundingClientRect().top < 140) id = el.id;
			}
			setActive(id);
		};
		onScroll();
		window.addEventListener("scroll", onScroll, { passive: true });
		return () => window.removeEventListener("scroll", onScroll);
	}, [headings]);

	return (
		<nav className="text-sm">
			<div className="mb-2 px-3 text-xs font-medium tracking-wide text-fg-3 uppercase">Guides</div>
			<div className="flex flex-col gap-0.5">
				{pages.map((p) => {
					const on = p.slug === current;
					return (
						<div key={p.slug}>
							<Link
								href={`/docs/${p.slug ? p.slug + "/" : ""}`}
								className={`relative flex items-center rounded-lg px-3 py-2 transition-colors ${on ? "text-fg" : "text-fg-2 hover:bg-ink-3 hover:text-fg"}`}
							>
								{on && <span className="absolute inset-0 rounded-lg bg-ink-3" />}
								{on && <span className="absolute top-1/2 left-0 h-4 w-[3px] -translate-y-1/2 rounded-full bg-berry" />}
								<span className="relative">{p.short}</span>
								{p.slug === "pro" && <span className="relative ml-auto text-[10px] font-semibold text-berry-2">PRO</span>}
							</Link>
							{on && headings.length > 0 && (
								<div className="relative my-1.5 ml-3 border-l border-line pl-3">
									{headings.map((h) => (
										<a
											key={h.id}
											href={`#${h.id}`}
											className={`relative block py-1 pl-2 text-[13px] transition-colors ${active === h.id ? "text-fg" : "text-fg-3 hover:text-fg-2"}`}
										>
											{active === h.id && (
												<motion.span
													layoutId="docs-spy"
													className="absolute top-1 bottom-1 -left-[13.5px] w-[2px] rounded-full bg-berry"
													transition={{ type: "spring", stiffness: 500, damping: 40 }}
												/>
											)}
											{h.text}
										</a>
									))}
								</div>
							)}
						</div>
					);
				})}
			</div>
		</nav>
	);
}
