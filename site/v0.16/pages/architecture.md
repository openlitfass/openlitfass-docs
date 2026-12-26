# How it works

This page explains what happens inside openLitfass. You do not need it to run
an instance, but it helps when something behaves unexpectedly or when you
want to contribute.

## Overview

```
sources/*.json ─┐
inbox/*.json   ─┤  fetch  ──►  data/events.json      ─┐
categories.json─┘              data/categories.json   │
                               data/sources.json      ├─  build-site  ──►  public/  ──►  web server
                               sources/*.json status  │
web/ (core) + site/ (instance) + instance.json ───────┘
places.json ──────────────────────────────────────────┘
```

Three Go programs work on an instance directory:

- **`fetch`** reads all sources and the inbox, normalises, filters and
  merges the events, and writes the JSON files in `data/`.
- **`build-site`** assembles the static site from the core front end
  (`web/`), the instance's `site/` and `data/`. It renders `index.html` with
  the values from `instance.json`, writes a page per view of the app
  and language ([Addresses](?page=languages#addresses)), inlines the logo, derives the favicon,
  writes `data/site.json` and `manifest.webmanifest`, stamps the service
  worker with an ID over the app files, resolves places, writes the [calendar
  feeds](?page=calendar-feeds) (`feeds/`), and optionally writes static
  pages, the sitemap and [`embed.html`](?page=embed).
- **`serve`** runs both on an interval and serves the result.

The front end (entry `web/js/main.js`) loads the JSON files with `fetch()`;
there is no API server. Apart from `golang.org/x/net/html` for HTML parsing,
`github.com/temoto/robotstxt` for `robots.txt` and `github.com/evanw/esbuild`
for bundling, the back end uses only the Go standard library.

## A fetch run

1. Load and check `categories.json`; stop if it is invalid.
2. Load every source file in `sources/` (alphabetical order) and the inbox.
   A file that cannot be loaded is skipped. Sources with `steps` or `forEach`
   and `requestDelaySeconds` are queued last.
3. Fetch the sources, each with its own timeout (20 seconds), and map
   their items to events. Sources are grouped by the host of their `url`
   (`www.` and letter case ignored): the sources of one host run one after
   another, and up to four hosts are fetched at the same time. The results
   are processed in the order of step 2, whichever source finished first.
4. Apply the common filters: drop past events and those beyond `daysAhead`,
   set `place`, then the category rules and `include`/`exclude`
   ([order](?page=categories#order-of-processing)). Then apply the source's
   [area](?page=sources#area).
5. Write each source's `status` back into its file; set `familyFriendly`
   from `categories.json`.
6. Validate: drop events without a title or with an implausible date.
7. Merge the same event from several sources; assign stable IDs; sort by
   date and time.
8. Write `data/events.json`, `data/categories.json` and `data/sources.json`,
   unless the result is empty.

Repeated runs with unchanged data differ only in time stamps (`generatedAt`
in `data/`, `status` in the source files), so the Git diff of a run shows the
real changes next to them.

## Fault tolerance

Every source is wrapped in the same layers:

- **Timeout** per source (20 seconds, at most 180 with `timeoutSeconds`), so
  a hanging server does not use up the time of the others. A source with
  `steps` or `forEach` and `requestDelaySeconds` gets the timeout per request
  instead and is queued last. The whole run has an outer limit,
  five minutes by default (`fetchTimeoutMinutes` in `instance.json`).
- **Slow hosts:** a hanging host holds up only its own sources, because
  other hosts are fetched alongside. Once a source runs into its timeout
  (its own limit or a network timeout), the remaining sources of that host
  are skipped for the run instead of each waiting for the same host. An
  error answer, a rate limit or a `robots.txt` block does not skip them.
- **Size limit:** a response body may be at most 16 MiB, counted after
  decompression, so a small compressed response cannot fill the memory. A
  larger one is an error of that source.
- **Panic recovery:** a crash inside a source, for example caused by
  unexpected data, becomes an error of that source.
- **Common filters** as described above.
- **Status tracking:** success or failure is written back to the source file.

On top of that:

- a broken source file is skipped, the others still load, and the skipped
  source keeps its events from the previous run; so do all sources if
  `sources/` cannot be listed;
- invalid events are dropped with a warning;
- a source that fails keeps its events from the previous run, unless the
  publisher blocks it ([opt-out signals](?page=sources#other-opt-out-signals));
- **empty data is never written:** while no source is active, or if all
  sources fail, the existing `data/events.json` stays untouched.

## Event IDs

Event IDs are derived from the date, start time and normalised title: a
readable beginning of the title plus a hash, for example
`tanztee-fuer-alle-3f9a1b2c`. They do not depend on the source, so an event
keeps its ID when a second source starts listing it; shared links and saved
stars keep working. Identical keys within one source get `-2`, `-3`. If the
organiser changes the title, date or start time, the ID changes. When merging
changes an ID, the earlier one is kept as an alias
([Merging](?page=sources#differently-worded-titles)).

Inbox events are the exception: their ID comes from the file name, and
occurrences of recurring inbox events add `@<date>` ([Inbox](?page=inbox)).
An event merged from the inbox and a feed keeps the inbox ID.

## Why inbox files are deleted late

`fetch` rebuilds `data/events.json` from scratch on every run from what the
sources deliver; it does not read the previous file. An inbox file deleted
right after its first run would make its event disappear on the next run.
The file therefore stays until the event's date has passed, which is exactly
when the event would drop out anyway.

## The site build

`build-site` writes into a fresh directory. `serve` builds into a new
directory under `.openlitfass-serve/` for every run and switches it live only
once it is complete, so a failed build leaves the previous version online.
`serve` sets cache headers: browsers revalidate HTML pages, `data/`, the
service worker and the manifest on every request (`no-cache`), and may keep
all other files for an hour.

## The front end

The front end is plain HTML, CSS and JavaScript without a framework and
without a build step for development. Its scripts are ES modules: `main.js` is the entry,
`lib/` holds logic without DOM access, `ui/` the controls and `views/` the
views; every visible text comes from `t()` (`i18n.js`), from one catalogue per
language (`web/locales/<language>.json`, used by `build-site` and the scripts
[alike](?page=languages)). It reads:

| File | Content |
|---|---|
| `data/events.json` | the events |
| `data/categories.json` | categories, icons and groups |
| `data/sources.json` | labels and websites of the sources |
| `data/places.json` | places (optional) |
| `data/site.json` | the values from `instance.json` and the list of calendar feeds |

`build-site` bundles and minifies the scripts with
[esbuild](https://esbuild.github.io/), used as a Go library, and writes a
source map next to each file:

| File | Loaded by |
|---|---|
| `js/app.bundle.<hash>.js` | the app (`index.html`) |
| `js/static.bundle.<hash>.js` | the static event, list and place pages |
| `js/embed.bundle.<hash>.js` | `embed.html` |

`js/data.js` stays a file of its own, so that the data is requested before the
app has arrived, and the core's style sheets are minified in place
(`css/theme.css` is left as the instance wrote it). The modules of the
instance's `site/js/` are part of the bundles. The separate modules are still
published, for pages of an instance that load them. With `-bundle=false` or
`OL_BUNDLE=false` nothing is bundled or minified and the pages load the
modules one by one. A `-web` directory whose `index.html` does not name
`js/app.bundle.js` is built that way, too.

The pages load the bundles, `data.js`, the style sheets and the other scripts
under names with a hash of their content (`css/style.0123456789.css`), so that
a browser never combines a new page with a file of an earlier build from its
cache. The files of the previous build are not kept: a cached page has its
files in the same cache. Except for the bundles they are published under their
plain names too, for pages of an instance that link them. With
`-bundle=false` the modules keep their names, so only the style sheets and the
classic scripts are hashed; use it for working on the front end, not for a
published site.

The service worker (`sw.js`) precaches the app and keeps the most recently
loaded data available offline, in a cache of its own that an update of the app
does not delete.

Visitor preferences (colour scheme, language, maps, images) and the saved events live
only in the browser's `localStorage`; there are no cookies and no server-side
state. The storage schema and its migrations: [Settings on the
device](?page=settings).

Formats of these files: [Data formats](?page=data-formats).
