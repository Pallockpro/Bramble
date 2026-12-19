"use client";

import { useEffect, useRef, useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import Icon from "./Icon";
import CopyButton from "./CopyButton";
import { asset, site } from "@/lib/site";

const EASE = [0.22, 1, 0.36, 1];
const STORE = "bramble-pro-key";

// The Pro file is shipped encrypted (public/pro/bundle.json). The key the buyer types is the only
// way to decrypt it, so neither the key nor the file is ever readable in the site's source.
const fromB64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));

async function unlock(key) {
	if (!globalThis.crypto?.subtle) throw new Error("insecure");
	const bundle = await fetch(asset("/pro/bundle.json"), { cache: "no-store" }).then((r) => {
		if (!r.ok) throw new Error("missing");
		return r.json();
	});
	const material = await crypto.subtle.importKey(
		"raw",
		new TextEncoder().encode(key.trim().toUpperCase()),
		"PBKDF2",
		false,
		["deriveKey"],
	);
	const aes = await crypto.subtle.deriveKey(
		{ name: "PBKDF2", salt: fromB64(bundle.salt), iterations: bundle.iter, hash: "SHA-256" },
		material,
		{ name: "AES-GCM", length: 256 },
		false,
		["decrypt"],
	);
	let plain;
	try {
		plain = await crypto.subtle.decrypt({ name: "AES-GCM", iv: fromB64(bundle.iv) }, aes, fromB64(bundle.data));
	} catch {
		throw new Error("wrong");
	}
	return JSON.parse(new TextDecoder().decode(plain));
}

const MESSAGES = {
	wrong: "That key didn't work. Check it against your Discord ticket.",
	insecure: "This page needs a secure (https) connection to unlock. Try the https:// address.",
	missing: "Couldn't load the Pro bundle. Try again in a minute.",
};

// The setup code is highlighted at build time with a YOUR-KEY placeholder; show the buyer's own key.
const escapeHtml = (s) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const withKey = (html, key) => (key ? html.replaceAll("YOUR-KEY", escapeHtml(key)) : html);

function download(text) {
	const url = URL.createObjectURL(new Blob([text], { type: "text/plain" }));
	const a = document.createElement("a");
	a.href = url;
	a.download = "BramblePro.luau";
	a.click();
	setTimeout(() => URL.revokeObjectURL(url), 1000);
}

export default function ProUnlock({ docsHtml, quickstart }) {
	const [key, setKey] = useState("");
	const [state, setState] = useState("checking"); // checking | locked | busy | open
	const [error, setError] = useState("");
	const [shake, setShake] = useState(0);
	const [pro, setPro] = useState(null);
	const [unlockedKey, setUnlockedKey] = useState("");
	const input = useRef(null);

	const tryKey = async (k, remember) => {
		setState("busy");
		setError("");
		try {
			const data = await unlock(k);
			if (remember) localStorage.setItem(STORE, k.trim().toUpperCase());
			setUnlockedKey(k.trim().toUpperCase());
			setPro(data);
			setState("open");
		} catch (e) {
			setState("locked");
			if (!remember) {
				// A saved key from before the key changed: drop it and show the form quietly.
				if (e.message === "wrong") localStorage.removeItem(STORE);
				return;
			}
			setError(MESSAGES[e.message] || MESSAGES.missing);
			setShake((n) => n + 1);
		}
	};

	useEffect(() => {
		const saved = localStorage.getItem(STORE);
		if (saved) {
			tryKey(saved, false).then(() => {});
		} else {
			setState("locked");
		}
		// eslint-disable-next-line react-hooks/exhaustive-deps
	}, []);

	useEffect(() => {
		if (state === "locked") input.current?.focus();
	}, [state]);

	const lock = () => {
		localStorage.removeItem(STORE);
		setPro(null);
		setUnlockedKey("");
		setKey("");
		setState("locked");
	};

	if (state === "checking") {
		return <div className="min-h-[60dvh]" />;
	}

	return (
		<AnimatePresence mode="wait">
			{state !== "open" ? (
				<motion.section
					key="locked"
					initial={{ opacity: 0, y: 16, filter: "blur(8px)" }}
					animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
					exit={{ opacity: 0, y: -10, filter: "blur(6px)" }}
					transition={{ duration: 0.5, ease: EASE }}
					className="mx-auto flex min-h-[70dvh] max-w-md flex-col justify-center px-5 py-20"
				>
					<div className="mb-6 flex h-11 w-11 items-center justify-center rounded-xl border border-line-2 bg-ink-2 text-berry-2">
						<Icon name="key" size={20} />
					</div>
					<h1 className="text-3xl font-semibold tracking-[-0.03em]">Bramble Pro access</h1>
					<p className="mt-3 leading-relaxed text-fg-2">
						Enter the key from your Discord ticket to download Bramble Pro and read its setup guide.
					</p>

					<motion.form
						key={shake}
						animate={shake ? { x: [0, -9, 8, -6, 4, 0] } : {}}
						transition={{ duration: 0.4 }}
						onSubmit={(e) => {
							e.preventDefault();
							if (key.trim() && state !== "busy") tryKey(key, true);
						}}
						className="mt-8"
					>
						<label htmlFor="pro-key" className="mb-2 block text-sm text-fg-2">
							Key
						</label>
						<div className="flex gap-2">
							<input
								id="pro-key"
								ref={input}
								value={key}
								onChange={(e) => {
									setKey(e.target.value);
									if (error) setError("");
								}}
								autoComplete="off"
								spellCheck={false}
								placeholder="XXXXXXXXXXXX"
								className={`h-11 min-w-0 flex-1 rounded-lg border bg-ink-2 px-3.5 font-mono text-[14px] tracking-wider uppercase outline-none transition-colors placeholder:text-fg-3/50 focus:border-fg-3 ${
									error ? "border-[#de5a4e]/70" : "border-line-2"
								}`}
							/>
							<button
								type="submit"
								disabled={state === "busy" || !key.trim()}
								className="flex h-11 w-[104px] items-center justify-center rounded-lg bg-berry text-[15px] font-medium text-white transition-all hover:bg-berry-2 active:scale-[0.97] disabled:opacity-50"
							>
								{state === "busy" ? (
									<motion.span
										className="block h-4 w-4 rounded-full border-2 border-white/30 border-t-white"
										animate={{ rotate: 360 }}
										transition={{ repeat: Infinity, duration: 0.8, ease: "linear" }}
									/>
								) : (
									"Unlock"
								)}
							</button>
						</div>
						<AnimatePresence>
							{error && (
								<motion.p
									initial={{ opacity: 0, height: 0 }}
									animate={{ opacity: 1, height: "auto" }}
									exit={{ opacity: 0, height: 0 }}
									className="overflow-hidden pt-2.5 text-sm text-[#e7857b]"
								>
									{error}
								</motion.p>
							)}
						</AnimatePresence>
					</motion.form>

					<p className="mt-8 text-sm text-fg-3">
						Don&apos;t have a key? Pro is {site.proPrice} through a ticket in the{" "}
						<a href={site.discordUrl} target="_blank" rel="noreferrer" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
							Discord
						</a>
						.
					</p>
				</motion.section>
			) : (
				<motion.section
					key="open"
					initial={{ opacity: 0, y: 16, filter: "blur(8px)" }}
					animate={{ opacity: 1, y: 0, filter: "blur(0px)" }}
					transition={{ duration: 0.6, ease: EASE }}
					className="mx-auto max-w-3xl px-5 pt-14 pb-24"
				>
					<div className="flex flex-wrap items-center gap-3">
						<h1 className="text-3xl font-semibold tracking-[-0.03em]">Bramble Pro</h1>
						<span className="rounded-full bg-berry/15 px-2.5 py-0.5 text-xs font-medium text-berry-2">Unlocked</span>
						<button onClick={lock} className="ml-auto text-sm text-fg-3 hover:text-fg">
							Forget key on this device
						</button>
					</div>
					<p className="mt-3 text-fg-2">Thanks for buying Pro. Here's your file and how to set it up.</p>

					<div className="mt-8 flex flex-col gap-4 rounded-2xl border border-line bg-ink-2 p-5 sm:flex-row sm:items-center">
						<div className="flex h-11 w-11 shrink-0 items-center justify-center rounded-xl border border-line-2 text-berry-2">
							<Icon name="file" size={20} />
						</div>
						<div className="min-w-0 flex-1">
							<div className="font-mono text-[14px]">BramblePro.luau</div>
							<div className="mt-0.5 text-sm text-fg-3">
								Version {pro.version} · {Math.round(new Blob([pro.file]).size / 1024)} KB · built {pro.built}
							</div>
						</div>
						<div className="flex gap-2">
							<CopyButton text={pro.file} label="Copy source" className="h-10 border border-line-2 px-3 text-sm text-fg-2" />
							<button
								onClick={() => download(pro.file)}
								className="flex h-10 items-center gap-2 rounded-lg bg-fg px-4 text-sm font-medium text-ink transition-all hover:bg-white active:scale-[0.97]"
							>
								Download
							</button>
						</div>
					</div>

					<h2 className="mt-14 text-xl font-semibold tracking-tight">Set it up</h2>
					<ol className="mt-5 flex flex-col gap-6">
						{quickstart.map((step, i) => (
							<li key={i} className="flex gap-4">
								<span className="flex h-7 w-7 shrink-0 items-center justify-center rounded-full border border-line-2 font-mono text-xs text-fg-2">
									{i + 1}
								</span>
								<div className="min-w-0 flex-1">
									<div className="font-medium">{step.title}</div>
									<p className="mt-1 text-[15px] leading-relaxed text-fg-2">{step.text}</p>
									{step.html && (
										<div className="relative mt-3">
											<pre className="code scroll-thin overflow-x-auto rounded-xl border border-line bg-ink-2 p-4 pr-12 text-[#d9d3c9]">
												<code dangerouslySetInnerHTML={{ __html: withKey(step.html, unlockedKey) }} />
											</pre>
											<CopyButton
												text={unlockedKey ? step.code.replaceAll("YOUR-KEY", unlockedKey) : step.code}
												className="absolute top-2.5 right-2.5"
											/>
										</div>
									)}
								</div>
							</li>
						))}
					</ol>

					<div className="mt-16 border-t border-line pt-10">
						<div className="mb-6 text-sm font-medium text-berry-2">Pro docs</div>
						<article className="prose" dangerouslySetInnerHTML={{ __html: docsHtml }} />
					</div>

					<p className="mt-12 text-sm text-fg-3">
						Stuck? Ask in your ticket on the{" "}
						<a href={site.discordUrl} target="_blank" rel="noreferrer" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
							Discord
						</a>
						. Please don&apos;t share the file or the key.
					</p>
				</motion.section>
			)}
		</AnimatePresence>
	);
}
