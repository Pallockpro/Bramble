import DocPage from "@/components/DocPage";
import { loadDoc } from "@/lib/docs";

export const metadata = { title: "Documentation" };

export default function Docs() {
	return <DocPage doc={loadDoc("")} />;
}
