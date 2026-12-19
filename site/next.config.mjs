// Static export for GitHub Pages. The site lives at /Bramble on pallockpro.github.io,
// so the deploy workflow sets NEXT_PUBLIC_BASE_PATH=/Bramble. Locally it is served from /.
const basePath = process.env.NEXT_PUBLIC_BASE_PATH || "";

export default {
	turbopack: { root: import.meta.dirname },
	output: "export",
	basePath,
	trailingSlash: true,
	images: { unoptimized: true },
};
