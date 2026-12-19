import hljs from "highlight.js/lib/core";
import lua from "highlight.js/lib/languages/lua";
import bash from "highlight.js/lib/languages/bash";
import json from "highlight.js/lib/languages/json";

hljs.registerLanguage("lua", lua);
hljs.registerLanguage("luau", lua);
hljs.registerLanguage("bash", bash);
hljs.registerLanguage("json", json);

export function highlight(code, lang = "lua") {
	const l = hljs.getLanguage(lang) ? lang : "lua";
	try {
		return hljs.highlight(code, { language: l }).value;
	} catch {
		return code.replace(/[&<>]/g, (c) => ({ "&": "&amp;", "<": "&lt;", ">": "&gt;" })[c]);
	}
}
