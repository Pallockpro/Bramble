import { highlight } from "@/lib/highlight";
import CopyButton from "./CopyButton";

// Server component: highlighting happens at build time, so no highlighter ships to the browser.
export default function CodePanel({ code, file = "main.client.luau", className = "" }) {
	const html = highlight(code.trim(), "lua");
	return (
		<div className={`overflow-hidden rounded-2xl border border-line bg-ink-2 ${className}`}>
			<div className="flex h-11 items-center gap-2 border-b border-line px-4">
				<span className="h-2.5 w-2.5 rounded-full bg-line-2" />
				<span className="h-2.5 w-2.5 rounded-full bg-line-2" />
				<span className="h-2.5 w-2.5 rounded-full bg-line-2" />
				<span className="ml-2 font-mono text-xs text-fg-3">{file}</span>
				<CopyButton text={code.trim()} className="ml-auto" />
			</div>
			<pre className="code scroll-thin overflow-x-auto p-5 text-[#d9d3c9]">
				<code dangerouslySetInnerHTML={{ __html: html }} />
			</pre>
		</div>
	);
}
