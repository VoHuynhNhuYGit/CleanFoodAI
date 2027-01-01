CREATE TABLE menus(
  profile_id TEXT NOT NULL REFERENCES profiles ON DELETE CASCADE,
  id TEXT NOT NULL,
  snapshot TEXT NOT NULL,
  updated_at INTEGER NOT NULL,
  PRIMARY KEY(profile_id, id)
);
