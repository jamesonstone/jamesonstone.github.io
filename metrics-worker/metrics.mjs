export const archivePath = '/blog/';
const reportDays = 30;
const dayMs = 24 * 60 * 60 * 1000;

function utcDay(date) {
  return date.toISOString().slice(0, 10);
}

export async function recordView(db, path, date) {
  await db.prepare(
    'INSERT INTO daily_blog_views (day, path, views) VALUES (?, ?, 1) ' +
    'ON CONFLICT (day, path) DO UPDATE SET views = views + 1',
  ).bind(utcDay(date), path).run();
}

export async function readMetrics(db, now) {
  const today = new Date(utcDay(now)).getTime();
  const days = Array.from({ length: reportDays }, (_, index) =>
    utcDay(new Date(today - (reportDays - index - 1) * dayMs)));
  const start = days[0];
  const end = days.at(-1);
  const [daily, popular, distinct] = await db.batch([
    db.prepare(
      'SELECT day, SUM(views) AS views, SUM(CASE WHEN path <> ? THEN views ELSE 0 END) AS postViews ' +
      'FROM daily_blog_views WHERE day BETWEEN ? AND ? GROUP BY day',
    ).bind(archivePath, start, end),
    db.prepare(
      'SELECT path, SUM(views) AS views FROM daily_blog_views ' +
      'WHERE day BETWEEN ? AND ? AND path <> ? GROUP BY path ORDER BY views DESC, path LIMIT 10',
    ).bind(start, end, archivePath),
    db.prepare(
      'SELECT COUNT(DISTINCT path) AS postCount FROM daily_blog_views ' +
      'WHERE day BETWEEN ? AND ? AND path <> ?',
    ).bind(start, end, archivePath),
  ]);

  const viewsByDay = new Map(daily.results.map(({ day, views }) => [day, views]));
  return {
    days: days.map((day) => ({ day, views: viewsByDay.get(day) ?? 0 })),
    total: daily.results.reduce((sum, row) => sum + row.views, 0),
    postViews: daily.results.reduce((sum, row) => sum + row.postViews, 0),
    postCount: distinct.results[0].postCount,
    popular: popular.results,
  };
}
