-- UNAPACK 배송 시스템 초기 D1(SQLite) 스키마
-- 실행: npx wrangler d1 migrations apply unapack-delivery-db --local (또는 --remote)

CREATE TABLE IF NOT EXISTS users (
  id            TEXT PRIMARY KEY,
  email         TEXT NOT NULL UNIQUE,
  password_hash TEXT NOT NULL,
  name          TEXT,
  role          TEXT NOT NULL DEFAULT 'staff' CHECK (role IN ('super', 'admin', 'uploader', 'driver', 'tester', 'staff')),
  want_role     TEXT CHECK (want_role IN ('driver', 'staff')),
  driver        TEXT,
  status        TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'approved', 'rejected')),
  fails         INTEGER NOT NULL DEFAULT 0,
  locked        INTEGER NOT NULL DEFAULT 0,
  locked_at     TEXT,
  decided_by    TEXT,
  decided_at    TEXT,
  created_at    TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE TABLE IF NOT EXISTS app_switch (
  name        TEXT PRIMARY KEY,
  on_         INTEGER NOT NULL DEFAULT 0,
  changed_by  TEXT,
  changed_at  TEXT NOT NULL DEFAULT (datetime('now'))
);

INSERT OR IGNORE INTO app_switch (name, on_) VALUES ('url_access', 1);
INSERT OR IGNORE INTO app_switch (name, on_) VALUES ('pw_lock', 0);
