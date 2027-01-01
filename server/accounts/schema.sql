-- خادم حسابات تطبيقات بلال (كناش، صيانة السيارة...). الجداول تبدأ بـ acct_ لأنها داخل قاعدة D1 مشتركة.
CREATE TABLE IF NOT EXISTS acct_users (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  email TEXT NOT NULL UNIQUE,
  salt TEXT NOT NULL,
  hash TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  pw_changed_at INTEGER NOT NULL
);
CREATE TABLE IF NOT EXISTS acct_sessions (
  token_hash TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL,
  app TEXT NOT NULL,
  created_at INTEGER NOT NULL
) WITHOUT ROWID;
CREATE INDEX IF NOT EXISTS acct_sessions_user ON acct_sessions(user_id);
CREATE TABLE IF NOT EXISTS acct_backups (
  user_id INTEGER NOT NULL,
  app TEXT NOT NULL,
  data TEXT NOT NULL,
  size INTEGER NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY (user_id, app)
) WITHOUT ROWID;
CREATE TABLE IF NOT EXISTS acct_resets (
  token_hash TEXT PRIMARY KEY,
  user_id INTEGER NOT NULL,
  expires_at INTEGER NOT NULL
) WITHOUT ROWID;
CREATE TABLE IF NOT EXISTS acct_rl (
  k TEXT PRIMARY KEY,
  n INTEGER NOT NULL,
  reset_at INTEGER NOT NULL
) WITHOUT ROWID;
