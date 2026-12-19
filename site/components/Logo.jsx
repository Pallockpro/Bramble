import { asset } from "@/lib/site";

export default function Logo({ size = 22, className = "" }) {
	return <img src={asset("/logo.svg")} width={size} height={size} alt="" className={className} />;
}
