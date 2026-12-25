# Upgrading to 0.16.0

openLitfass 0.16.0 has breaking changes. Above all, an instance that has not
been migrated does not start: `fetch`, `build-site` and `serve` stop with exit
code 2. Work through the steps in this order.

## 1. Check what concerns you

| If your instance … | then |
|---|---|
| is any instance | [migrate it](#2-migrate-the-instance) |
| sets no `language` | it [was German and is now English](#language) unless the migration sets `de` |
| has its own HTML pages or scripts in `site/` | [rename tokens and link the style sheets](#3-own-pages-and-theme) |
| has `language` other than German | [the addresses change](#5-addresses) |
| has its own `web/` directory | [update it](#4-custom-web-directory) |

## 2. Migrate the instance

The core checks `schemaVersion` in `instance.json`: the version whose format
the whole instance follows, theme included. A missing field counts as
`0.15.0`; 0.16.0 needs `0.16.0` or later. A version newer than the core
understands stops it, too. The message says which:

```text
instance.json: "schemaVersion" is missing, which counts as 0.15.0, but this openLitfass needs 0.16.0 or later: migrate the instance with the config UI at https://config.openlitfass.org
```

Migrate with the [config UI](https://config.openlitfass.org):

1. On the start page, load the whole instance: its folder, a ZIP or its public
   git repository. `site/css/theme.css` has to be part of it, or its colours
   are not migrated.
2. Read the list of changes and choose *Migrate to 0.16.0*. It renames the
   nine state colour tokens in `theme.css`, sets `language` to `de` where it is
   missing and writes `"schemaVersion": "0.16.0"`. Nothing else is changed.
3. Choose *Download all (ZIP)* and put the changed files into the instance.

> **Important:** update the image in the same step. openLitfass 0.15 does not
> know `schemaVersion` and stops at the unknown field, and 0.16.0 refuses an
> instance that is not migrated. With the template's GitHub Actions workflow,
> put the migrated files and the new `FROM` line in one commit, or add them to
> the Dependabot pull request before you merge it.

### Language

The default of `language` changed from `de` to `en`. The migration writes
`"language": "de"` for an instance that sets none, which keeps a German site
German. If your site is English, change it to `"en"` or remove it. A malformed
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

Path names follow the language. A German site keeps `termine/` and `orte/`.
A site with `language` `en` or another non-German language now has `events/`
and `places/`; the old addresses redirect
([Addresses](?page=languages#addresses)). Update reverse proxy or CDN rules
that name `termine/` or `embed.html`.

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
- Events over several days from iCalendar sources now follow the
  [opening hours](?page=sources#events-over-several-days): at a place with
  `hours` they get those times and are left out on closed days.
- An `end` on a later day in an `rss`, `json` or `html` mapping gives one
  event per day (timed events only from 24 hours on).
- `termine/` (or `events/`) shows the next seven days; all events are on
  [month pages](?page=seo#what-static-pages-contain).
- Visitors find the period in the date bar, subscribing on the About page and
  the settings there, too ([Using the calendar](?page=usage)).
