# Data formats

`fetch` and `build-site` write JSON files that the front end reads. They are
also useful for anything else that wants the events of an instance: they are
public files of the built site, for example `https://termine.musterstadt.example/data/events.json`.

## events.json

```json
{
  "format": 1,
  "generatedAt": "2026-07-05T15:40:00Z",
  "events": [
    {
      "id": "flohmarkt-am-marktplatz-3f9a1b2c",
      "title": "Flohmarkt am Marktplatz",
      "description": "…",
      "category": "Markt",
      "date": "2026-07-07",
      "startTime": "10:00",
      "endTime": "16:00",
      "location": { "name": "Marktplatz", "address": "Marktplatz, 99999 Musterstadt" },
      "price": { "free": true, "amount": null },
      "organizer": "Kiezinitiative",
      "url": "https://api.musterstadt.example/flohmarkt",
      "image": "https://api.musterstadt.example/img/flohmarkt.jpg",
      "source": "kiezkalender",
      "sources": ["kiezkalender"],
      "ticketRequired": false,
      "registrationRequired": false,
      "familyFriendly": false,
      "cancelled": false,
      "place": "osm:way/123456"
    }
  ]
}
```

| Field | Meaning |
|---|---|
| `format` | version of this file format, currently `1`; missing in files written before v0.13.0, which are format 1 |
| `generatedAt` | time of the run; the app shows it in the event details ("updated …") |
| `id` | stable ID ([Event IDs](?page=architecture#event-ids)) |
| `title`, `description` | text; the description keeps its paragraphs |
| `category` | the main category ([Categories](?page=categories)); empty if the event has none |
| `categories` | optional: every category of the event, translated with `categoryMap` ([several categories](?page=categories#several-categories-per-event)) |
| `date` | `YYYY-MM-DD`, in the instance's time zone |
| `startTime`, `endTime` | `HH:MM`, in the instance's time zone; empty start time = all-day |
| `assumedDuration` | only present for an event without an end time that has a [duration](?page=sources#events-without-an-end-time): minutes, rounded up to 15; not an end time |
| `showEstimatedEnd` | only present, as `true`, when the site shows the start plus `assumedDuration` as the end |
| `location` | `name`, `address`, optionally `lat` and `lng` in degrees: from the source (iCalendar `GEO`, the mapping rules `locationLat`/`locationLng` or an inbox file), for an event taken over from another instance from its place there, or [looked up for the address](?page=maps#addresses-without-coordinates) |
| `price` | `free`, and the amounts in euros: `amount` (a price without a kind, `null` if not set), or `advance` (advance sale) and `door` (box office), each left out if not set; never `amount` together with `advance`/`door`. `free: false` without any amount = unknown. Instances that [import](?page=source-types#openlitfass-instances) the file read all of them |
| `organizer`, `url` | optional; an event without a link of its own gets `<baseUrl>/#<id>` (with `baseUrl`); `url` is `http(s)` or `mailto:` |
| `image` | optional `https` URL of the image at the source (only for sources with `"images": true` and for inbox events) |
| `source` | the source whose version is shown |
| `sources` | all contributing sources, the shown one first |
| `aliases` | optional: earlier ids of events that a [fuzzy merge](?page=sources#differently-worded-titles) joined with this one; links to them lead here |
| `language` | only present if the event is in another language than the [content of the instance](?page=languages#language-of-the-content) |
| `descriptionLanguage` | only present if the description comes from a source in another language than the rest |
| `ticketRequired`, `registrationRequired`, `familyFriendly`, `cancelled` | always set |
| `postponed` | only present, as `true`, when the event was moved to another date ([Postponed events](?page=sources#postponed-events)); such an event is always also `cancelled` |
| `soldOut` | only present, as `true`, when the source reports the event as sold out ([Sold-out events](?page=sources#sold-out-events)) |
| `place` | optional place reference from the source |
| `imported` | only present, as `true`, on events taken over from another instance ([openLitfass instances](?page=source-types#openlitfass-instances)) that no other source of this instance reports |

Events are sorted by date and start time. Past events are not included.

`format` changes only when a change would make an older reader misread the
file, for example a field that changes its meaning. New optional fields
don't change it, so readers should ignore fields they don't know. An
instance that reads another instance's file refuses a newer format with an
error instead of guessing.

In the built site, `build-site` adds **`placeId`**, the resolved place
([Places](?page=places#which-place-an-event-belongs-to)). The file in the
instance's `data/` does not contain it.

## categories.json

```json
{
  "generatedAt": "2026-07-15T08:00:00Z",
  "categories": [
    { "name": "Kultur", "icon": ["M12 21a9 9 0 0 1 0 -18…", "…"] },
    { "name": "Kino", "group": "Kultur", "icon": ["…"] }
  ]
}
```

All categories of the instance's registry in its order, followed by unknown
categories found in the current events. `icon` holds SVG path data for a
24 × 24 box. Written from the same final event list as `events.json`, so the
two never diverge.

## sources.json

```json
{
  "generatedAt": "2026-11-23T20:37:46Z",
  "sources": [
    {
      "name": "beispiel-ical",
      "label": "Beispiel-Bühne",
      "homepage": "https://buehne.example",
      "lastSuccess": "2026-11-23T20:37:32Z"
    }
  ]
}
```

The public part of the source files (disabled sources left out) plus an entry
`inbox` for hand-entered events, for the source line of an event and the list of
sources on the About page. `label` defaults to `name`; `homepage` and
`lastSuccess` may be missing. Feed URLs and errors are not included.

## place-coordinates.json

Only in the instance's `data/`: the coordinates that `fetch` found for places
without `lat` and `lon` ([Maps](?page=maps#addresses-without-coordinates)), by
place id. `build-site` uses an entry while the place still has that address and
adds the coordinates to `places.json` of the site.

```json
{
  "beispiel-buehne": { "address": "Musterstraße 4, 12345 Musterstadt", "lat": 51.16, "lon": 10.45 }
}
```

## places.json

The checked content of the instance's `places.json`, with `types` and
`places` as described in [Places](?page=places#placesjson). Written by
`build-site`, only if the instance has places. It adds `hoursRules` (the parsed
`hours`) and `hoursView` (the weekly table) to each place, plus `hoursViews` for every further [language](?page=languages), and `holidayDates`
(public holidays of this and next year) next to `publicHolidays`.

## translations.<language>.json

```json
{
  "format": 1,
  "language": "en",
  "events": {
    "lesung-3f9a1b2c": { "title": "Reading", "description": "…", "url": "https://buehne.example/en/lesung" }
  },
  "places": {
    "beispiel-buehne": { "description": "…", "openingHours": "…", "season": "…" }
  }
}
```

The texts of events and places in a [language](?page=languages) of the site other
than their own, by the `id` in `events.json` and `places.json`. Every text is optional: a
missing one, or a missing event, has no translation. `fetch` writes the events
([Events in further languages](?page=sources#events-in-further-languages));
`build-site` adds the places. Without any text there is no file. Only pages in
that language load it, and `events.json` stays the same.

## site.json

The content of `instance.json`, with the defaults for `title`, `language` and
`shortName` filled in (`language`, `languages` and `contentLanguage` as resolved from the settings) and `version` added if `showVersion` is on. Written by
`build-site`, for the front end.
If the instance has events, `feeds` lists the [calendar
feeds](?page=calendar-feeds), with paths relative to the site root:

```json
"feeds": {
  "all": "feeds/all.ics",
  "categories": { "Natur & Umwelt": "feeds/category/natur-umwelt.ics" },
  "places": "feeds/place/",
  "events": "feeds/event/"
}
```

`places` and `events` are directories: the feed of a place or event is
`<directory><id>.ics`. `places` is missing without places.

## iCalendar files

The feeds and the "Add to calendar" files are iCalendar (RFC 5545), written by
`build-site`: [Calendar feeds](?page=calendar-feeds).
