import Link from "next/link";
import Logo from "./Logo";
import { site } from "@/lib/site";

export default function Footer() {
	return (
		<footer className="border-t border-line">
			<div className="mx-auto flex max-w-6xl flex-col gap-6 px-5 py-10 text-sm text-fg-3 sm:flex-row sm:items-center">
				<div className="flex items-center gap-2.5">
					<Logo size={18} />
					<span>© {new Date().getFullYear()} Bramble UI. Not affiliated with Roblox.</span>
				</div>
				<div className="flex flex-wrap gap-5 sm:ml-auto">
					<Link href="/docs/" className="hover:text-fg">Docs</Link>
					<Link href="/docs/addons/" className="hover:text-fg">Addons</Link>
					<Link href="/docs/pro/" className="hover:text-fg">Pro</Link>
					<Link href="/pro/" className="hover:text-fg">Pro access</Link>
					<a href={site.repo} target="_blank" rel="noreferrer" className="hover:text-fg">GitHub</a>
					{site.discordUrl && (
						<a href={site.discordUrl} target="_blank" rel="noreferrer" className="hover:text-fg">Discord</a>
					)}
				</div>
			</div>
		</footer>
	);
}
