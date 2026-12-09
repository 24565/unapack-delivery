import { Hono } from "hono";

const app = new Hono();

app.get("/api/health", (c) => {
  return c.json({
    ok: true,
    service: "unapack-delivery",
    hasDb: Boolean(c.env.DB),
    timestamp: new Date().toISOString(),
  });
});

app.get("/api/switches", async (c) => {
  if (!c.env.DB) {
    return c.json(
      { ok: false, error: "D1 바인딩(DB)이 아직 연결되지 않았습니다." },
      503
    );
  }
  const { results } = await c.env.DB.prepare(
    "SELECT name, on_, changed_by, changed_at FROM app_switch ORDER BY name"
  ).all();
  return c.json({ ok: true, switches: results });
});

app.post("/api/switches/:name", async (c) => {
  if (!c.env.DB) {
    return c.json(
      { ok: false, error: "D1 바인딩(DB)이 아직 연결되지 않았습니다." },
      503
    );
  }
  const name = c.req.param("name");
  const body = await c.req.json().catch(() => ({}));
  const onVal = body.on ? 1 : 0;

  await c.env.DB.prepare(
    "INSERT INTO app_switch (name, on_, changed_at) VALUES (?, ?, datetime('now')) ON CONFLICT(name) DO UPDATE SET on_ = excluded.on_, changed_at = datetime('now')"
  )
    .bind(name, onVal)
    .run();

  return c.json({ ok: true, name, on: Boolean(onVal) });
});

app.all("*", (c) => {
  return c.env.ASSETS.fetch(c.req.raw);
});

export default app;
