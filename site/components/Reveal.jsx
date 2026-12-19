"use client";

import { motion } from "motion/react";

// Fades and un-blurs its children the first time they scroll into view.
export default function Reveal({ children, delay = 0, y = 18, className = "", as = "div" }) {
	const M = motion[as];
	return (
		<M
			className={className}
			initial={{ opacity: 0, y, filter: "blur(6px)" }}
			whileInView={{ opacity: 1, y: 0, filter: "blur(0px)" }}
			viewport={{ once: true, margin: "-60px" }}
			transition={{ duration: 0.7, delay, ease: [0.22, 1, 0.36, 1] }}
		>
			{children}
		</M>
	);
}
