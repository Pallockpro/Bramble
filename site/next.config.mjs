// Static export for GitHub Pages, served at the root of https://bramble.thyanime.me/.
// To host it under a sub-path instead (e.g. pallockpro.github.io/Bramble), build with
// NEXT_PUBLIC_BASE_PATH=/Bramble.
const basePath = process.env.NEXT_PUBLIC_BASE_PATH || "";

export default {
	turbopack: { root: import.meta.dirname },
	output: "export",
	basePath,
	trailingSlash: true,
	images: { unoptimized: true },
};
