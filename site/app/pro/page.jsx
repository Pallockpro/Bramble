import ProUnlock from "@/components/ProUnlock";
import { loadDoc } from "@/lib/docs";
import { highlight } from "@/lib/highlight";
import { site } from "@/lib/site";

export const metadata = { title: "Pro access" };

const loader = `local Pro = loadstring(game:HttpGet("${site.proLoader}"))()
local Bramble = Pro("YOUR-KEY")`;

const example = `local Window = Bramble:CreateWindow({
	Title = "My Script",
	SoundPack = "Chime",
	AutoLoad = true,
	Appearance = { Theme = "Midnight", Accent = "#7C9CFF" },
})

local Main = Window:Tab({ Title = "Main", Icon = "rocket" })
local Player = Main:Section("Player")
Player:Toggle({ Title = "Auto sprint", Flag = "Sprint" })
Player:ColorPicker({ Title = "ESP colour", Default = "#4FB0FF", Flag = "EspColour" })

Window:SettingsTab()`;

export default function ProPage() {
	const doc = loadDoc("pro");
	// The page above covers loading, so the docs start at their first real section.
	const html = doc.html.replace(/^[\s\S]*?(?=<h2 id="window-options")/, "");
	return (
		<main>
			<ProUnlock
				docsHtml={html}
				loader={{ code: loader, html: highlight(loader, "lua") }}
				example={{ code: example, html: highlight(example, "lua") }}
			/>
		</main>
	);
}
