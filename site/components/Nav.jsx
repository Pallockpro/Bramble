"use client";

import Link from "next/link";
import { usePathname } from "next/navigation";
import { useEffect, useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import Logo from "./Logo";
import Icon from "./Icon";
import BuyButton from "./BuyButton";
import { site } from "@/lib/site";

const links = [
	{ href: "/#features", label: "Features" },
	{ href: "/#themes", label: "Themes" },
	{ href: "/#pricing", label: "Pricing" },
	{ href: "/docs/", label: "Docs" },
];

export default function Nav() {
	const [scrolled, setScrolled] = useState(false);
	const [open, setOpen] = useState(false);
	const path = usePathname();

	useEffect(() => {
		const on = () => setScrolled(window.scrollY > 8);
		on();
		window.addEventListener("scroll", on, { passive: true });
		return () => window.removeEventListener("scroll", on);
	}, []);
	useEffect(() => setOpen(false), [path]);

	return (
		<header
			className={`sticky top-0 z-50 transition-colors duration-300 ${
				scrolled || open ? "border-b border-line bg-ink/80 backdrop-blur-xl" : "border-b border-transparent"
			}`}
		>
			<nav className="mx-auto flex h-16 max-w-6xl items-center gap-8 px-5">
				<Link href="/" className="flex items-center gap-2.5 font-semibold tracking-tight">
					<Logo size={22} />
					<span>Bramble</span>
				</Link>
				<div className="hidden items-center gap-1 md:flex">
					{links.map((l) => (
						<Link
							key={l.href}
							href={l.href}
							className="rounded-lg px-3 py-1.5 text-sm text-fg-2 transition-colors hover:bg-ink-3 hover:text-fg"
						>
							{l.label}
						</Link>
					))}
				</div>
				<div className="ml-auto hidden items-center gap-2 md:flex">
					<a
						href={site.repo}
						target="_blank"
						rel="noreferrer"
						className="flex h-9 items-center gap-2 rounded-lg px-3 text-sm text-fg-2 transition-colors hover:bg-ink-3 hover:text-fg"
					>
						<Icon name="github" filled size={17} />
						GitHub
					</a>
					{site.discordUrl && (
						<a
							href={site.discordUrl}
							target="_blank"
							rel="noreferrer"
							className="flex h-9 items-center gap-2 rounded-lg px-3 text-sm text-fg-2 transition-colors hover:bg-ink-3 hover:text-fg"
						>
							<Icon name="chat" size={17} />
							Discord
						</a>
					)}
					<BuyButton small toPricing />
				</div>
				<button
					className="ml-auto flex h-9 w-9 items-center justify-center rounded-lg text-fg-2 hover:bg-ink-3 md:hidden"
					onClick={() => setOpen((o) => !o)}
					aria-label="Menu"
				>
					<Icon name={open ? "x" : "menu"} size={20} />
				</button>
			</nav>
			<AnimatePresence>
				{open && (
					<motion.div
						initial={{ height: 0, opacity: 0 }}
						animate={{ height: "auto", opacity: 1 }}
						exit={{ height: 0, opacity: 0 }}
						transition={{ duration: 0.3, ease: [0.22, 1, 0.36, 1] }}
						className="overflow-hidden md:hidden"
					>
						<div className="flex flex-col gap-1 px-5 pb-5">
							{links.map((l) => (
								<Link key={l.href} href={l.href} className="rounded-lg px-3 py-2.5 text-fg-2 hover:bg-ink-3 hover:text-fg">
									{l.label}
								</Link>
							))}
							<a href={site.repo} target="_blank" rel="noreferrer" className="rounded-lg px-3 py-2.5 text-fg-2 hover:bg-ink-3">
								GitHub
							</a>
							{site.discordUrl && (
								<a href={site.discordUrl} target="_blank" rel="noreferrer" className="rounded-lg px-3 py-2.5 text-fg-2 hover:bg-ink-3">
									Discord
								</a>
							)}
							<div className="pt-2">
								<BuyButton toPricing />
							</div>
						</div>
					</motion.div>
				)}
			</AnimatePresence>
		</header>
	);
}
