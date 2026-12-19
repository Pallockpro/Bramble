// Everything you might want to change on the site lives here.

export const site = {
	name: "Bramble",
	tagline: "A Roblox interface library that feels finished.",
	repo: "https://github.com/Pallockpro/Bramble",
	raw: "https://raw.githubusercontent.com/Pallockpro/Bramble/main/src/Bramble.luau",

	// Buying Pro and donating both happen through a ticket in the Discord server.
	// Left empty, a button says "Opening soon" instead of linking anywhere.
	discordUrl: "https://discord.gg/8Bc9jXXEFw",
	buyUrl: "https://discord.gg/8Bc9jXXEFw",
	donateUrl: "https://discord.gg/8Bc9jXXEFw",

	proPrice: "$5",
	proPriceNote: "one time",
};

export const basePath = process.env.NEXT_PUBLIC_BASE_PATH || "";
export const asset = (p) => basePath + p;
