# Event inbox

The inbox is the manual counterpart to the sources: for events that arrive
through no feed, such as a flyer, a phone call or a tip from the
neighbourhood. Put **one JSON file per event** into the instance's `inbox/`
directory and commit it. No URL and no mapping are needed. The
[config UI](https://config.openlitfass.org/?page=inbox) builds the file with a
form, also for recurring events.

## A single event

```json
{
  "title": "Flohmarkt am Marktplatz",
  "date": "2026-12-05",
  "startTime": "10:00",
  "endTime": "16:00",
  "category": "Markt",
  "description": "Trödel, Bücher und Kuchen.",
  "location": { "name": "Marktplatz", "address": "Marktplatz, 99999 Musterstadt" },
  "organizer": "Kiezinitiative",
  "url": "https://api.musterstadt.example/flohmarkt"
}
```

Template: `inbox/beispiel-event.example.json` in the example instance. Files
ending in `.example.json` are not read. A missing `inbox/` means no inbox
events and logs a warning; every run logs how many inbox events it loaded.

| Field | Meaning |
|---|---|
| `title` | required |
| `date` | required (unless `repeat` is set), `YYYY-MM-DD` |
| `startTime`, `endTime` | `HH:MM`; without `startTime` the event is all-day |
| `assumedDuration` | optional: minutes an event without `endTime` is taken to last ([Events without an end time](?page=sources#events-without-an-end-time)); the default duration of the instance applies without it |
| `showEstimatedEnd` | set by `fetch` from the instance; a value in the file has no effect |
| `description`, `category`, `organizer`, `url` | as for any event |
| `language` | optional: language of the event, a tag such as `en`, if it is not that of the [content of the instance](?page=languages#language-of-the-content) |
| `categories` | optional: several categories; the first one is the main category |
| `image` | optional `https` URL of an image at its source; it is linked, not copied ([Event images](?page=sources#event-images)) |
| `location` | `{ "name": …, "address": …, "lat": …, "lng": … }`; the coordinates are optional |
| `price` | `{ "free": true }`, `{ "free": false, "amount": 8 }`, or with advance and door prices `{ "free": false, "advance": 8, "door": 10 }` (either one alone works too; `amount` is then ignored); **if omitted, the price is unknown** and none is shown; `{ "free": false }` alone means unknown |
| `ticketRequired`, `registrationRequired`, `familyFriendly`, `cancelled`, `postponed`, `soldOut` | optional, default `false`; `postponed` also marks the event as cancelled |
| `place` | `id` or ref of a place in `places.json` ([Places](?page=places)) |
| `repeat` | for recurring events, see below |

Dates and times are wall-clock time in the instance's time zone; nothing is
converted.

> **Note:** an event is free only with `"price": { "free": true }`; without
> `price`, or with `"price": null`, the price is unknown.

The event's ID comes from the **file name**, not from its content: title, date
and time can be edited, and shared links, saved events and calendar entries
keep working. Do not rename the file, or they break. An `id` field in the file
is ignored and logged as a warning.

| File name (without `.json`) | ID |
|---|---|
| up to 100 lower-case ASCII letters, digits, `-` and `_`, starting with a letter or digit | the name as it is: `flohmarkt-marktplatz` |
| any other name, such as one with capitals, umlauts, spaces or dots | a readable form of the name plus a hash of it: `Frühlingsfest.json` becomes `fruehlingsfest-` and 8 hex digits |
| `index`, `gemerkt`, `ueber`, `einstellungen`, `orte` and the device names of Windows (`con`, `nul`, …) | the name plus its hash |

Up to version 0.14 the ID was made from date, start time and title. The first
run of a later version keeps each old ID of an upcoming event as an alias, so
old links and saved events still lead to it. This needs the previous
`data/events.json`.

## Recurring events

For opening hours, weekly classes and similar, use `repeat` instead of
`date`. All other fields apply to every occurrence.

```json
{
  "title": "Kinderbauernhof geöffnet",
  "description": "Montag bis Freitag 9–16:30 Uhr, außer an Feiertagen.",
  "startTime": "09:00",
  "endTime": "16:30",
  "location": { "name": "Kinderbauernhof", "address": "Musterstraße 2, 99999 Musterstadt" },
  "repeat": {
    "weekdays": ["mo", "di", "mi", "do", "fr"],
    "from": "10-01",
    "until": "03-31",
    "except": ["feiertage", "12-24", "12-31"],
    "daysAhead": 60
  }
}
```

| Field | Meaning |
|---|---|
| `weekdays` | `mo di mi do fr sa so` (also `mon`, `tue`, …); requires `from` |
| `from`, `until` | the period in which `weekdays` apply, see below |
| `dates` | additional days, also without `weekdays` |
| `except` | days on which the event does not take place |
| `daysAhead` | how far ahead occurrences are generated, in days (default 60, at most 3653, that is ten years and one day; a larger value is cut with a warning) |

`from` and `until` are either:

- **full dates** (`"2026-10-01"`): a fixed period; `until` is optional,
  without it the series is open-ended; or
- **month and day** (`"10-01"` to `"03-31"`): a season that recurs every
  year, also across the turn of the year. Both must use this form.

Use separate files for different times (summer and winter, weekdays and
weekends).

### Days in dates and except

| Entry | Meaning |
|---|---|
| `"2027-05-06"` | once, on that date |
| `"12-25"` | every year on 25 December |
| `"*-01"` | every month on the 1st |
| `"easter"`, `"easter+1"`, `"easter-2"` | relative to Western Easter Sunday: Easter Monday, Good Friday |
| `"easter+39"`, `"easter+49"`, `"easter+50"`, `"easter+60"` | Ascension Day, Whit Sunday, Whit Monday, Corpus Christi |
| `"feiertage"` | the name of a day list from `holidays.json` |

Easter is the only date openLitfass computes. Which public holidays apply is
up to the instance.

### Day lists (holidays.json)

The optional `holidays.json` defines named day lists that every inbox file
can use, so public holidays, school holidays or other recurring days are
maintained in one place. A list contains days as above or the names of other
lists:

```json
{
  "ostern": ["easter-2", "easter", "easter+1"],
  "pfingsten": ["easter+39", "easter+50"],
  "feiertage": ["01-01", "03-08", "05-01", "10-03", "12-25", "12-26", "ostern", "pfingsten"]
}
```

`holidays.example.json` in the example instance contains the public holidays
of Berlin and Easter Sunday; copy it to `holidays.json` and adapt it. List names must not look
like a day (`easter`, `12-25`). Write the wording for visitors, such as
"außer an Feiertagen", into the `description` yourself.

If `holidays.json` is invalid (bad JSON, an unknown entry, a list that
contains itself), the whole inbox fails for that run and keeps its events
from the previous run; the log names the problem.

### IDs of occurrences

Each occurrence gets its own ID, `<file name>@<date>`, for example
`wochenmarkt@2027-01-05`; the file name part follows the rule above.

## Life cycle of an inbox file

1. Add the file, commit and push. The workflow runs on pushes to `inbox/`
   and includes the event from then on.
2. The file stays in place and is read on every run, so the event remains
   visible. `fetch` rebuilds `data/events.json` from scratch each time; a file
   deleted right away would make the event disappear on the next run.
3. Once the event's date has passed, `fetch` deletes the file and the
   workflow commits the deletion.

For recurring events, the file is deleted once `until` and every date in `dates`
have passed. Files without `until`, with a season, or with yearly,
monthly or Easter-based days never expire; delete them yourself when they
are no longer needed.

## Invalid files

A file with invalid JSON, without `title`, with an unreadable `date`, an
invalid `repeat` or an unknown field (such as a misspelt name) is skipped and **not** deleted, so nothing is lost. The run
logs an error with the file name. Fix the file and commit it again.
