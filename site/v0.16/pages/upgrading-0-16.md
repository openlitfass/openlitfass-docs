# Upgrading to 0.16.0

openLitfass 0.16.0 changes the format of an instance. An instance that has
not been migrated still runs: the core migrates it in memory on every run and
logs an error until its files are migrated. Work through the steps in this
order.

## 1. Check what concerns you

| If your instance … | then |
|---|---|
| is any instance | [migrate it](#2-migrate-the-instance) |
| sets no `language` | it [was German and is now English](#language) unless the migration sets `de` |
| has its own HTML pages or scripts in `site/` | [rename tokens and link the style sheets](#3-own-pages-and-theme) |
| has proxy rules, statistics or own pages that name addresses | [the addresses change](#5-addresses) |
| has its own `web/` directory | [update it](#4-custom-web-directory) |

## 2. Migrate the instance

The core checks `schemaVersion` in `instance.json`: the version whose format
the whole instance follows, theme included. A missing field counts as
`0.15.0`; 0.16.0 works with `0.16.0` or later.

An older instance does not stop the core. `fetch`, `build-site` and `serve`
apply the same changes as the migration below in memory: `language` becomes
`de` where it is missing, and the renamed colour tokens are renamed in the
`theme.css` of the built site. They write nothing into the instance, exit with
code 0 and log at level `error` on every run:

```text
level=ERROR msg="instance in an outdated format, migrated in memory" err="instance.json: \"schemaVersion\" is missing, which counts as 0.15.0, but this openLitfass works with 0.16.0 or later: it migrates the instance in memory on every run; migrate its files with the config UI at https://config.openlitfass.org"
```

A `schemaVersion` newer than the core understands, or one that is not a
version, still stops the commands with exit code 2. So does an older instance
with a field that 0.16.0 rejects; the log then names both.

Migrate the files with the [config UI](https://config.openlitfass.org):

1. On the start page, load the whole instance: its folder, a ZIP or its public
   git repository. `site/css/theme.css` has to be part of it, or its colours
   are not migrated.
2. Read the list of changes and choose *Migrate to 0.16.0*. It renames the
   nine state colour tokens in `theme.css`, sets `language` to `de` where it is
   missing and writes `"schemaVersion": "0.16.0"`. Nothing else is changed.
3. Choose *Download all (ZIP)* and put the changed files into the instance.

> **Important:** migrate the files after the image, not before. openLitfass
> 0.15 does not know `schemaVersion` and stops at the unknown field. 0.16.0
> runs an instance that is not migrated, so updating the image first (for
> example by merging the Dependabot pull request of the template's GitHub
> Actions workflow) keeps the site online; migrate the files afterwards to end
> the error in the log. Migrated files and the new `FROM` line in one commit
> work, too.

### Language

The default of `language` changed from `de` to `en`. The migration writes
`"language": "de"` for an instance that sets none, which keeps a German site
German; until then, the core uses `de` in memory. If your site is English,
change it to `"en"` or remove it. For an English interface by default on German
content, set `"language": "en"` and
[`"contentLanguage": "de"`](?page=languages#language-of-the-content). A malformed
value such as `de_DE` now stops the commands with exit code 2.
[Languages](?page=languages) explains further interface languages.

## 3. Own pages and theme

The migration changes only `site/css/theme.css`. In other files under `site/`,
rename by hand:

| Old | New |
|---|---|
| `--color-erfolg-100`, `-500`, `-text-on-500` | `--color-success-100`, `-500`, `-text-on-500` |
| `--color-warnung-100`, `-500`, `-text-on-500` | `--color-warning-100`, `-500`, `-text-on-500` |
| `--color-fehler-100`, `-500`, `-text-on-500` | `--color-danger-100`, `-500`, `-text-on-500` |

There are no aliases: an old name no longer has an effect. A hand-written page
that uses the core's style sheets links `css/tokens.css` before
`css/style.css`.

The core has new [colour roles](?page=theming#colour-roles) with their own
contrast. The config UI's [theme page](https://config.openlitfass.org/?page=theme)
shows the contrast of your colours. A theme that styles the class
`.bottom-nav`, `body.is-wide`, `#periodMenu` or `.subscribe-dialog` needs the
new names (`.app-nav`, `.dialog`); `body.is-wide` and `#periodMenu` are gone.

## 4. Custom web directory

A customised `web/` needs `locales/en.json` and `locales/de.json`, the new
text keys and the current templates. Compare your copy with the core's
`web/`. Removed texts include `period.week` and `backend.filter.period`.

## 5. Addresses

Every view has a real path with an English word, in every language
([Addresses](?page=languages#addresses)). The former addresses lead to the new
ones, so shared links and embeds keep working:

| Before | Now |
|---|---|
| `/`, `/#tag/2026-12-26` | `/events/`, `/events/#2026-12-26` |
| `/#<event-id>` | `/events/#<event-id>` |
| `/#wochenende/…`, `/#woche/…`, `/#zeitraum/…` | `/weekend/#…`, `/period/#…` |
| `/#orte`, `/#ort/<id>` | `/places/`, `/places/#<id>` |
| `/#gemerkt`, `/#ueber`, `/#einstellungen` | `/saved/`, `/about/`, `/settings/` |
| `/?suche=…` | `/events/?search=…` |
| `/termine/<id>.html`, `/orte/<id>.html` | `/events/<id>.html`, `/places/<id>.html` |
| `/kalender/alle.ics` and the other feeds | `/feeds/all.ics`; the former files are still written |
| `embed.html?kategorie=…&tage=…` | `embed.html?category=…&days=…`; the [former names](?page=embed#url-parameters) still work |

Update reverse proxy or CDN rules that name `termine/` or `orte/`, and links
in your own pages below `site/`. An instance with a directory `events/`,
`weekend/`, `period/`, `places/`, `saved/`, `about/`, `settings/` or
`feeds/` in `site/` has to rename it.

Statistics by address see the new paths, and a change of the view changes the
path, not only the part after `#`. `/` only leads on to `/events/` and does not
load `custom-script.js`, so link to `/events/` where you want to know the
website a visitor came from ([Custom script](?page=theming#custom-script)).

Installed apps now start at `/events/`. With `baseUrl` set, the manifest names
their former identity (`id`), so the browser treats them as the same app.

## 6. Update the image

Change the image tag or the `FROM` line in `.github/openlitfass/Dockerfile`
([Updating](?page=updating#updating-to-a-new-release)), run `fetch` once
against a copy of the instance and look at the log, `data/events.json` and the
site.

## What else changes

- `serve` opens its ports before the first build and answers `503` until it is
  online; a stop cancels a running build
  ([Health endpoint](?page=monitoring#health-endpoint),
  [Shutdown](?page=monitoring#shutdown)).
- Maps can be moved and zoomed, on touch screens with two fingers. An instance
  can serve its own map tiles and look up coordinates for addresses
  ([Maps](?page=maps)). Maps from its own tiles appear at once. Without the new
  settings, the tiles still come from OpenStreetMap after a click.
- Events over several days from iCalendar sources now follow the
  [opening hours](?page=sources#events-over-several-days): at a place with
  `hours` they get those times and are left out on closed days.
- An `end` on a later day in an `rss`, `json` or `html` mapping gives one
  event per day (timed events only from 24 hours on).
- The static list of the next seven days is gone. `/events/` has one day
  prerendered, today or the next one with events; all others are on
  [month pages](?page=seo#what-static-pages-contain).
- Visitors find the period in the date bar, subscribing on the About page and
  the settings there, too ([Using the calendar](?page=usage)).
