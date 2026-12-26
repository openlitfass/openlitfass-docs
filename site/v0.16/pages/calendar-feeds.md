# Calendar feeds

Every instance publishes its events as iCalendar feeds. Visitors can
subscribe to them in a calendar app (Apple Calendar, Thunderbird, Outlook,
Google Calendar and others), and the app keeps the events up to date. There
is nothing to configure: `build-site` writes the feeds whenever the instance
has events (`data/events.json`).

## Feeds

| Path | Content |
|---|---|
| `feeds/all.ics` | all upcoming events |
| `feeds/category/<slug>.ics` | the events of one category from [`categories.json`](?page=categories); a group includes its members, as in the category filter |
| `feeds/place/<place-id>.ics` | the events at one place from [`places.json`](?page=places) |
| `feeds/event/<event-id>.ics` | a single event, behind the *Add to calendar* button |

The slug of a category is its name in lower case, with umlauts written out
and every other character between words replaced by `-`: "Natur & Umwelt"
becomes `natur-umwelt.ics`, "Bühne" becomes `buehne.ics`. Every category and
every place gets a feed, an empty one too, so a subscription keeps working
while nothing is on. A feed for a category or place that is removed
disappears with it.

### Feeds per language

A further [language](?page=languages) has the same files below its directory
(`en/feeds/all.ics`) when events have
[translated texts](?page=sources#events-in-further-languages) in it. Its feeds
carry the translations, the original text where an event has none, and its app,
static and embed pages link them. Without translated events its pages link the
feeds above; translations of places alone do not count.

The feeds of a language disappear when no event has a translation any more, and
subscriptions to them fail until one has.

`data/site.json` lists the feeds of the default language for the app under `feeds`
([Data formats](?page=data-formats#sitejson)), and `index.html` links
the `feeds/all.ics` of its language as
`<link rel="alternate" type="text/calendar">`.

The feeds of before 0.16.0 (`kalender/alle.ics`, `kalender/kategorie/`,
`kalender/ort/`, `kalender/termin/`) are still written with the same content,
so existing subscriptions keep working.

Any combination of filters would need a server that builds feeds on
request. openLitfass sites are static, so there are only these fixed files.

## Subscribing

- **About page:** *Subscribe to events* offers all events, and the chosen
  category first if exactly one category is selected.
- **Place page:** *Subscribe* offers the place's feed.
- **[Embedded calendar](?page=embed):** the footer links to the feed that
  matches the embed's filter, as a `webcal://` link.

Each feed has two buttons. *Open in calendar app* opens a `webcal://` link,
which the system hands to the default calendar app. *Copy link* copies
the `https://` address; Google Calendar needs it under "Other calendars → From
URL".

Feeds ask calendar apps to reload every six hours
(`REFRESH-INTERVAL` and `X-PUBLISHED-TTL`). Many apps use their own
interval instead.

## What is in a feed

The feeds in `feeds/` have the events in their original language and the few
texts of the feed itself in the default interface [language](?page=languages);
[those of a further language](#feeds-per-language) use that language.

- **Range:** the events in `data/events.json` from today on, up to the
  sources' `daysAhead`. Past events are not in the data, so they also
  disappear from subscribed calendars.
- **UIDs:** `<event-id>@<host>`, where host is the host of `baseUrl` (or
  `openlitfass` without one). Event IDs do not depend on the source
  ([merging](?page=architecture)), so the UID stays the same when a second
  source reports the event. For an event joined by a
  [fuzzy merge](?page=sources#differently-worded-titles), the UID is the
  smallest of its id and its aliases, so it stays the same when another
  source wins the merge.
- **Cancelled events** stay in the feed with `STATUS:CANCELLED` and
  "Cancelled: " (German: "Abgesagt: ") in front of the title, so subscribers
  see the cancellation. A [postponed event](?page=sources#postponed-events)
  gets "Postponed: " ("Verschoben: ") instead.
- **Sold-out events** have no iCalendar status; their description starts
  with "Sold out." ("Ausverkauft.", [Sold-out events](?page=sources#sold-out-events)).
- **Time zone:** times use the instance's `timezone` (`TZID`). The feed
  contains a matching `VTIMEZONE`, built from the actual changes between
  standard and summer time. All-day events are dates without a time; a timed
  event without an end time has only a start.
- **Links:** the event's own `url` if it is an `http(s)` address, otherwise
  its page in the app (`<baseUrl>/#<event-id>`, only with `baseUrl`).
- **No `SEQUENCE` or `LAST-MODIFIED`:** openLitfass keeps no history of
  changes. `DTSTAMP` is the time of the last fetch (`generatedAt`).
  Calendar apps match events by UID and take over changes on reload.

### Daily repeats

Some sources report exhibitions or opening hours as one event per day. In
the app they stay separate events; in a feed they become one entry:

- Events with the same title, place, start and end time on at least three
  days, with no more days missing between the first and the last day than
  take place, are written as one daily series (`RRULE:FREQ=DAILY`). Missing
  days are `EXDATE`s, e.g. a weekend when a place opens Monday to Friday.
- All-day events on consecutive days without a gap become one entry that
  spans the days.
- A cancelled day is not part of a series. It appears on its own, as a
  cancelled event.
- Sold-out days and days with tickets left form separate series.
- The series takes its description and link from its first day. Its UID is
  `serie-<hash>@<host>` and stays the same as days pass.

Weekly repeats are not combined. The files for single events
(`feeds/event/`) never combine anything.

## Serving

`serve` sends `.ics` files as `text/calendar; charset=utf-8`. Another web
server should do the same; most already know the type. GitHub Pages does.
