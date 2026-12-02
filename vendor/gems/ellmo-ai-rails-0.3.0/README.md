# ellmo-ai-rails

Add [eLLMo AI](https://www.tryellmo.ai?utm_source=gem&utm_medium=package&utm_campaign=ellmo-ai-rails)'s content to the HTML your Rails app serves: **structured data** (schema.org JSON-LD) and **semantic HTML**, written and kept up to date by eLLMo, so search engines and AI assistants understand your pages. Page views (AI crawlers included) are reported to eLLMo in the background.

Works with Rails 6.1+ and any Rack app (Sinatra, Hanami) on Ruby 3.2+.

Install guide and how it works: [docs.tryellmo.ai/developers/rails](https://docs.tryellmo.ai/developers/rails/overview?utm_source=gem&utm_medium=package&utm_campaign=ellmo-ai-rails).

## Install

The gem isn't on RubyGems. Download it, check it against the SHA-256 checksum the [install guide](https://docs.tryellmo.ai/developers/rails/overview?utm_source=gem&utm_medium=package&utm_campaign=ellmo-ai-rails) lists, unpack it into your app and point Bundler at it:

```bash
curl -fsSLO https://raw.githubusercontent.com/team-ellmo-ai/public-demo-example-ruby-rails-app/main/dist/ellmo-ai-rails-0.3.0.gem
shasum -a 256 ellmo-ai-rails-0.3.0.gem   # must print the install guide's checksum; if not, stop
gem unpack ellmo-ai-rails-0.3.0.gem --target vendor/gems
gem spec ellmo-ai-rails-0.3.0.gem --ruby > vendor/gems/ellmo-ai-rails-0.3.0/ellmo-ai-rails.gemspec
rm ellmo-ai-rails-0.3.0.gem
bundle add ellmo-ai-rails --path vendor/gems/ellmo-ai-rails-0.3.0
bin/rails g ellmo:install YOUR_CLIENT_ID   # or set ELLMO_CLIENT_ID and omit it
```

Commit `vendor/gems/ellmo-ai-rails-0.3.0` with your `Gemfile` and `Gemfile.lock`, so the gem deploys with your app.

That's all: every HTML page now gets eLLMo's content, with no template changes. You need a **client ID** from eLLMo.

To choose where the content goes, add the helpers to your layout. **Keep `ellmo_structured` first in `<head>` (after `<meta charset>`) and `ellmo_semantic` first in `<body>`**: that is where eLLMo's content has to be. Each piece is then left where you put it and never added twice:

```erb
<head>
  <meta charset="utf-8">
  <%= ellmo_structured %>
  ...
</head>
<body>
  <%= ellmo_semantic %>
  ...
```

Outside Rails, add the middleware yourself: `use EllmoAi::Middleware` (Sinatra: `use EllmoAi::Middleware` in the app; configure with `EllmoAi.configure`). If other middleware can change the status (`Rack::ConditionalGet`), also put `use EllmoAi::FinalStatus` first, so page views carry the status the visitor got. Rails installs both.

### If the install fails

- **The checksum doesn't match:** delete the file and download it again. If it still doesn't match, don't install it: tell your eLLMo contact.
- **`cannot load such file -- logger`** (Ruby 4.0): your app has 0.2.0 or older. Download, check and unpack 0.3.0 as above, change the `path:` of `ellmo-ai-rails` in your `Gemfile` to `vendor/gems/ellmo-ai-rails-0.3.0`, run `bundle install`, and delete the old folder.
- **Anything else:** send your eLLMo contact your client ID, the output of `ruby -v`, the gem version (`EllmoAi::VERSION`) and the full error.

## How it behaves

- **Server-side.** Content is in the HTML the server sends, so crawlers and AI assistants see it on the first request.
- **Cached, never in the way.** Content is cached in `Rails.cache` (10 minutes by default). Stale content is served while it's refreshed in the background. A page with nothing cached yet waits at most `cold_wait` (1 s) for it, while it renders, and otherwise goes out without it. The content request is made from a background thread, so a slow or unreachable eLLMo API never holds a page longer than that.
- **Page views in the background, in batches.** Each page view is queued in memory and the request goes on at once. A background thread sends the queue every 5 seconds (or at 100 views) as one compressed request. A batch that gets no answer or a `5xx` is retried once, a second later, then dropped; one the receiver refuses (`4xx`) is dropped at once. Views are never queued without limit (at most 10,000 held per process). A value that isn't valid UTF-8 (a crafted `Referer`, say) is repaired, so it can't lose the batch. Works with Puma's cluster mode: each worker process runs its own thread.
- **What counts as a page view.** Full page loads and Turbo Drive visits. Turbo Frame loads and prefetches (Turbo's hover prefetch, `Sec-Purpose: prefetch`) are not counted, and neither is Rails' health check (`/up`, `rails/health#show`), which load balancers and uptime monitors call every few seconds; it gets no content either. A prefetched page that is then shown isn't requested again, so it isn't counted either.
- **What it touches.** Only `GET`/`HEAD` requests for pages that return `text/html`. Paths ending in a file type (`.png`, `.js`, `.css`, `.txt`, `.xml`, `.pdf`...) are files and left alone; other dots are fine (`/users/jane.doe`, `/about.html`). Content is looked up only for requests that take HTML (an `Accept` with `text/html` or `*/*`, or none), and added only to `200` responses that aren't compressed or streamed and are UTF-8 (no other `charset` in `Content-Type` or `<meta>`). Anything else passes through unchanged, and the response body is always closed. An error in the gem never breaks a page; errors from your app are not caught.
- **Where content goes without the helpers.** Structured data at `<!--ELLMO_JSONLD-->` or else right after `<head>` (after a leading `<meta charset>`, which browsers only look for in the first 1024 bytes; a page with no `<head>` tag gets it before `</head>`); semantic HTML at `<!--ELLMO_SUMMARY-->` or else right after `<body>`. A `</head>` or `<body>` inside a comment, `<script>`, `<style>` or `<template>` isn't the page's own and is skipped. Installed twice by hand, the middleware still adds content and counts the view once.
- **Visitor cookie: off unless you turn it on.** By default the gem sets no cookie and sends no visitor ID. With `config.visitor_cookie = true`, first-time visitors get a first-party `ellmo_ext_vid` cookie (random ID, `HttpOnly`, `SameSite=Lax`, 400 days), and that ID is sent with their page views. It isn't set on responses a CDN or proxy may cache for everyone (`Cache-Control: public` or `s-maxage`, without `private` / `no-store`), since a `Set-Cookie` there stops most of them caching the page; nor while page views are off (`report_visits`, or eLLMo's switch), when the ID would serve nothing. A cookie value that isn't a visitor ID (letters, digits, `-`) is ignored and replaced. Off means off: while the setting is off for a request, no visitor ID is sent (`visitorId: null`), even from a cookie the visitor already has. If you turn it on, list eLLMo and this cookie in your privacy and cookie policy.
- **What's sent to eLLMo.** For each page view: the URL, the status the visitor got (a `304` when their cached copy was current), how long the page took, and as little about the visitor as eLLMo needs:
  - **A few request headers:** `User-Agent`, `Referer`, `Accept` and `Accept-Language`, your site's own host (`Host`, `X-Forwarded-Host`, `X-Forwarded-Proto`), and the country and city headers your host adds (`X-Vercel-IP-Country`, `X-Vercel-IP-City`, `CF-IPCountry`). `config.forward_headers = true` sends every header instead. `Authorization` and `Proxy-Authorization` are never sent.
  - **The IP address, truncated:** the first `X-Forwarded-For` entry, else `X-Real-IP`, else `CF-Connecting-IP`, else the connection's address, sent as `203.0.113.0` for `203.0.113.9` (an IPv6 address as its first 48 bits). While IPs are truncated, the headers that carry the full address (`X-Forwarded-For`, `X-Real-IP`, `Forwarded`...) aren't sent, even with `forward_headers`. A header your own proxy adds under another name isn't recognized: with `forward_headers`, it's sent as is. `config.truncate_ip = false` sends the full address.
  - **No cookies:** your session cookies stay with you. `config.forward_cookies = true` sends the `Cookie` header.

  The three settings are independent: `forward_headers` doesn't add cookies or full IPs. The React SDK shares the same.
- **Consent.** `config.visitor_cookie` also takes a callable, so the cookie is set and its ID sent only for visitors who agreed: `->(request) { request.cookies["consent"] == "yes" }`. A visitor who withdraws consent keeps the cookie until it expires, but its ID is no longer sent. One that raises counts as no.
- **Several sites in one app.** Each has its own client ID: give `config.client_id` a callable, `->(request) { IDS[request.host] }`. Each client gets its own content cache and its own switches; a request with no client ID is left alone. (The analytics receiver drops page views whose client ID doesn't match the site's hostname, so one ID can't serve unrelated sites.)
- **eLLMo can pause this client.** eLLMo can switch off page-view reporting or content for a client ID, each on its own. The gem checks once every 30 minutes per app process, from a background thread (each check gives up after `fetch_timeout`, 3 s): while page views are off it discards them without sending, and while content is off it fetches and serves none. A check that fails is skipped (the last answer stands; before any answer, both count as on); two failures in a row count as off until a check succeeds. eLLMo's servers enforce both switches regardless.
- **Test environment.** Off by default when `Rails.env.test?`, so your test suite makes no network calls. Set `config.enabled = true` to turn it on.

## Settings

All optional except the client ID. In `config/initializers/ellmo.rb`. Settings with an environment variable read it once, as their default: setting them in the initializer overrides it. A number that's missing, not a number or out of range falls back to its default.

| Setting | Default | |
|---|---|---|
| `client_id` | `ENV["ELLMO_CLIENT_ID"]` | Nothing happens without one. Or a callable of the request, for several sites |
| `enabled` | on, except in `test` | |
| `inject` | `true` | Add content automatically |
| `cache_store` | `Rails.cache` | Any `ActiveSupport::Cache` store. A `:null_store` (Rails' development default) is replaced with an in-memory cache |
| `cache_ttl` | `600` | Seconds content stays fresh |
| `stale_ttl` | `86_400` | Seconds stale content may still be served while refreshing |
| `cold_wait` | `1.0` | Seconds a page waits for content when nothing is cached (`0`: never wait) |
| `fetch_timeout` | `3.0` | Seconds per content request (in the background) |
| `hide_other_json_ld` | `true` | In the browser, set `type="application/ld+json+hidden"` on the page's other JSON-LD when eLLMo's is present. Only crawlers that run JavaScript see the change. `false` leaves your JSON-LD alone. After a Turbo visit to a page without eLLMo content, your JSON-LD is shown again. Uses the page's CSP nonce when the app sets a nonce generator |
| `report_visits` | `true` | |
| `visitor_cookie` | `false` | `true`, or a callable of the request (consent), sets the visitor cookie and sends its ID |
| `forward_headers` | `false` | Send every request header to eLLMo, not just the short list above |
| `forward_cookies` | `false` | Send the visitor's `Cookie` header to eLLMo (it holds your session cookies) |
| `truncate_ip` | `true` | Send visitors' IP addresses truncated (`203.0.113.0`). `false` sends them whole |
| `flush_interval` | `5` | Seconds between batches |
| `batch_size` | `100` | Send early at this many views (max 250) |
| `max_queue` | `10_000` | Views held per process before new ones are dropped |
| `api_url` / `analytics_url` / `access_url` | eLLMo production | Or `ELLMO_API_URL` / `ELLMO_ANALYTICS_URL` / `ELLMO_ACCESS_URL` |
| `access_interval` | `1800` | Seconds between checks of this client's switches |
| `debug` | `ENV["ELLMO_DEBUG"] == "1"` | Logs every call to eLLMo and its answer, prefixed `[ellmo-ai http]`. Page-view uploads are logged in full, visitors' headers and IPs included: keep it out of shared logs |
| `debug_body_limit` | `2000` | Response characters logged per call (`0`: all). Or `ELLMO_DEBUG_BODY` |

## Development

```bash
bundle install
bundle exec rake test                                         # unit + Rails integration tests
BUNDLE_GEMFILE=gemfiles/rails_6_1.gemfile bundle exec rake test  # against another Rails
```

Not published to RubyGems: each release is a gem file in [the demo app's `dist/`](https://github.com/team-ellmo-ai/public-demo-example-ruby-rails-app/tree/main/dist).

## License

See [LICENSE](LICENSE).
