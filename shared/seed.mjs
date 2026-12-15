#!/usr/bin/env node
// Creates the demo flags from flags.json in your own Rollout Lab project, so the examples
// can run live. Needs Node 20+ and nothing else.
//
//   npx rolloutlab login                 # once, saves your token
//   node shared/seed.mjs demo            # project key (created if it doesn't exist)
//
// Settings: ROLLOUTLAB_TOKEN, ROLLOUTLAB_URL, ROLLOUTLAB_ENVIRONMENT (default development).
import { existsSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { fileURLToPath } from "node:url";

export async function seed({ url = "https://api.rolloutlab.dev", token, project, environment = "development", fetch: fetchImpl = fetch, log = console.log }) {
  const { flags } = JSON.parse(readFileSync(new URL("./flags.json", import.meta.url), "utf8"));
  const call = async (method, path, body) => {
    const res = await fetchImpl(`${url.replace(/\/$/, "")}/api/v1${path}`, {
      method,
      headers: { authorization: `Bearer ${token}`, "content-type": "application/json" },
      body: body === undefined ? undefined : JSON.stringify(body),
    });
    const text = await res.text();
    return { status: res.status, json: text ? JSON.parse(text) : null };
  };
  const p = encodeURIComponent(project);

  const created = await call("POST", "/projects", { key: project });
  if (created.status === 201) log(`Created project ${project}`);
  else if (created.status !== 409) throw new Error(`Couldn't create project ${project}: ${created.status} ${JSON.stringify(created.json)}`);

  for (const { key, kind, variations, config } of flags) {
    const f = await call("POST", `/projects/${p}/flags`, { key, kind, variations, description: "Rollout Lab example app", tags: ["example"] });
    if (f.status === 402) {
      log(`Skipped ${key}: ${f.json?.message ?? "not on your plan"}`);
      continue;
    }
    if (f.status !== 201 && f.status !== 409) throw new Error(`Couldn't create ${key}: ${f.status} ${JSON.stringify(f.json)}`);
    const { version: _v, ...cfg } = config;
    const c = await call("PUT", `/projects/${p}/flags/${encodeURIComponent(key)}/environments/${encodeURIComponent(environment)}`, {
      ...cfg,
      reason: "Rollout Lab example app",
    });
    if (c.status === 202) log(`${key}: waiting for approval (change request ${c.json?.id ?? ""})`);
    else if (c.status >= 300) throw new Error(`Couldn't configure ${key}: ${c.status} ${JSON.stringify(c.json)}`);
    else log(`${key}: ready in ${environment}`);
  }

  const proj = await call("GET", `/projects/${p}`);
  const env = proj.json?.environments?.find((e) => e.key === environment);
  return { serverKey: env?.serverKey };
}

if (process.argv[1] && fileURLToPath(import.meta.url) === process.argv[1]) {
  const project = process.argv[2] ?? process.env.ROLLOUTLAB_PROJECT;
  if (!project) {
    console.error("Usage: node shared/seed.mjs <project-key>");
    process.exit(1);
  }
  const cfgPath = join(process.env.XDG_CONFIG_HOME ?? join(homedir(), ".config"), "rolloutlab", "config.json");
  const saved = existsSync(cfgPath) ? JSON.parse(readFileSync(cfgPath, "utf8")) : {};
  const token = process.env.ROLLOUTLAB_TOKEN ?? saved.token;
  if (!token) {
    console.error("Not signed in. Run `npx rolloutlab login` or set ROLLOUTLAB_TOKEN.");
    process.exit(1);
  }
  const { serverKey } = await seed({
    url: process.env.ROLLOUTLAB_URL ?? saved.url,
    token,
    project,
    environment: process.env.ROLLOUTLAB_ENVIRONMENT,
  });
  console.log("");
  console.log(serverKey ? `Run an example live with ROLLOUTLAB_SERVER_KEY=${serverKey}` : "Copy the server key from the dashboard (Settings → SDK keys) and set ROLLOUTLAB_SERVER_KEY.");
}
