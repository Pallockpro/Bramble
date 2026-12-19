// Copies the free library and its addons into public/ so the site serves them:
//   https://bramble.thyanime.me/bramble.luau
//   https://bramble.thyanime.me/addons/Stats.luau
// Runs before `npm run dev` and `npm run build`, so the site always serves the file in src/.
import { copyFileSync, mkdirSync, readdirSync } from "node:fs";
import { join } from "node:path";

const root = join(import.meta.dirname, "..", "..");
const pub = join(import.meta.dirname, "..", "public");

copyFileSync(join(root, "src", "Bramble.luau"), join(pub, "bramble.luau"));
mkdirSync(join(pub, "addons"), { recursive: true });
const addons = readdirSync(join(root, "addons")).filter((f) => f.endsWith(".luau"));
for (const f of addons) copyFileSync(join(root, "addons", f), join(pub, "addons", f));
console.log(`copied bramble.luau and ${addons.length} addons into public/`);
