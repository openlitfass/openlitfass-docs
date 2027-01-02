# Static pages and SEO

The calendar itself is a JavaScript app: it loads `data/events.json` and
renders the list in the browser. Search engines, link previews in messengers
and visitors without JavaScript see little of that. Two optional features
fix this. Both are **off by default**.

| Variable | `instance.json` | Flag | Generates |
|---|---|---|---|
| `OL_STATIC_PAGES=true` | `"staticPages": true` | `-static-pages` | pages per event, day, week, weekend, month and place, today's events and the places in the HTML of the app |
| `OL_SITEMAP_GENERATOR=true` | `"sitemap": true` | `-sitemap` | `sitemap.xml`, `robots.txt` (both need `baseUrl`) |

Both together give full SEO support; the sitemap alone contains only the
views of the app. Canonical and Open Graph tags are always present.

## Enabling

In `instance.json`, which works for every way of running the instance:

```json
{
  "staticPages": true,
  "sitemap": true
}
```

Or with the variables, which override `instance.json`
([Precedence](?page=configuration#precedence)). As a container:

```sh
docker run -d … -e OL_STATIC_PAGES=true -e OL_SITEMAP_GENERATOR=true ghcr.io/schreibtischhelden/openlitfass:0.16
```

In the GitHub Actions workflow, pass the variables to `build-site`:

```yaml
env:
  OL_STATIC_PAGES: "true"
  OL_SITEMAP_GENERATOR: "true"
# …
      - name: Build site
        run: docker run --rm -v "$PWD:/instance" --mount type=tmpfs,dst=/instance/.git -w /instance --user "$(id -u):$(id -g)" -e OL_STATIC_PAGES -e OL_SITEMAP_GENERATOR openlitfass build-site -out public .
```

Set `baseUrl` in `instance.json`; sitemaps and canonical URLs need absolute
addresses.

## What static pages contain

With [several languages](?page=languages) the pages exist once per language,
those of a further one below its directory
([Addresses](?page=languages#addresses)).

- **`events/index.html`**, the start of the app: today's events, or, if there
  are none today, those of the next day with events. Above them are links to
  that day, weekend and week, below them links to all months. The app replaces
  them once it has loaded.
- **`events/<YYYY-MM-DD>/`**, **`events/<YYYY>-W<nn>/`** and
  **`events/<YYYY>-W<nn>/weekend/`:** the events of a day, of a week (Monday to
  Sunday) and of a weekend (Saturday and Sunday), for each of them with
  upcoming events. Weeks are ISO weeks with the year of that week, such as
  `events/2026-W53/`. The addresses use the English words in every language.
  Each page links to the previous and next page of its kind that has events,
  and to the other two kinds for its date; a week without events at the weekend
  leads to the next weekend with some, else to the last one. The current week
  lists the days from today on.
- **`events/<YYYY-MM>/`:** all events of a month, with links to the previous
  and next month, day headings that lead to the day pages, and a link that
  opens the same days in the app. A month without events says so and links to the next
  one that has some; empty months get a page only within twelve months from
  today.
- **`events/<id>.html`:** one page per event with title, description, Open
  Graph tags and a schema.org `Event` as JSON-LD. Its `eventStatus` is
  `EventScheduled`, `EventCancelled` or, for a
  [postponed event](?page=sources#postponed-events), `EventPostponed`;
  `inLanguage` names the language of its texts. `offers` has one `Offer` per
  known price: a price without a kind stays one unnamed `Offer`, advance and
  door prices become `Offer`s named "Advance sale" and "Box office", in the
  language of the page. For a
  [sold-out event](?page=sources#sold-out-events), every `Offer` has the
  `availability` `https://schema.org/SoldOut`; without a price, it gets one
  `Offer` for that alone. If the event has an [image](?page=sources#event-images),
  `og:image`, `twitter:image` (with `summary_large_image`) and the JSON-LD
  point to it at the source; the image is never copied. Its share button shares
  this address, so messengers show a preview.
- **`places/index.html`** and **`places/<id>.html`:** the places, with a
  schema.org `Place` and their upcoming events (only with `places.json`). The
  list leaves out the opening hours of today, which would be wrong the day after
  the build.

The static pages look like the app: the same header with navigation, language
menu and colour scheme button, and the same event and place layout. Their
search field opens the app with the term (`?search=<text>`, also a
[command](?page=usage#commands)). Without JavaScript, search, the colour scheme
button, *Saved*, *About* and *Settings* are hidden; navigation, language menu
and all links work.

Past events no longer get a page, and the pages of past days, weeks and
weekends disappear with the next build. "Today" refers to the time of the last
build: `serve` rebuilds after every fetch, so after midnight the list of
events is updated with the next fetch.

## Sitemap and robots.txt

- `sitemap.xml` lists the events, the weekend, the places and the About page,
  and with static pages also the months with events, every event page and the place pages. With several
  languages it lists every version with its `hreflang` alternates, `x-default`
  being the default language.
- The pages of days, weeks and weekends are not listed, because they repeat
  events that the sitemap names one by one and by month. Each of them has its
  own canonical address and `hreflang` alternates.
- It is plain sitemaps.org XML without a stylesheet, so every browser shows
  it as an XML tree. The human-readable list is `events/`.
- `robots.txt` points to the sitemap. A custom `site/robots.txt` takes
  precedence.

## Error page

`build-site` writes a `404.html` per language, with or without static pages.
GitHub Pages serves the one in the root for unknown addresses, and `serve`
answers with status `404` and the page of the language in the address. It
carries `noindex` and is not in the sitemap. Static hosting knows one such
page for all addresses: with several [languages](?page=languages), a script
leads from an unknown address below `/<language>/` to the page of that
language; without JavaScript, the language menu does.

An instance can bring its own `site/404.html`, which then stays untouched. Do
not rely on inline styles in it: `serve` answers unknown addresses with the
site's [Content Security Policy](?page=setup#security-headers), which blocks
them. The default page uses the path of `baseUrl`, so an instance in a
subdirectory shows it without styles on `localhost`.

## Templates

The static pages are rendered from Go `html/template` files in the core's
`web/templates/`. They are not deployed with the site.
