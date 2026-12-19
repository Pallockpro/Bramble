import ProUnlock from "@/components/ProUnlock";
import { loadDoc } from "@/lib/docs";
import { highlight } from "@/lib/highlight";
import { site } from "@/lib/site";

export const metadata = { title: "Pro access" };

const quickstart = [
	{
		title: "Load Pro with your key",
		text: "Use this line in place of the free loadstring. The loader downloads Pro from this site and unlocks it with your key, and everything written for free Bramble keeps working. If your script is public, obfuscate it, since the key is in it.",
		code: `local Pro = loadstring(game:HttpGet("${site.proLoader}"))()
local Bramble = Pro("YOUR-KEY")
print(Bramble.Edition) --> "Pro"`,
	},
	{
		title: "Or use the file",
		text: "Download BramblePro.luau above and paste it into a ModuleScript, or upload it to a host only you control. Don't put it anywhere public.",
		code: `local Bramble = require(game.ReplicatedStorage.BramblePro)`,
	},
	{
		title: "Turn on the Pro features",
		text: "One line adds a Settings tab with themes, accent, font, roundness, size, sounds, watermark and saved configs. Give elements a Flag and they're saved in configs too.",
		code: `local Window = Bramble:CreateWindow({
	Title = "My Script",
	SoundPack = "Chime",
	StartupSound = true,
	AutoLoad = true,
	Appearance = { Theme = "Midnight", Accent = "#7C9CFF" },
})

local Main = Window:Tab({ Title = "Main", Icon = "rocket" })
local ESP = Main:Section("ESP")
ESP:ColorPicker({ Title = "ESP colour", Default = "#4FB0FF", Flag = "EspColour" })
ESP:Progress({ Title = "Loading", Value = 40 })

Window:SettingsTab()`,
	},
];

export default function ProPage() {
	const doc = loadDoc("pro");
	// The guide above covers loading, so the docs start at their first real section.
	const html = doc.html.replace(/^[\s\S]*?(?=<h2 id="window-options")/, "");
	const steps = quickstart.map(({ code, ...s }) => ({ ...s, code: code || null, html: code ? highlight(code, "lua") : null }));
	return (
		<main>
			<ProUnlock docsHtml={html} quickstart={steps} />
		</main>
	);
}
