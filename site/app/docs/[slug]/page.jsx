import { notFound } from "next/navigation";
import DocPage from "@/components/DocPage";
import { loadDoc, pages } from "@/lib/docs";

export const dynamicParams = false;

export function generateStaticParams() {
	return pages.filter((p) => p.slug).map((p) => ({ slug: p.slug }));
}

export async function generateMetadata({ params }) {
	const { slug } = await params;
	const page = pages.find((p) => p.slug === slug);
	return { title: page ? page.title : "Docs" };
}

export default async function Doc({ params }) {
	const { slug } = await params;
	const doc = loadDoc(slug);
	if (!doc) notFound();
	return <DocPage doc={doc} />;
}
