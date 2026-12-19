import { GeistSans } from "geist/font/sans";
import { GeistMono } from "geist/font/mono";
import Nav from "@/components/Nav";
import Footer from "@/components/Footer";
import { asset } from "@/lib/site";
import "./globals.css";

export const metadata = {
	title: { default: "Bramble UI", template: "%s · Bramble UI" },
	description:
		"A client-side interface library for Roblox in one Luau file. Tabs, sliders, key binds, a key system, themes and addons.",
	icons: { icon: asset("/logo.svg") },
};

export const viewport = { themeColor: "#0e0d0d" };

export default function RootLayout({ children }) {
	return (
		<html lang="en" className={`${GeistSans.variable} ${GeistMono.variable}`}>
			<body>
				<Nav />
				{children}
				<Footer />
			</body>
		</html>
	);
}
