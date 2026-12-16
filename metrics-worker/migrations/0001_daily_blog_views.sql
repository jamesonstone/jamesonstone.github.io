CREATE TABLE daily_blog_views (
  day TEXT NOT NULL,
  path TEXT NOT NULL,
  views INTEGER NOT NULL CHECK (views > 0),
  PRIMARY KEY (day, path)
) WITHOUT ROWID;
