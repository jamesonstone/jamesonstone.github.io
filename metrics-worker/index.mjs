import { Buffer } from 'node:buffer';
import { createHash, timingSafeEqual } from 'node:crypto';
import { archivePath, readMetrics, recordView } from './metrics.mjs';
import { renderDashboard } from './dashboard.mjs';

const postPath = /^\/blog\/\d{4}\/\d{2}\/\d{2}\/(?:[A-Za-z0-9._~!$&'()*+,;:=@-]|%[0-9A-Fa-f]{2})+\.html$/;
const headers = {
  'Cache-Control': 'private, no-store',
  'Content-Type': 'text/plain; charset=utf-8',
  'Content-Security-Policy': "default-src 'none'; style-src 'unsafe-inline'; base-uri 'none'; frame-ancestors 'none'; form-action 'none'",
  'Referrer-Policy': 'no-referrer',
  'X-Content-Type-Options': 'nosniff',
  'X-Robots-Tag': 'noindex, nofollow',
};

function respond(body, status, extra = {}) {
  return new Response(body, { status, headers: { ...headers, ...extra } });
}

function authorized(request, username, password) {
  const value = request.headers.get('Authorization') ?? '';
  if (value.length > 1024) return false;
  const match = /^Basic ([A-Za-z0-9+/]+={0,2})$/i.exec(value);
  if (!match) return false;

  const digest = (token) => createHash('sha256').update(token).digest();
  const expected = Buffer.from(username + ':' + password, 'utf8').toString('base64');
  return timingSafeEqual(digest(match[1]), digest(expected));
}

async function isPublishedPost(origin, path) {
  const response = await fetch(new URL('/metrics/blog-paths.json', origin), {
    cf: { cacheEverything: true, cacheTtlByStatus: { 200: 60, '400-599': -1 } },
    redirect: 'manual',
    signal: AbortSignal.timeout(3000),
  });
  if (!response.ok) throw new Error('Published blog paths unavailable');

  const paths = await response.json();
  if (!Array.isArray(paths)) throw new Error('Invalid published blog paths');
  return paths.some((candidate) => typeof candidate === 'string' &&
    new URL(candidate, origin).pathname === path);
}

async function collect(request, url, env) {
  if (request.method !== 'POST') return respond('Method not allowed', 405, { Allow: 'POST' });
  if (!env.SITE_ORIGIN || request.headers.get('Origin') !== env.SITE_ORIGIN) {
    return respond('Forbidden', 403, { Vary: 'Origin' });
  }

  const cors = { 'Access-Control-Allow-Origin': env.SITE_ORIGIN, Vary: 'Origin' };
  const path = url.searchParams.get('path');
  if (!path || path.length > 240 || (path !== archivePath && !postPath.test(path))) {
    return respond('Invalid blog path', 400, cors);
  }

  try {
    if (path !== archivePath && !(await isPublishedPost(env.SITE_ORIGIN, path))) {
      return respond('Unknown blog post', 404, cors);
    }
  } catch {
    return respond('Published blog paths unavailable', 503, cors);
  }

  try {
    await recordView(env.DB, path, new Date());
    return respond(null, 204, cors);
  } catch {
    return respond('Metrics storage unavailable', 503, cors);
  }
}

async function dashboard(request, env) {
  if (request.method !== 'GET') return respond('Method not allowed', 405, { Allow: 'GET' });

  const { METRICS_USERNAME: username, METRICS_PASSWORD: password } = env;
  if (!username || username.includes(':') || !password || !env.SITE_ORIGIN) {
    return respond('Metrics are unavailable', 503);
  }
  if (!authorized(request, username, password)) {
    return respond('Sign in to view blog metrics', 401, {
      'WWW-Authenticate': 'Basic realm="Blog metrics", charset="UTF-8"',
    });
  }

  try {
    const metrics = await readMetrics(env.DB, new Date());
    return respond(renderDashboard(metrics, env.SITE_ORIGIN), 200, {
      'Content-Type': 'text/html; charset=utf-8',
    });
  } catch {
    return respond('Metrics storage unavailable', 503);
  }
}

export default {
  fetch(request, env) {
    const url = new URL(request.url);
    if (url.pathname === '/collect') return collect(request, url, env);
    if (url.pathname === '/metrics' || url.pathname === '/metrics/') return dashboard(request, env);
    return respond('Not found', 404);
  },
};
