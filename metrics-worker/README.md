# Blog metrics

GitHub Pages serves the public blog and the unlisted `/metrics/` entry point. A Cloudflare Worker handles the single-account HTTP Basic login and reads aggregate pageviews from D1. The public site needs only the Worker origin. Keep the username and password in Worker secrets.

## Local preview

Use Node 22.19 or later. From this directory, copy `wrangler.example.toml` to the ignored `wrangler.toml`. For a local preview, keep the placeholder D1 ID and set `SITE_ORIGIN` to the exact Jekyll preview origin, for example `http://127.0.0.1:4000`. Create an ignored `.dev.vars` file here with disposable `METRICS_USERNAME` and `METRICS_PASSWORD` values. The username cannot contain a colon.

```sh
npx --yes wrangler@4.174.0 d1 migrations apply DB --local
npx --yes wrangler@4.174.0 dev --local
```

From the repository root, start Jekyll with a config override that sets `metrics_worker_origin` to the local Worker origin, for example `http://127.0.0.1:8787`.

```sh
bundle exec jekyll serve --host 127.0.0.1 --config _config.yml,/path/to/metrics-preview.yml
```

Visit the archive and an article, then open `/metrics/` and sign in. The archive should add a blog view, and the article should add both a blog view and a post view. Use a separate browser session to check that the dashboard prompts for credentials.

## Production activation

After approval to provision and deploy, confirm the intended Cloudflare account with `npx --yes wrangler@4.174.0 whoami`. Create a D1 database for this Worker with `npx --yes wrangler@4.174.0 d1 create jamesonstone-blog-metrics`. Copy the sample config to the ignored `wrangler.toml`, set the database ID and name from the command output, and confirm that `SITE_ORIGIN` is `https://jamesonstone.io`.

Apply the migration, deploy the Worker, and set its two secrets using the CLI prompts. Generate a long random password and save it in a password manager. The Worker returns an unavailable response for the dashboard while either credential is missing.

```sh
npx --yes wrangler@4.174.0 d1 migrations apply DB --remote
npx --yes wrangler@4.174.0 deploy
npx --yes wrangler@4.174.0 secret put METRICS_USERNAME
npx --yes wrangler@4.174.0 secret put METRICS_PASSWORD
```

Verify the Worker dashboard returns a login challenge without credentials and opens with them. Then set `metrics_worker_origin` in the blog's `_config.yml` to the deployed HTTPS origin without a trailing slash and publish through the site's normal GitHub Pages workflow. Confirm a new visit reaches the dashboard. To stop injecting the tracker and remove the redirect from newly served pages, set `metrics_worker_origin` back to an empty string and republish. To stop the Worker from accepting submissions from open or cached pages, disable its public route as well. Disabling the route also takes the dashboard offline.

## What the counts mean

A visible page load of the archive or a post contributes one view. Reloads can count again. The collector sends the blog path and stores the path, UTC day, and aggregate count. The report combines 30 UTC calendar days including today. Collection starts when the site is configured, requires JavaScript and a successful request, and has no historical backfill. Jekyll publishes the list of blog paths the Worker accepts. The list is cached, so views of a newly published article may take time to start counting. The counts estimate pageviews. They cannot establish distinct readers or confirm someone finished an article. The origin check restricts normal browser submissions. Requests from outside browsers can still forge origin information, so the counts are unsuitable for audited reporting.

- [Cloudflare D1 migrations](https://developers.cloudflare.com/d1/reference/migrations/)
- [Cloudflare Workers secrets](https://developers.cloudflare.com/workers/configuration/secrets/)
