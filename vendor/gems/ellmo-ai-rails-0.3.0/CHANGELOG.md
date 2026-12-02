# Changelog

## 0.3.0 (2026-12-01)

- eLLMo's structured data now goes right after the opening `<head>` tag (after a leading `<meta charset>`, so the charset stays in the first 1024 bytes), not before `</head>`. A page with no `<head>` tag still gets it before `</head>`. The semantic HTML still goes right after `<body>`. Helper users: put `ellmo_structured` first in `<head>` and `ellmo_semantic` first in `<body>`.
- `config.hide_other_json_ld` now defaults to `true`: eLLMo's JSON-LD is tagged `data-ellmo-schema` and the page's other JSON-LD is hidden in the browser while eLLMo's is present. Set `config.hide_other_json_ld = false` to leave your JSON-LD alone.

## 0.2.2 (2026-11-23)

- Wording only, no code changes. The README and the comment the install generator writes into `config/initializers/ellmo.rb` say what the visitor cookie does: it holds a random ID, sent with that visitor's page views.

## 0.2.1 (2026-11-20)

- README: the install steps work. The gem isn't on RubyGems, so `bundle add ellmo-ai-rails` alone failed. The README now downloads the gem file, checks its SHA-256 checksum, vendors it and points Bundler at it, and links to the install guide. A new "If the install fails" section covers a checksum that doesn't match and the Ruby 4.0 `logger` error.
- The gem now depends on `logger`. Ruby 4.0 removed it from the default gems, so on Ruby 4.0 an app with no other gem that depends on `logger` failed to load this one (`cannot load such file -- logger`).
- The gem loads only `cgi/escape`, not all of `cgi`, so Ruby 4.0 no longer warns that the CGI library was removed (shown when Ruby warnings are on).
- Privacy: the visitor cookie is off by default. Without `config.visitor_cookie = true` (or a consent callable), the gem sets no `ellmo_ext_vid` cookie and sends no visitor ID. Off now means off: while it's off for a request, no visitor ID is sent, even from a cookie the visitor already has (before, an existing cookie's ID was still sent). To turn it on, set `config.visitor_cookie = true`.

## 0.2.0 (2026-11-20)

- Privacy: only a short list of request headers is sent to eLLMo (`User-Agent`, `Referer`, `Accept`, `Accept-Language`, the site's host, and the host's country and city headers; `config.forward_headers = true` sends all of them), and visitors' IP addresses are truncated (`203.0.113.0`; `config.truncate_ip = false` sends them whole). Same lists and truncation as `ellmo-ai-react`.

## 0.1.0 (2026-11-08)

- First version: Rack middleware and Rails helpers that add eLLMo content (cached, refreshed in the background) and report page views from a background thread in gzipped batches (`source: "rails-sdk"`).
- Checks this client's switches (`GET analytics-v2.tryellmo.com/access/<client id>`, every 30 min per process, in the background): page views off discards them, content off serves and fetches none. One failed check is skipped; two in a row count as off.
- `config.debug` (or `ELLMO_DEBUG=1`): logs every call to eLLMo and its answer, prefixed `[ellmo-ai http]`; page-view uploads logged decoded and in full. `config.debug_body_limit` / `ELLMO_DEBUG_BODY` caps logged answers (2000 characters).
- Supports Rails 6.1+. Before Rails 7.1, Rails response bodies can't be read with `to_ary` (6.1 returns nil, 7.0 doesn't define it), so the middleware reads buffered ones itself and leaves streamed ones (`ActionController::Live`, `stream: true`) alone. On Rack 2 the visitor cookie is written as `Set-Cookie`, next to the app's own cookies.
- Page views carry the status the visitor got: `EllmoAi::FinalStatus`, installed outermost by the Railtie, reports after `Rack::ConditionalGet` has turned a current page into a `304`. A `304` from the controller (`fresh_when` / `stale?`) is counted too, unless the request asked for something other than HTML.
- `config.hide_other_json_ld` (default `false`): tags eLLMo's JSON-LD `data-ellmo-schema` and adds a small inline script that sets `type="application/ld+json+hidden"` on the page's other JSON-LD, only when eLLMo's is present. Works through the middleware and the `ellmo_structured` helper; uses the request's CSP nonce when the app sets a nonce generator.
- Robustness (code review): response bodies are always closed (Rack 2 and Rails' `to_ary` don't close); content goes before the page's own `</head>` / after its own `<body>`, never one in a comment, script, style or template, and `<body>` attributes containing `>` stay whole; pages in another charset are left alone; installing the middleware twice adds content once; content is looked up only for requests that take HTML, and "no content" results aren't kept past their freshness; values that aren't valid UTF-8 are repaired instead of losing the batch, a receiver `4xx` is dropped (not retried, not counted as sent), and an error never stops the reporter thread; the first page waits `cold_wait` in total, not twice; until eLLMo has answered the access check, a timed-out lookup doesn't fall back to a shared cache, and an API refusal (`4xx`) drops what was cached; numeric settings that aren't usable fall back to their defaults; no visitor cookie on publicly cacheable responses or while page views are off; malformed visitor cookies are replaced; the view helpers never raise; fork- and thread-safety for in-flight refreshes, the first access check and the first use of the store and reporter.
- Privacy and several sites: the visitor's `Cookie` header is no longer sent to eLLMo (`config.forward_cookies = true` to send it); `config.visitor_cookie` takes a callable (consent); `config.client_id` takes a callable of the request, with a content cache and switches per client; only paths ending in a file type are skipped (`/users/jane.doe` is a page).
- Rails' health check (`rails/health#show`, `/up` since Rails 7.1) gets no content and isn't counted as a page view: load balancers and uptime monitors call it every few seconds.
- Needs the `embedded-content_v2` function (the same one `ellmo-ai-react` 1.0 uses) to be deployed; until then pages render unchanged.
