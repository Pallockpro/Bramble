"use client";

import { useEffect, useRef, useState } from "react";
import { AnimatePresence, motion } from "motion/react";
import Icon from "./Icon";
import CopyButton from "./CopyButton";
import { asset, site } from "@/lib/site";

const EASE = [0.22, 1, 0.36, 1];
const STORE = "bramble-pro-key";

// public/pro/bundle.json is a key check: the version and build date, encrypted with a master key,
// plus that master key locked once per buyer key. It holds no Pro source. A wrong key fails
// AES-GCM's check on every entry, so the page never needs the keys themselves.
const fromB64 = (s) => Uint8Array.from(atob(s), (c) => c.charCodeAt(0));

async function checkKey(key) {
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
	const unlock = (box, secret) => crypto.subtle.decrypt({ name: "AES-GCM", iv: fromB64(box.iv) }, secret, fromB64(box.data));
	let plain;
	try {
		const raw = await Promise.any(bundle.keys.map((entry) => unlock(entry, aes)));
		const master = await crypto.subtle.importKey("raw", raw, "AES-GCM", false, ["decrypt"]);
		plain = await unlock(bundle, master);
	} catch {
		throw new Error("wrong");
	}
	return JSON.parse(new TextDecoder().decode(plain));
}

const MESSAGES = {
	wrong: "That key didn't work. Check it against your Discord ticket.",
	insecure: "This page needs a secure (https) connection to check keys. Try the https:// address.",
	missing: "Couldn't reach the key check. Try again in a minute.",
};

// Code is highlighted at build time with a YOUR-KEY placeholder; show the buyer's own key.
const escapeHtml = (s) => s.replace(/[&<>"']/g, (c) => `&#${c.charCodeAt(0)};`);
const withKey = (text, key, html) => (key ? text.replaceAll("YOUR-KEY", html ? escapeHtml(key) : key) : text);

function Code({ code, html, keyValue, title, label }) {
	return (
		<div className="overflow-hidden rounded-xl border border-line bg-ink-2">
			<div className="flex items-center justify-between border-b border-line py-1.5 pr-1.5 pl-4">
				<span className="font-mono text-xs text-fg-3">{title}</span>
				<CopyButton text={withKey(code, keyValue, false)} label={label} />
			</div>
			<pre className="code scroll-thin overflow-x-auto p-4 text-[#d9d3c9]">
				<code dangerouslySetInnerHTML={{ __html: withKey(html, keyValue, true) }} />
			</pre>
		</div>
	);
}

const C = ({ children }) => <code className="font-mono text-[13.5px] text-fg">{children}</code>;
const LAUNCH = [
	<>
		<span className="text-fg">Line 1</span> downloads the Pro loader from bramble.thyanime.me.
	</>,
	<>
		<span className="text-fg">Line 2</span> gives it your key. The loader downloads the encrypted Pro build and checks the
		key. A wrong key stops the script here with &quot;that key didn&apos;t work&quot;.
	</>,
	<>
		<span className="text-fg">The right key</span> unlocks Pro in memory and returns it as <C>Bramble</C>, the same object
		the free version gives you. Nothing is saved to the player&apos;s device.
	</>,
];

export default function ProUnlock({ docsHtml, loader, example }) {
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
			const data = await checkKey(k);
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
			tryKey(saved, false);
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
						Enter the key from your Discord ticket to get your Pro loadstring and the setup guide.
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
						<span className="rounded-full bg-berry/15 px-2.5 py-0.5 text-xs font-medium text-berry-2">
							Unlocked{pro?.version ? ` · v${pro.version}` : ""}
						</span>
						<button onClick={lock} className="ml-auto text-sm text-fg-3 hover:text-fg">
							Forget key on this device
						</button>
					</div>
					<p className="mt-3 text-fg-2">
						Your key works. Pro launches from a loadstring, the same way as the free version, with your key on the
						second line.
					</p>

					<h2 className="mt-12 flex items-center gap-3 text-xl font-semibold tracking-tight">
						<span className="flex h-7 w-7 items-center justify-center rounded-full border border-line-2 font-mono text-xs text-fg-2">1</span>
						Your loadstring
					</h2>
					<p className="mt-2 mb-4 text-[15px] leading-relaxed text-fg-2">
						Put these two lines at the top of your script, where the free loadstring would go, and run the script in
						your executor.
					</p>
					<Code code={loader.code} html={loader.html} keyValue={unlockedKey} title="Top of your script" label="Copy loadstring" />

					<div className="mt-6 rounded-xl border border-line bg-ink-2/60 p-5">
						<div className="text-sm font-medium">What happens when it runs</div>
						<ol className="mt-3 flex flex-col gap-2.5">
							{LAUNCH.map((text, i) => (
								<li key={i} className="flex gap-3 text-[14.5px] leading-relaxed text-fg-2">
									<span className="mt-[3px] font-mono text-xs text-fg-3">{i + 1}.</span>
									<span>{text}</span>
								</li>
							))}
						</ol>
					</div>

					<h2 className="mt-14 flex items-center gap-3 text-xl font-semibold tracking-tight">
						<span className="flex h-7 w-7 items-center justify-center rounded-full border border-line-2 font-mono text-xs text-fg-2">2</span>
						Build your window
					</h2>
					<p className="mt-2 mb-4 text-[15px] leading-relaxed text-fg-2">
						Everything in the free docs works the same. <C>Window:SettingsTab()</C>{" "}
						adds the Pro settings page with themes, accent, font, roundness, size, shadow, sounds and saved configs.
					</p>
					<Code code={example.code} html={example.html} keyValue="" title="Example" label="Copy" />

					<p className="mt-6 text-sm leading-relaxed text-fg-3">
						If you share your script, obfuscate it first, since the key is in it. Please don&apos;t post or resell your key.
					</p>

					<div className="mt-16 border-t border-line pt-10">
						<div className="mb-6 text-sm font-medium text-berry-2">Pro docs</div>
						<article className="prose" dangerouslySetInnerHTML={{ __html: docsHtml }} />
					</div>

					<p className="mt-12 text-sm text-fg-3">
						Stuck? Ask in your ticket on the{" "}
						<a href={site.discordUrl} target="_blank" rel="noreferrer" className="text-fg-2 underline decoration-line-2 underline-offset-4 hover:text-fg">
							Discord
						</a>
						.
					</p>
				</motion.section>
			)}
		</AnimatePresence>
	);
}
