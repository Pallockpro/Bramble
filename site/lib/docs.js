import fs from "node:fs";
import path from "node:path";
import { Marked } from "marked";
import { gfmHeadingId, getHeadingList } from "marked-gfm-heading-id";
import { markedHighlight } from "marked-highlight";
import { highlight } from "./highlight";
import { basePath } from "./site";

// The site renders the same markdown files that live in the repo's docs/ folder,
// so the two never drift apart.
const DOCS_DIR = path.join(process.cwd(), "..", "docs");

export const pages = [
	{ slug: "", file: "DOCS.md", title: "Documentation", short: "Getting started" },
	{ slug: "addons", file: "ADDONS.md", title: "Addons", short: "Writing addons" },
	{ slug: "pro", file: "PRO.md", title: "Bramble Pro", short: "Bramble Pro" },
];

function rewriteLink(href) {
	if (!href || /^(https?:|mailto:|#)/.test(href)) return href;
	const [file, hash] = href.split("#");
	const page = pages.find((p) => p.file === file);
	if (page) return `${basePath}/docs/${page.slug ? page.slug + "/" : ""}${hash ? "#" + hash : ""}`;
	// Files the site serves itself (scripts/copy-lib.mjs): the library and the addons.
	const rel = path.posix.normalize(path.posix.join("docs", file));
	if (rel === "src/Bramble.luau") return `${basePath}/bramble.luau`;
	if (/^addons\/[\w-]+\.luau$/.test(rel)) return `${basePath}/${rel}`;
	return `${basePath}/docs/`;
}

export function loadDoc(slug) {
	const page = pages.find((p) => p.slug === slug);
	if (!page) return null;
	let md = fs.readFileSync(path.join(DOCS_DIR, page.file), "utf8");

	// Drop the hand-written contents list at the top: the sidebar shows the same thing.
	md = md.replace(/^((?:- \[[^\]]+\]\(#[^)]+\)\s*\n)+)/m, "");

	const marked = new Marked(
		gfmHeadingId(),
		markedHighlight({
			langPrefix: "hljs language-",
			highlight: (code, lang) => highlight(code, lang || "lua"),
		}),
		{
			gfm: true,
			walkTokens(token) {
				if (token.type === "link") token.href = rewriteLink(token.href);
				if (token.type === "image" && !/^https?:/.test(token.href)) {
					token.href = `${basePath}/` + path.posix.normalize(path.posix.join("docs", token.href));
				}
			},
		},
	);
	const html = marked.parse(md);
	const headings = getHeadingList()
		.filter((h) => h.level === 2)
		.map((h) => ({ id: h.id, text: h.text.replace(/<[^>]+>/g, "").replace(/&amp;/g, "&").replace(/&#39;/g, "'") }));
	return { ...page, html, headings };
}
