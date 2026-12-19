import Link from "next/link";
import Reveal from "./Reveal";
import Icon from "./Icon";
import BuyButton from "./BuyButton";
import { site } from "@/lib/site";

const free = [
	"Every element: buttons, toggles, sliders, dropdowns, inputs, key binds",
	"Key system with Free and Premium tiers",
	"Per-element key binds and a rebindable menu key",
	"Dark and Light themes, five accents",
	"Minimize to pill, skeleton loading, notifications, dialogs",
	"Addons: your own tabs, elements, icons and themes",
];

const pro = [
	"Eight more themes and six more accents",
	"Colour picker and progress bar elements",
	"Saved configs with load on start",
	"A ready-made Settings tab in one line",
	"Fonts, corner roundness, transparency and size",
	"56 more icons, 11 more sounds and 14 sound packs, 8 of them recorded",
	"An AI chat tab, and Bramble.AI for your own features",
	"Draggable watermark with fps, ping and time",
	"The Pro docs, with an example for every feature",
];

function Item({ children, accent }) {
	return (
		<li className="flex items-start gap-3 text-[14.5px] leading-snug text-fg-2">
			<span className={`mt-0.5 shrink-0 ${accent ? "text-berry-2" : "text-fg-3"}`}>
				<Icon name="check" size={16} stroke={2} />
			</span>
			{children}
		</li>
	);
}

export default function Pricing() {
	return (
		<section id="pricing" className="mx-auto max-w-6xl scroll-mt-20 px-5 py-24">
			<Reveal className="mx-auto mb-14 max-w-2xl text-center">
				<h2 className="text-[clamp(2rem,4vw,2.9rem)] leading-[1.08] font-semibold tracking-[-0.035em]">Pricing</h2>
				<p className="mt-4 text-fg-2">
					The free version is complete and stays free. Pro is the same file with extra features, and buying it pays for the time spent on the project.
				</p>
			</Reveal>

			<div className="mx-auto grid max-w-4xl gap-5 md:grid-cols-2">
				<Reveal y={24} className="flex flex-col rounded-2xl border border-line bg-ink-2 p-7">
					<div className="text-sm font-medium text-fg-2">Bramble</div>
					<div className="mt-3 flex items-baseline gap-2">
						<span className="text-4xl font-semibold tracking-tight">$0</span>
						<span className="text-sm text-fg-3">open source</span>
					</div>
					<p className="mt-3 text-sm text-fg-2">The whole library, open source, for free or paid scripts.</p>
					<ul className="mt-7 flex flex-1 flex-col gap-3">
						{free.map((f) => (
							<Item key={f}>{f}</Item>
						))}
					</ul>
					<Link
						href="/docs/#loading-bramble"
						className="mt-8 inline-flex h-11 items-center justify-center gap-2 rounded-lg border border-line-2 text-[15px] font-medium transition-all hover:border-fg-3 hover:bg-ink-3 active:scale-[0.98]"
					>
						<Icon name="file" size={16} />
						Get the loadstring
					</Link>
				</Reveal>

				<Reveal y={24} delay={0.08} className="relative flex flex-col overflow-hidden rounded-2xl border border-berry/50 bg-ink-2 p-7">
					<div className="relative flex items-center gap-2 text-sm font-medium text-berry-2">
						<Icon name="crown" size={16} />
						Bramble Pro
					</div>
					<div className="relative mt-3 flex items-baseline gap-2">
						<span className="text-4xl font-semibold tracking-tight">{site.proPrice}</span>
						<span className="text-sm text-fg-3">{site.proPriceNote}</span>
					</div>
					<p className="relative mt-3 text-sm text-fg-2">Everything in Bramble, plus:</p>
					<ul className="relative mt-7 flex flex-1 flex-col gap-3">
						{pro.map((f) => (
							<Item key={f} accent>
								{f}
							</Item>
						))}
					</ul>
					<div className="relative mt-8 flex flex-col gap-3">
						<BuyButton label="Buy on Discord" variant="berry" />
						<p className="text-center text-[13px] leading-relaxed text-fg-3">
							Join the Discord and open a ticket to pay. You get a key in the ticket that unlocks Pro.{" "}
							<Link href="/docs/pro/" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
								Pro docs
							</Link>
							{" · "}
							<Link href="/pro/" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
								Have a key?
							</Link>
						</p>
					</div>
				</Reveal>
			</div>

			<Reveal y={16} delay={0.1} className="mx-auto mt-5 flex max-w-4xl flex-col items-center gap-4 rounded-2xl border border-line px-7 py-6 text-center sm:flex-row sm:text-left">
				<div className="flex h-10 w-10 shrink-0 items-center justify-center rounded-full bg-ink-3 text-berry-2">
					<Icon name="heart" size={18} />
				</div>
				<div className="flex-1">
					<div className="font-medium">Using the free version?</div>
					<div className="text-sm text-fg-2">A small donation helps pay for the time that goes into it. Open a ticket in the Discord to donate.</div>
				</div>
				<BuyButton kind="donate" />
			</Reveal>
		</section>
	);
}
