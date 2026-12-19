import CodePanel from "./CodePanel";
import Reveal from "./Reveal";
import Icon from "./Icon";

const rows = [
	{
		kicker: "Building",
		title: "A full tab in a dozen lines.",
		text: "Windows, tabs, sections and elements chain the way you'd expect. Every element takes a Callback and an optional Flag, and nothing needs assets or setup.",
		points: ["Button, Toggle, Slider, Dropdown, Input, Keybind, Paragraph, Hero", "Sidebar groups, icons and your avatar at the bottom", "Drag to move, pull the corner to resize"],
		file: "farm.client.luau",
		code: `
local Window = Bramble:CreateWindow({ Title = "Orchard" })
local Main = Window:Tab({ Title = "Main", Icon = "home" })
local Farm = Main:Section("Farming")

Farm:Toggle({
	Title = "Auto harvest",
	Flag = "AutoHarvest",
	Callback = function(on)
		getgenv().harvest = on
	end,
})
Farm:Slider({ Title = "Radius", Min = 5, Max = 80 })
Farm:Dropdown({
	Title = "Crop",
	Values = { "Wheat", "Berries", "Pumpkin" },
})`,
	},
	{
		kicker: "Key system",
		title: "Free and Premium, built in.",
		text: "Point it at Panda Auth or your own checker. Mark any tab or element Premium and it stays locked until a key unlocks it, with a badge in the title bar.",
		points: ["Continue free, or require a key with free and premium keys", "Locked rows show why, and unlock in place", "DefaultTab sends everyone to your welcome page"],
		file: "keys.client.luau",
		code: `
local Window = Bramble:CreateWindow({
	Title = "Orchard",
	DefaultTab = "Welcome",
	KeySystem = {
		GetKeyLink = "https://example.com/get-key",
		FreeButton = false,
		Validate = function(key)
			-- your own check, e.g. Panda Auth
			local tier = checkKey(key)
			if tier then
				return true, tier -- "Free" or "Premium"
			end
			return false, "That key didn't work."
		end,
	},
})

Window:Tab({ Title = "Teleports", Premium = true })`,
	},
	{
		kicker: "Key binds",
		title: "Players bind anything to a key.",
		text: "Hover a toggle or button, click Bind and press a key. It works with the menu hidden, with a small note so players know it fired. Hold mode is there too.",
		points: ["Per-element binds, saved with configs in Pro", "Rebind the menu key from the profile chip", "Minimizes into a pill and grows back out"],
		file: "binds.client.luau",
		code: `
Farm:Toggle({
	Title = "Auto harvest",
	Keybind = "H", -- players can rebind it
})

Farm:Keybind({
	Title = "Boost",
	Mode = "Hold",
	Callback = function(held)
		setBoost(held)
	end,
})`,
	},
];

export default function Features() {
	return (
		<section id="features" className="mx-auto max-w-6xl scroll-mt-20 px-5 py-24">
			<Reveal className="mx-auto mb-20 max-w-2xl text-center">
				<h2 className="text-[clamp(2rem,4.5vw,3.2rem)] leading-[1.08] font-semibold tracking-[-0.035em]">
					Write less. Ship something that looks right.
				</h2>
				<p className="mt-4 text-fg-2">The API stays small. The details are already handled.</p>
			</Reveal>
			<div className="flex flex-col gap-28">
				{rows.map((r, i) => (
					<div key={r.title} className="grid items-center gap-10 md:grid-cols-2 md:gap-14">
						<Reveal className={`min-w-0 ${i % 2 ? "md:order-2" : ""}`} y={28}>
							<CodePanel code={r.code} file={r.file} />
						</Reveal>
						<Reveal delay={0.1} y={28}>
							<div className="mb-3 text-sm font-medium text-berry-2">{r.kicker}</div>
							<h3 className="text-[clamp(1.6rem,3vw,2.2rem)] leading-tight font-semibold tracking-[-0.03em]">{r.title}</h3>
							<p className="mt-4 leading-relaxed text-fg-2">{r.text}</p>
							<ul className="mt-6 flex flex-col gap-3">
								{r.points.map((p) => (
									<li key={p} className="flex items-start gap-3 text-[15px] text-fg-2">
										<span className="mt-0.5 text-berry-2">
											<Icon name="check" size={16} stroke={2} />
										</span>
										{p}
									</li>
								))}
							</ul>
						</Reveal>
					</div>
				))}
			</div>
		</section>
	);
}
