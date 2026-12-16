import assert from 'node:assert/strict';
import { readFileSync } from 'node:fs';
import { DatabaseSync } from 'node:sqlite';
import { test } from 'node:test';
import { runInNewContext } from 'node:vm';
import worker from '../metrics-worker/index.mjs';
import { readMetrics, recordView } from '../metrics-worker/metrics.mjs';

const site = 'https://jamesonstone.io';
const archive = '/blog/';
const post = '/blog/2026/12/16/notes-from-today.html';
const anotherPost = '/blog/2026/12/16/caf%C3%A9.html';
const username = 'local-test';
const password = 'fixture-value';
const authorization = 'Basic ' + Buffer.from(username + ':' + password).toString('base64');
const migration = readFileSync(new URL('../metrics-worker/migrations/0001_daily_blog_views.sql', import.meta.url), 'utf8');
const tracker = readFileSync(new URL('../assets/js/blog-metrics.js', import.meta.url), 'utf8');

function openDatabase(t) {
  const db = new DatabaseSync(':memory:');
  t.after(() => db.close());
  db.exec(migration);

  return {
    prepare(sql) {
      const statement = db.prepare(sql);
      return {
        bind(...parameters) {
          return {
            run: async () => statement.run(...parameters),
            all: async () => ({ results: statement.all(...parameters) }),
          };
        },
      };
    },
    batch: (statements) => Promise.all(statements.map((statement) => statement.all())),
  };
}

function request(path, options) {
  return new Request('https://metrics.example.test' + path, options);
}

function view(path, headers = { Origin: site }) {
  return request('/collect?' + new URLSearchParams({ path }), { method: 'POST', headers });
}

test('only the configured credentials can read the dashboard', async () => {
  const env = { SITE_ORIGIN: site, METRICS_USERNAME: username, METRICS_PASSWORD: password };
  for (const value of ['', 'Basic invalid', 'Bearer ' + authorization.slice(6)]) {
    const response = await worker.fetch(request('/metrics/', { headers: { Authorization: value } }), env);
    assert.equal(response.status, 401);
    assert.match(response.headers.get('WWW-Authenticate'), /^Basic /);
    assert.match(response.headers.get('Cache-Control'), /no-store/);
    assert.doesNotMatch(await response.text(), /Daily pageviews|Most-viewed posts/);
  }

  const response = await worker.fetch(request('/metrics/', { headers: { Authorization: authorization } }), {
    ...env, METRICS_PASSWORD: '',
  });
  assert.equal(response.status, 503);
  assert.equal(response.headers.has('WWW-Authenticate'), false);
});

test('collection accepts published posts and reaches the private dashboard', async (t) => {
  t.mock.method(globalThis, 'fetch', async (url) => {
    assert.equal(url.href, site + '/metrics/blog-paths.json');
    return Response.json([post, '/blog/2026/12/16/café.html']);
  });
  const env = {
    SITE_ORIGIN: site, METRICS_USERNAME: username, METRICS_PASSWORD: password, DB: openDatabase(t),
  };
  const dashboard = () => worker.fetch(request('/metrics/', { headers: { Authorization: authorization } }), env);

  const empty = await dashboard();
  assert.equal(empty.status, 200);
  assert.match(await empty.text(), /No blog views recorded/);
  assert.equal((await worker.fetch(request('/collect'), env)).status, 405);
  assert.equal((await worker.fetch(view(post, { Origin: 'https://other.example.test' }), env)).status, 403);
  assert.equal((await worker.fetch(view('/about/'), env)).status, 400);
  assert.equal((await worker.fetch(view(post + '?q=private'), env)).status, 400);
  assert.equal((await worker.fetch(view('/blog/2026/12/16/unpublished.html'), env)).status, 404);
  assert.equal((await worker.fetch(view(archive), env)).status, 204);

  for (const response of await Promise.all([
    worker.fetch(view(post), env),
    worker.fetch(view(post), env),
    worker.fetch(view(anotherPost), env),
  ])) {
    assert.equal(response.status, 204);
    assert.equal(response.headers.get('Access-Control-Allow-Origin'), site);
  }

  const populated = await dashboard();
  assert.equal(populated.status, 200);
  assert.match(populated.headers.get('X-Robots-Tag'), /noindex/);
  assert.match(populated.headers.get('Cache-Control'), /no-store/);
  assert.equal(populated.headers.has('Access-Control-Allow-Origin'), false);
  const html = await populated.text();
  assert.match(html, /Blog views<\/dt><dd>4/);
  assert.match(html, /Post views<\/dt><dd>3/);
  assert.match(html, /Posts viewed<\/dt><dd>2/);
  assert.ok(html.includes('href="' + site + post + '"'));
  assert.ok(html.indexOf(post) < html.indexOf(anotherPost));
  assert.equal(html.includes(password), false);
});

test('post collection fails closed when the published list is unavailable', async (t) => {
  t.mock.method(globalThis, 'fetch', async () => new Response(null, { status: 503 }));
  const db = openDatabase(t);
  const env = { SITE_ORIGIN: site, DB: db };

  assert.equal((await worker.fetch(view(post), env)).status, 503);
  assert.equal((await worker.fetch(view(archive), env)).status, 204);
  const metrics = await readMetrics(db, new Date());
  assert.equal(metrics.total, 1);
  assert.equal(metrics.postViews, 0);
});

test('the report includes exactly 30 UTC dates ending today', async (t) => {
  const db = openDatabase(t);
  for (const time of ['2026-01-02T23:59:59Z', '2026-01-03T00:00:00Z', '2026-02-01T00:00:00Z', '2026-02-02T00:00:00Z']) {
    await recordView(db, post, new Date(time));
  }

  const result = await readMetrics(db, new Date('2026-02-01T23:59:59Z'));
  assert.equal(result.days.length, 30);
  assert.deepEqual(result.days[0], { day: '2026-01-03', views: 1 });
  assert.deepEqual(result.days[1], { day: '2026-01-04', views: 0 });
  assert.deepEqual(result.days.at(-1), { day: '2026-02-01', views: 1 });
  assert.equal(result.total, 2);
});

test('the browser counts a hidden page only when it becomes visible and sends only its canonical path', () => {
  const calls = [];
  let onVisibilityChange;
  const document = {
    currentScript: {
      dataset: { collector: 'https://metrics.example.test', blogPath: post },
    },
    visibilityState: 'hidden',
    addEventListener(event, callback) {
      assert.equal(event, 'visibilitychange');
      onVisibilityChange = callback;
    },
    removeEventListener(event, callback) {
      assert.equal(event, 'visibilitychange');
      assert.equal(callback, onVisibilityChange);
      onVisibilityChange = undefined;
    },
  };
  runInNewContext(tracker, {
    URL, document,
    window: { location: new URL(site + post + '?q=private#fragment') },
    fetch: async (url, options) => {
      calls.push({ url, options });
      throw new Error('collector unavailable');
    },
  });
  assert.equal(calls.length, 0);
  document.visibilityState = 'visible';
  onVisibilityChange();
  assert.equal(onVisibilityChange, undefined);
  assert.equal(calls.length, 1);
  const [{ url, options }] = calls;
  assert.equal(url.href, 'https://metrics.example.test/collect?' + new URLSearchParams({ path: post }));
  assert.equal(options.method, 'POST');
  assert.equal(options.credentials, 'omit');
  assert.equal(options.referrerPolicy, 'no-referrer');
  assert.equal(options.keepalive, true);
});
