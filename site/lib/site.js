// Everything you might want to change on the site lives here.

export const site = {
	name: "Bramble",
	tagline: "A Roblox interface library that feels finished.",
	repo: "https://github.com/Pallockpro/Bramble",
	raw: "https://raw.githubusercontent.com/Pallockpro/Bramble/main/src/Bramble.luau",

	// Where the "Buy Pro" and "Donate" buttons go. Paste your store and donation links in here
	// (Sellix, Ko-fi, Patreon, a Discord ticket channel...). Left empty, the buttons say
	// "Opening soon" instead of linking anywhere.
	buyUrl: "",
	donateUrl: "",
	discordUrl: "",

	proPrice: "$5",
	proPriceNote: "one time",
};

export const basePath = process.env.NEXT_PUBLIC_BASE_PATH || "";
export const asset = (p) => basePath + p;
