// Everything you might want to change on the site lives here.

export const site = {
	name: "Bramble",
	tagline: "A Roblox interface library that feels finished.",
	repo: "https://github.com/Pallockpro/Bramble",
	url: "https://bramble.thyanime.me",
	// Served by the site itself (scripts/copy-lib.mjs copies src/Bramble.luau into public/).
	raw: "https://bramble.thyanime.me/bramble.luau",
	// Public loader that downloads the encrypted Pro build and unlocks it with the buyer's key.
	proLoader: "https://bramble.thyanime.me/pro.luau",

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
