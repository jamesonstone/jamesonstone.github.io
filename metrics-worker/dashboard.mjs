const number = new Intl.NumberFormat('en');
const date = new Intl.DateTimeFormat('en', { month: 'short', day: 'numeric', year: 'numeric', timeZone: 'UTC' });
const entities = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' };

function escapeHtml(value) {
  return String(value).replace(/[&<>"']/g, (character) => entities[character]);
}

function dateLabel(day) {
  return date.format(new Date(day));
}

function postLabel(path) {
  const slug = path.split('/').at(-1).replace(/\.html$/, '');
  try {
    return decodeURIComponent(slug).replace(/[-_]+/g, ' ');
  } catch {
    return slug;
  }
}

function dailyChart(days) {
  const max = Math.max(1, ...days.map(({ views }) => views));
  const bars = days.map(({ day, views }) => {
    const label = dateLabel(day) + ' · ' + number.format(views) + ' views';
    return `<span title="${label}"><i style="height:${views / max * 100}%"></i></span>`;
  }).join('');
  const rows = days.map(({ day, views }) => `<tr><th scope="row"><time datetime="${day}">${dateLabel(day)}</time></th><td>${number.format(views)}</td></tr>`).join('');
  return `
    <section aria-labelledby="daily-title">
      <h2 id="daily-title">Daily pageviews</h2>
      <div class="chart" aria-hidden="true">${bars}</div>
      <div class="chart-labels" aria-hidden="true"><span>${dateLabel(days[0].day)}</span><span>${dateLabel(days.at(-1).day)}</span></div>
      <details>
        <summary>View daily counts</summary>
        <table>
          <caption class="visually-hidden">Daily pageviews (UTC)</caption>
          <thead><tr><th scope="col">Date</th><th scope="col">Views</th></tr></thead>
          <tbody>${rows}</tbody>
        </table>
      </details>
    </section>`;
}

function popularPosts(posts, origin) {
  const rows = posts.map(({ path, views }) => `<tr>
    <th scope="row"><a href="${escapeHtml(new URL(path, origin).href)}">${escapeHtml(postLabel(path))}</a><small>${escapeHtml(path.slice(6, 16).replaceAll('/', '-'))}</small></th>
    <td>${number.format(views)}</td>
  </tr>`).join('');
  return `
    <section aria-labelledby="popular-title">
      <h2 id="popular-title">Most-viewed posts</h2>
      ${rows ? `<table>
        <caption class="visually-hidden">Up to 10 posts with the most recorded views</caption>
        <thead><tr><th scope="col">Post</th><th scope="col">Views</th></tr></thead>
        <tbody>${rows}</tbody>
      </table>` : '<p>No post views recorded in this period.</p>'}
    </section>`;
}

export function renderDashboard(metrics, origin) {
  const { days, total, postViews, postCount, popular } = metrics;
  return `<!doctype html>
<html lang="en">
<head>
  <meta charset="utf-8">
  <meta name="viewport" content="width=device-width, initial-scale=1">
  <title>Blog metrics | Jameson Stone</title>
  <style>
    :root { font: 100%/1.5 system-ui, sans-serif; color: #2b2621; background: #fcfaf6; }
    body { margin: 0; }
    header, main { max-width: 58rem; margin-inline: auto; padding-inline: clamp(1rem, 4vw, 2.5rem); }
    header { display: flex; flex-wrap: wrap; justify-content: space-between; gap: .5rem 1.5rem; padding-block: 1.2rem; border-bottom: 1px solid #e3dbd0; }
    main { padding-block: clamp(2rem, 6vw, 4rem); }
    h1 { font-size: clamp(2.4rem, 6vw, 4rem); letter-spacing: -.05em; line-height: 1.08; margin: 0; }
    h2 { font-size: 1.2rem; line-height: 1.3; margin: 0 0 1rem; }
    p, small, dt, .chart-labels { color: #62574e; }
    a, summary { color: #745438; text-underline-offset: .2em; }
    a:focus-visible, summary:focus-visible { outline: 2px solid #745438; outline-offset: 4px; }
    .totals { display: grid; grid-template-columns: repeat(3, minmax(0, 1fr)); gap: clamp(.5rem, 3vw, 1.5rem); margin: 2rem 0; }
    .totals div { padding-block: .85rem; border-block: 1px solid #e3dbd0; }
    dd { font-size: clamp(1.4rem, 5vw, 2.75rem); font-weight: 650; line-height: 1.15; margin: .2rem 0 0; overflow-wrap: anywhere; }
    section { margin-block: 2.5rem; }
    .chart { display: grid; grid-template-columns: repeat(30, minmax(0, 1fr)); gap: clamp(1px, .45vw, 5px); height: clamp(5rem, 19vw, 10rem); border-bottom: 1px solid #e3dbd0; }
    .chart span { display: flex; align-items: end; height: 100%; }
    .chart i { background: #745438; border-radius: 3px 3px 0 0; width: 100%; }
    .chart-labels { display: flex; justify-content: space-between; gap: .5rem; font-size: .8rem; margin-top: .5rem; }
    details { margin-top: 1rem; }
    summary { cursor: pointer; width: fit-content; }
    table { width: 100%; border-collapse: collapse; margin-top: .65rem; text-align: left; }
    th, td { border-bottom: 1px solid #e3dbd0; padding: .6rem .5rem .6rem 0; }
    tbody th { font-weight: 500; overflow-wrap: anywhere; }
    th:last-child, td:last-child { text-align: right; padding-right: 0; font-variant-numeric: tabular-nums; }
    table small { display: block; }
    .visually-hidden { position: absolute; width: 1px; height: 1px; margin: -1px; clip-path: inset(50%); overflow: hidden; white-space: nowrap; }
  </style>
</head>
<body>
  <header><strong>Jameson Stone</strong><a href="${escapeHtml(new URL('/blog/', origin).href)}">Back to blog</a></header>
  <main>
    <h1>Blog metrics</h1>
    <p>Last 30 days · ${dateLabel(days[0].day)} to ${dateLabel(days.at(-1).day)} · UTC</p>
    <dl class="totals">
      <div><dt>Blog views</dt><dd>${number.format(total)}</dd></div>
      <div><dt>Post views</dt><dd>${number.format(postViews)}</dd></div>
      <div><dt>Posts viewed</dt><dd>${number.format(postCount)}</dd></div>
    </dl>
    ${total ? dailyChart(days) : '<p>No blog views recorded in this period.</p>'}
    ${popularPosts(popular, origin)}
    <footer><small>Blog views include the archive and individual posts. Repeat visits can count.</small></footer>
  </main>
</body>
</html>`;
}
