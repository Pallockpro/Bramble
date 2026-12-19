"use client";

import { useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import Reveal from "./Reveal";

const qa = [
	{
		q: "Does it work in executors?",
		a: "Yes. Bramble is entirely client-side and runs from a single loadstring. It's tested in Studio and written to work in common executors like Potassium. Where an executor offers file functions, Pro uses them to save configs.",
	},
	{
		q: "Is the free version really free?",
		a: "Yes, and it's open source. Use it in free or paid scripts. Credit is appreciated but not required.",
	},
	{
		q: "What does Pro change in my code?",
		a: "Nothing. Pro is the same file with more on top, so a script written for the free version runs on Pro as it is. You swap the file you load and start using the extra options.",
	},
	{
		q: "Can I use Panda Auth or my own key system?",
		a: "Yes. The key screen calls a Validate function you write, so any provider works. Return the key's tier and Bramble handles the Free and Premium badge, locked tabs and unlocking.",
	},
	{
		q: "How do I buy Pro?",
		a: "Join the Discord and open a ticket. Once you've paid, you get a Pro key. Load Pro with the site's loader and your key, or enter the key on the Pro access page to download the file. Please don't post the key publicly.",
	},
	{
		q: "Does it work on mobile?",
		a: "Yes. The window scales down on small screens, and dragging, sliders and buttons all accept touch.",
	},
];

export default function Faq() {
	const [open, setOpen] = useState(0);
	return (
		<section className="mx-auto max-w-3xl px-5 py-24">
			<Reveal className="mb-10 text-center">
				<h2 className="text-[clamp(2rem,4vw,2.9rem)] leading-[1.08] font-semibold tracking-[-0.035em]">Questions</h2>
			</Reveal>
			<Reveal y={16} className="divide-y divide-line border-y border-line">
				{qa.map((item, i) => {
					const isOpen = open === i;
					return (
						<div key={item.q}>
							<button
								className="flex w-full items-center gap-4 py-5 text-left text-[16px] font-medium"
								onClick={() => setOpen(isOpen ? -1 : i)}
								aria-expanded={isOpen}
							>
								<span className="flex-1">{item.q}</span>
								<motion.span
									animate={{ rotate: isOpen ? 45 : 0 }}
									transition={{ type: "spring", stiffness: 400, damping: 28 }}
									className="flex h-7 w-7 items-center justify-center rounded-full border border-line-2 text-fg-2"
								>
									<svg width="12" height="12" viewBox="0 0 12 12" stroke="currentColor" strokeWidth="1.6" strokeLinecap="round">
										<path d="M6 1.5v9M1.5 6h9" />
									</svg>
								</motion.span>
							</button>
							<AnimatePresence initial={false}>
								{isOpen && (
									<motion.div
										initial={{ height: 0, opacity: 0 }}
										animate={{ height: "auto", opacity: 1 }}
										exit={{ height: 0, opacity: 0 }}
										transition={{ duration: 0.32, ease: [0.22, 1, 0.36, 1] }}
										className="overflow-hidden"
									>
										<p className="pr-12 pb-6 leading-relaxed text-fg-2">{item.a}</p>
									</motion.div>
								)}
							</AnimatePresence>
						</div>
					);
				})}
			</Reveal>
		</section>
	);
}
