import Link from "next/link";

export default function NotFound() {
	return (
		<main className="mx-auto flex min-h-[60dvh] max-w-xl flex-col items-center justify-center px-5 text-center">
			<div className="font-mono text-sm text-berry-2">404</div>
			<h1 className="mt-3 text-3xl font-semibold tracking-tight">This page fell off the bush.</h1>
			<Link href="/" className="mt-8 rounded-lg border border-line-2 px-4 py-2 text-sm hover:bg-ink-3">
				Back home
			</Link>
		</main>
	);
}
