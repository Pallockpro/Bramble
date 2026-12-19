import Link from "next/link";
import DocsNav from "./DocsNav";
import Reveal from "./Reveal";
import { pages } from "@/lib/docs";
import { site } from "@/lib/site";

export default function DocPage({ doc }) {
	const i = pages.findIndex((p) => p.slug === doc.slug);
	const next = pages[i + 1];
	const prev = pages[i - 1];
	const href = (p) => `/docs/${p.slug ? p.slug + "/" : ""}`;
	return (
		<main className="mx-auto flex max-w-6xl gap-12 px-5 pt-10 pb-24">
			<aside className="sticky top-24 hidden max-h-[calc(100dvh-7rem)] w-60 shrink-0 self-start overflow-y-auto pr-2 lg:block">
				<DocsNav pages={pages} current={doc.slug} headings={doc.headings} />
			</aside>
			<div className="min-w-0 flex-1">
				<div className="mb-8 flex gap-2 overflow-x-auto lg:hidden">
					{pages.map((p) => (
						<Link
							key={p.slug}
							href={href(p)}
							className={`shrink-0 rounded-lg border px-3 py-1.5 text-sm ${p.slug === doc.slug ? "border-fg-3 bg-ink-3 text-fg" : "border-line text-fg-2"}`}
						>
							{p.short}
						</Link>
					))}
				</div>
				<Reveal y={10}>
					<article className="prose max-w-3xl" dangerouslySetInnerHTML={{ __html: doc.html }} />
				</Reveal>
				<div className="mt-16 grid max-w-3xl gap-3 sm:grid-cols-2">
					{prev ? (
						<Link href={href(prev)} className="rounded-xl border border-line p-4 transition-colors hover:border-line-2 hover:bg-ink-2">
							<div className="text-xs text-fg-3">Previous</div>
							<div className="mt-1 font-medium">{prev.short}</div>
						</Link>
					) : (
						<span />
					)}
					{next && (
						<Link href={href(next)} className="rounded-xl border border-line p-4 text-right transition-colors hover:border-line-2 hover:bg-ink-2">
							<div className="text-xs text-fg-3">Next</div>
							<div className="mt-1 font-medium">{next.short}</div>
						</Link>
					)}
				</div>
				{site.discordUrl && (
					<p className="mt-10 max-w-3xl text-sm text-fg-3">
						Something unclear?{" "}
						<a className="underline decoration-line-2 underline-offset-4 hover:text-fg" href={site.discordUrl} target="_blank" rel="noreferrer">
							Ask in the Discord
						</a>
						.
					</p>
				)}
			</div>
		</main>
	);
}
