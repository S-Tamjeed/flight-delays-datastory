// Minimal static file server for the rendered site (docs/).
// Usage from the project root:  quarto run tools/serve.ts docs 4321
const root = Deno.args[0] ?? "docs";
const port = Number(Deno.args[1] ?? 4321);
const types: Record<string, string> = {
  html: "text/html; charset=utf-8", css: "text/css", js: "text/javascript", mjs: "text/javascript",
  json: "application/json", png: "image/png", svg: "image/svg+xml", woff: "font/woff",
  woff2: "font/woff2", ttf: "font/ttf", csv: "text/csv", ico: "image/x-icon",
};
Deno.serve({ port, hostname: "127.0.0.1" }, async (req) => {
  let path = decodeURIComponent(new URL(req.url).pathname);
  if (path.includes("..")) return new Response("Forbidden", { status: 403 });
  if (path.endsWith("/")) path += "index.html";
  try {
    const body = await Deno.readFile(root + path);
    const ext = path.split(".").pop()!.toLowerCase();
    return new Response(body, { headers: { "content-type": types[ext] ?? "application/octet-stream" } });
  } catch {
    return new Response("Not found", { status: 404 });
  }
});
