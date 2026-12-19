"use client";

import Link from "next/link";
import { useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import { site } from "@/lib/site";
import Icon from "./Icon";

// Buy and Donate buttons. If the link in lib/site.js is still empty they show a short
// "opening soon" note instead of going nowhere.
// toPricing: go to the pricing section first, so people see the price and how paying works.
export default function BuyButton({ kind = "buy", small = false, label, variant, toPricing = false }) {
	const url = kind === "donate" ? site.donateUrl : site.buyUrl;
	const [note, setNote] = useState(false);
	const text = label || (kind === "donate" ? "Donate" : "Get Pro");
	const style = variant || (kind === "donate" ? "outline" : "solid");

	const cls = [
		"relative inline-flex items-center justify-center gap-2 rounded-lg font-medium transition-all duration-200 active:scale-[0.97]",
		small ? "h-9 px-3.5 text-sm" : "h-11 px-5 text-[15px]",
		style === "solid"
			? "bg-fg text-ink hover:bg-white"
			: style === "berry"
				? "bg-berry text-white hover:bg-berry-2"
				: "border border-line-2 text-fg hover:border-fg-3 hover:bg-ink-3",
	].join(" ");

	const inner = (
		<>
			{kind === "donate" && <Icon name="heart" size={16} />}
			{text}
			<AnimatePresence>
				{note && (
					<motion.span
						initial={{ opacity: 0, y: 6, filter: "blur(4px)" }}
						animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
						exit={{ opacity: 0, y: 4 }}
						className="pointer-events-none absolute top-full left-1/2 z-10 mt-2 -translate-x-1/2 whitespace-nowrap rounded-md border border-line-2 bg-ink-3 px-2.5 py-1 text-xs font-normal text-fg-2"
					>
						{kind === "donate" ? "Donations open soon" : "Store opens soon"}
					</motion.span>
				)}
			</AnimatePresence>
		</>
	);

	if (toPricing) {
		return (
			<Link href="/#pricing" className={cls}>
				{inner}
			</Link>
		);
	}
	if (url) {
		return (
			<a href={url} target="_blank" rel="noreferrer" className={cls}>
				{inner}
			</a>
		);
	}
	return (
		<button
			className={cls}
			onClick={() => {
				setNote(true);
				setTimeout(() => setNote(false), 1800);
			}}
		>
			{inner}
		</button>
	);
}
