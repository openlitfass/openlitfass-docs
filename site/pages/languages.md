# Languages

The interface of the calendar is available in British English (`en`, the base
language) and German (`de`). A site has one language of its content and, if
you want, further interface languages.

## Settings

| `instance.json` | Variable | Flag | Default | Meaning |
|---|---|---|---|---|
| `language` | `OL_LANGUAGE` | `-language` | `en` | language of the content and default interface language: a tag such as `en`, `de` or `de-AT` |
| `languages` | `OL_LANGUAGES` | `-languages` | `[]` | further interface languages, out of `en` and `de`, without the one of `language`; comma-separated in the variable and the flag |

```json
{
  "language": "de",
  "languages": ["en"]
}
```

The flag wins over the variable, the variable over `instance.json`
([Precedence](?page=configuration#precedence)). A malformed tag, an unknown or
repeated further language, or the site's own language among the further ones
stops `fetch`, `build-site` and `serve` with exit code 2.

A well-formed `language` without interface texts, such as `fr`, is accepted
with a warning: it still describes the content. Missing texts fall back from
the variant (`de-AT`) to the language (`de`) and then to `en`.

## What is translated

The interface is translated: labels, buttons, messages, dates, numbers and
prices, the frame of the static pages and the words in the addresses.

The content of the instance has one language, that of `language`. Two parts can
have texts in the further ones:

- **events** of sources that offer them: title, description and link
  ([Events in further languages](?page=sources#events-in-further-languages));
- **places**: description, opening hours and season, written by hand
  ([places.json](?page=places#placesjson)).

Everything else appears as written on every language version, and so does a text
without a translation: names of places and organisers, categories, `about`, own
pages in `site/` such as the legal notice. The search finds an event by its
original title too. [Calendar feeds](?page=calendar-feeds) exist once, in the
language of the content. On pages in another language, untranslated content
carries a `lang` attribute, so that screen readers pronounce it correctly.

## Addresses

The default language has no prefix. Every further language lives in a
directory named after it, and the words in the path follow the language:

| Page | `language: de` | further language `en` | `language: en` or unset | further language `de` |
|---|---|---|---|---|
| calendar | `/` | `/en/` | `/` | `/de/` |
| events | `/termine/` | `/en/events/` | `/events/` | `/de/termine/` |
| places | `/orte/` | `/en/places/` | `/places/` | `/de/orte/` |
| embed | `/embed.html` | `/en/embed.html` | `/embed.html` | `/de/embed.html` |

A language without interface texts gets the English words. The hash addresses
of the app (`#orte`, `#tag/2026-11-22`, `#<event-id>`) are not translated.

These addresses redirect:

- the prefixed form of the default language (`/de/termine/…` on a German site)
  to the address without prefix;
- `termine/` and `orte/` on a site whose language uses other words, so that
  links from before still work.

`serve` answers with `301`. On static hosting such as GitHub Pages,
`build-site` writes a small page for each old address that leads on and keeps
the query and the hash. If a reverse proxy or CDN has rules for `termine/` or
`embed.html`, adjust them to the new paths.

## How visitors choose a language

On a site with several languages, the header has a language menu: a globe with
the code of the page's language. Choosing a language stores it on the device
and opens the same view in that language. The
[settings](?page=settings) on the About page offer the same choice.

On a page without prefix, a visitor who has not chosen yet is sent to the
version of the first language their browser prefers that the site offers;
otherwise the default language stays. A stored choice always wins. Search
engine crawlers are not redirected. Without JavaScript the menu still works,
but nothing is stored or detected.

## Search engines

With several languages, every page names all its versions in `<link
rel="alternate" hreflang="…">`, and the [sitemap](?page=seo#sitemap-and-robotstxt)
lists them with `x-default` for the default language. Both need `baseUrl`. The
event pages state the language of the event in their JSON-LD (`inLanguage`), or both
if only a part is translated.

## Commands

The [search commands](?page=usage#commands) understand the words of the
instance's language and the English ones, on every language version.

## Custom front end

A customised `web/` directory needs `locales/en.json` and `locales/de.json`;
`build-site` fails without the catalogue of the base language. Instances can
not yet change single texts.
