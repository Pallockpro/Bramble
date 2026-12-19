"use client";

import { useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import Icon from "./Icon";

export default function CopyButton({ text, className = "", label }) {
	const [done, setDone] = useState(false);
	return (
		<button
			onClick={async () => {
				try {
					await navigator.clipboard.writeText(text);
				} catch {}
				setDone(true);
				setTimeout(() => setDone(false), 1400);
			}}
			className={`flex h-7 items-center gap-1.5 rounded-md px-2 text-xs text-fg-3 transition-colors hover:bg-ink-3 hover:text-fg ${className}`}
			aria-label="Copy"
		>
			<AnimatePresence mode="wait" initial={false}>
				<motion.span
					key={done ? "y" : "n"}
					initial={{ opacity: 0, scale: 0.6 }}
					animate={{ opacity: 1, scale: 1 }}
					exit={{ opacity: 0, scale: 0.6 }}
					transition={{ duration: 0.15 }}
					className={done ? "text-berry-2" : ""}
				>
					<Icon name={done ? "check" : "copy"} size={14} />
				</motion.span>
			</AnimatePresence>
			{label && <span>{done ? "Copied" : label}</span>}
		</button>
	);
}
