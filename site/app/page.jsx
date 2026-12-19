import Hero from "@/components/Hero";
import Features from "@/components/Features";
import Themes from "@/components/Themes";
import Grid from "@/components/Grid";
import Pricing from "@/components/Pricing";
import Faq from "@/components/Faq";

export default function Home() {
	return (
		<main>
			<Hero />
			<Features />
			<Themes />
			<Grid />
			<Pricing />
			<Faq />
		</main>
	);
}
