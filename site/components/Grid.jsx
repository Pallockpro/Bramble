import Reveal from "./Reveal";
import Icon from "./Icon";

const items = [
	{ icon: "file", title: "One file", text: "No assets, no setup. A ModuleScript or one loadstring." },
	{ icon: "move", title: "Move and resize", text: "Drag the title bar, pull the corner. It remembers where you left it." },
	{ icon: "pill", title: "Minimize to a pill", text: "The window folds into a pill at the top and grows back out." },
	{ icon: "loader", title: "Skeleton loading", text: "Tabs can build on first open, with shimmer rows while they load." },
	{ icon: "bell", title: "Notifications", text: "Toasts and dialogs that match the window, with sounds." },
	{ icon: "puzzle", title: "Addons", text: "Add your own tabs, element types, icons and themes." },
	{ icon: "motion", title: "Animations", text: "Tab switches, toggles and minimizing all animate. They switch off if the player has Reduce Motion on." },
	{ icon: "berry", title: "Welcome screen", text: "Blackberries fall while your script loads. Optional." },
	{ icon: "user", title: "Your profile", text: "Avatar, display name and @username at the bottom of the sidebar." },
	{ icon: "home", title: "Default tab", text: "Land players on a Welcome page after the key screen." },
	{ icon: "key", title: "Panda Auth ready", text: "Bring any key checker. Free and premium keys both work." },
	{ icon: "sound", title: "Sounds", text: "Soft clicks built from Roblox's own UI sound. No uploads." },
];

export default function Grid() {
	return (
		<section className="mx-auto max-w-6xl px-5 py-24">
			<Reveal className="mb-14 max-w-2xl">
				<h2 className="text-[clamp(2rem,4vw,2.9rem)] leading-[1.08] font-semibold tracking-[-0.035em]">Also included</h2>
				<p className="mt-4 text-fg-2">Each of these is built in, either on by default or one option away.</p>
			</Reveal>
			<div className="grid gap-px overflow-hidden rounded-2xl border border-line bg-line sm:grid-cols-2 lg:grid-cols-4">
				{items.map((it, i) => (
					<Reveal key={it.title} delay={(i % 4) * 0.05} y={12} className="group bg-ink p-6 transition-colors hover:bg-ink-2">
						<div className="mb-4 flex h-9 w-9 items-center justify-center rounded-lg border border-line-2 text-fg-2 transition-colors group-hover:border-berry/60 group-hover:text-berry-2">
							<Icon name={it.icon} size={18} filled={it.icon === "berry"} />
						</div>
						<div className="font-medium">{it.title}</div>
						<p className="mt-1.5 text-sm leading-relaxed text-fg-2">{it.text}</p>
					</Reveal>
				))}
			</div>
		</section>
	);
}
