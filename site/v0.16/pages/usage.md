# Using the calendar

This page describes the front end that visitors see. It is the same for every
instance; only colours, logo, texts and content differ. The English interface
texts are quoted here; a German site shows the German ones
([Languages](?page=languages)).

![The calendar in dark mode](assets/img/example-dark.png)

## Header and navigation

The header holds the search field, the language menu (only with several
[languages](?page=languages)), the colour scheme switch and the navigation:
*Events*, *Places* (only with places), *Saved* and *About*. On phones the
navigation is at the bottom of the screen, out of the way while scrolling down,
and a button opens the search field. The *About* and *Settings* links below the
list appear only where there is no bottom navigation.

The date bar summarises what is shown: `[‹] [today] [from – until] [›]`, the
filter button and the switch *Day* | *Weekend* | *Period*. On small screens the
dates have a row of their own. On phones the date bar becomes one line while
scrolling down: the arrows, the date and the filter button. It is shown in full
again at the top of the page, after a tap on the date, or when one of its
fields gets the keyboard focus.

- **Period:** a day, the weekend, or a period. The box between the arrows holds
  its dates: one for a day, two for a weekend or a period. A new date of a
  weekend jumps to that weekend. The first time *Period* covers today and the
  six days after it; it has at most 60 days. An end date before the start date
  is corrected, and a start date after the end date moves the period along.
- The calendar button jumps back to today.
- The arrows move by the length of the selected period. Stepping to another day
  keeps the date bar as it is, in full or as one line. The dates are native date
  fields with the date picker of the browser.
- Swiping the list does the same as the arrows, and so do the left and right
  arrow keys ([Swiping](#swiping)). While a search covers all days, swiping,
  arrows and the period do nothing.
- The calendar starts on today and never shows earlier days. A period that has
  begun keeps its end.

The period is part of the address, so a view can be shared:
`/events/#2026-11-22`, `/weekend/#…`, `/period/#<start>` for seven days and
`/period/#<start>/<days>` otherwise ([Addresses](?page=languages#addresses)).

## Filters

Below about 1024 px, the filter button opens a sheet at the bottom of the
screen with a close button, *Reset* and a button with the number of hits
("Show 42 events"). Choices take effect at once. From 1024 px, the filters are
a sidebar next to the list. A week in columns needs the whole width: the
sidebar then folds back into the filter button.

The panel has three groups:

- **Nearby:** events within 1, 3, 5 or 10 km of the visitor, and *By distance*.
  See [Nearby](#nearby).
- **Categories** from the instance's `categories.json`. A
  [group](?page=categories#category-groups) selects all its members; its
  sub-categories unfold below it, and selecting a member narrows the choice
  to that member. With more than seven main categories, the six with the most
  upcoming events stay in sight and the rest are behind *More*.
- **Features:** free entry, family and children, ticket needed, registration
  needed.

Chosen filters appear as removable chips above the list; the filter button
shows their number. *Saved* ignores these filters; it has its own, set with a
[command](#commands).

### Nearby

- **Asking for the location:** the browser asks only when the visitor taps a
  radius or *By distance*, never when the page loads.
- **Radius:** 1, 3, 5 or 10 km. Tapping the active chip turns the filter off.
- **Sorting:** *By distance* sorts the events of each day, nearest first; the
  days stay in order. It works with or without a radius.
- **Distance on cards and details:** once the location is known, cards and
  event details show the distance.
- **Coordinates:** the event's own coordinates from the source (iCalendar
  `GEO`, or the mapping rules `locationLat` and `locationLng`, see
  [Field mapping](?page=field-mapping)), otherwise those of its matched
  [place](?page=places).
- **Events without coordinates** are hidden while a radius is active. The line
  above the list says how many, with *Distance off*.
- **Errors:** if the visitor denies access, the position is unavailable,
  locating takes too long or the page is not served over HTTPS, a message
  explains why.
- **Reset** turns off radius and sorting and forgets the location.

The group is missing when the site's
[Permissions-Policy](?page=setup#security-headers) forbids locating. The
[embedded list](?page=embed) has no nearby filter.

> **Privacy:** the location stays on the visitor's device. The browser
> calculates the distances itself; the location is not sent to the server or
> anyone else, not stored and not written to the address. It is kept in the
> page's memory until the visitor resets the filter or closes the page.
> Locating itself is done by the browser and operating system, which may use
> their own location services; that is outside openLitfass.

## The event list

Events are listed by day; the day headings stick below the date bar. The view
of one day has no day heading: the date bar names the day.

- **Columns:** from 1280 px, a period of two to seven days shows as columns,
  up to three as wide as the content and four to seven using the whole window.
  A day without events keeps its column with "No events". A period of four to
  seven days in columns shows every event of each day and opens at the top.
  Longer periods, a search and *Saved* are lists.
- **Today's status:** events in progress are tinted and labelled "On now";
  finished events step back and are labelled "Ended". An event without an end
  time counts as in progress for its
  [duration](?page=sources#events-without-an-end-time), else for two hours, an all-day event for the whole
  day. The list opens at the first event that starts from now on, and the
  status is refreshed every minute.
- **Still running:** while today is shown, a strip under the date bar lists the
  events that are running and end later than the next one starting. It stays
  there while scrolling; a tall strip scrolls within itself. It is not shown in
  the week in columns or when sorting by distance. In windows lower than 500 px
  nothing stays at the top.
  A running event stands in a strip under the date bar while its card in the
  list is off screen. The strip is as wide as the cards and lies over the list,
  which does not move when it grows or shrinks.
- **Cancelled events** stay in the list, marked "Cancelled" with a
  struck-through title, so that nobody turns up in vain
  ([Cancelled events](?page=sources#cancelled-events)). Postponed events are
  marked "Postponed".
- **Sold-out events** stay in the list with the label "Sold out"
  ([Sold-out events](?page=sources#sold-out-events)).

When there is nothing to show, the message says why (the period, the filters,
the search, no saved events) and offers one way on, such as *Show next events*
or *Reset filters*. An address that leads to no event or place gets a message,
too. Offline or on a bad connection, the app shows the last saved copy with
its age and a *Try again* button.

## Search

The search covers all upcoming events, not just the selected period, and
ignores accents (ß matches ss). The placeholder reads "Search or / for
commands".

From two characters on, it suggests up to three entries per group, each with
the number of upcoming events:

- **Places:** a place opens its page; a venue without a page shows its events.
  A place is also found by the locations of its events.
- **Categories:** choosing one sets the category filter; the period stays.
- **Events:** choosing a title shows exactly the events with that title.

Names that differ only in case, spaces, punctuation or accents are one entry.
The last line shows all hits for the term. While searching, a heading names the
term and the number of hits, and says that all upcoming days were searched.
Arrow keys, Enter and Escape work as expected.

On the places page, the search field searches places (name, type, address)
instead.

### Commands

A leading `/` addresses a section and, for events, saved events and places,
sets filters. Commands work in the language of the instance and in English, on
every language version; on a German site:

| Section | English | German | Leads to |
|---|---|---|---|
| Events | `/events` | `/termine` | the list, with the filters of the command only |
| Places | `/places` | `/orte` | the places (only with places) |
| Saved | `/saved` | `/gemerkt` | the saved events |
| About | `/about` | `/über`, `/ueber` | the About page |
| Settings | `/settings` | `/einstellungen` | the settings on the About page |

| Filter | English | German | Values | Sections |
|---|---|---|---|---|
| Distance | `location:` | `ort:` | `1km`, `3km`, `5km`, `10km` (the unit may be left out) | events, saved, places |
| Category | `category:` | `kategorie:` | events and saved: categories and groups of the instance, several allowed, such as `kinder-familie` or `"Kinder & Familie"`; places: one [place type](?page=places#placesjson) | events, saved, places |
| Feature | `feature:` | `merkmal:` | `free`, `family`, `ticket`, `registration` / `kostenlos`, `familie`, `ticket`, `anmeldung`; several allowed | events, saved, places |
| Date | `date:` | `datum:` | `today`, `tomorrow`, `weekend`, `week` / `heute`, `morgen`, `wochenende`, `woche` | events, saved, places |
| Place | `place:` | `veranstaltungsort:` | the events of one place, named by its name (any word of it may be typed first) or its `id`, such as `place:knirpsenfarm` | events |

Examples: `/events location:3km category:sport`, `/saved date:weekend`,
`/places date:tomorrow`. Case, accents, spaces around `:` and mixing the two
languages do not matter. A command replaces all filters of its section; for
events, the period stays unless the command names a date. A pair that does not
fit is named in the suggestions, and Enter then changes nothing. The position
of the device never goes into the address.

## Event details

Tapping an event opens its details with a shareable address (`/events/#<event-id>`):

- labelled rows: when, place (with a link to the [place page](?page=places)
  and the address), price, registration, suitable for and organiser; an unknown
  fact has no row;
- the description, with web addresses turned into links, and the sources;
- the event image from the source, if the source provides one
  ([Event images](?page=sources#event-images)): by default a button *Load image
  from …*, loaded only after a click;
- when coordinates are known, the [map](#the-map), and *Plan route*, which opens
  OpenStreetMap directions in a new tab. If the map comes from another server,
  it loads only after a click on *Show map*. Maps and images can be set to load
  always or never in the [settings](?page=settings);
- *Add to calendar* downloads an `.ics` file
  ([Calendar feeds](?page=calendar-feeds));
- *Share* opens the system share sheet on mobile devices (only over HTTPS) or
  copies the link.

The buttons ‹ and › next to the star open the previous and next event; swiping
left and right and the left and right arrow keys do the same. The order is
that of the view the event was opened from: the list with its filters and
search, continuing past the period; *Saved*; or the place page. A shared link
pages through all upcoming events. Paging replaces the address, so *Back*
still returns to the list.

### Swiping

Swiping works in the list and in the event details. It reacts only to mainly
horizontal movements, so scrolling is unaffected. Touches that start right at
the screen edge are left to the system's back gesture. While zoomed in, a
horizontal swipe moves the zoomed page instead of paging. With "reduce motion"
set on the device, the content changes without sliding.

### The map

Drag the map to move it, or use the arrow keys once it has the focus. The
buttons +/− in its corner, the same keys and a double click zoom; the wheel zooms
only with *Ctrl* or *Cmd*, so scrolling the page never gets stuck on the map. On
a touch screen, two fingers move and zoom the map, and one finger scrolls the
page.

> **Note:** by default the map loads tiles from `tile.openstreetmap.org`, which
> receives the visitor's IP address. Mention this in the instance's privacy
> policy, or serve [your own tiles](?page=maps#tiles-of-your-own).

## Saved events

Every card has a star. A filled star means the event is saved. Saved events
are stored only in the visitor's browser; no account is needed and nothing is
sent anywhere.

The [command](#commands) `/saved` with `location:`, `category:`, `feature:` or
`date:` narrows the saved events. These filters are separate from those of the
event list; they show as removable chips, and the page says how many of the
saved events are listed.

## Places

With a `places.json`, the navigation has *Places*. Chips filter by type,
headings group the list, and every card shows the name, the address, the
opening hours today and the number of upcoming events. Places with upcoming
events come first; *By distance* sorts by the position of the device, asked for
only on that tap. A [map](#the-map) shows all places as points; the points follow the chips and the search. Each place has a
page with details, map, opening hours and its upcoming events
([Places](?page=places)).

The [command](#commands) `/places` narrows the list by `location:`,
`category:`, `feature:` and `date:`; each choice shows as a removable chip.

- `location:` leaves out places without coordinates and says so.
- `feature:` lists the places with these [features](?page=places#features).
- `date:` lists the places that are open on at least one of the days, by their
  [opening hours](?page=places#opening-hours); seasons and public holidays
  count. Places without `hours` cannot be judged: they are left out, and a line
  below the list says how many, with a button that shows them. The status line
  on a card still refers to the present.

## About page, subscribing and settings

The *About* page shows the instance's `about` text, *Subscribe to events* and
*Report event*, the sources behind one row "Events from N sources, updated …",
the settings, the legal notice and privacy policy, the feedback links for this
site and "Run with openLitfass". All of it comes from
[instance.json](?page=configuration#instancejson). Other pages show the footer
instead.

*Subscribe to events* and *Subscribe* on a place page offer the matching
[calendar feeds](?page=calendar-feeds): all events, the one chosen category or
the place.

The **settings** section holds the language (only with several), the colour
scheme, whether maps and event images from other servers load after a click,
always or never, and everything the calendar has stored in the browser, with
buttons to delete it. Details: [Settings on the device](?page=settings).

## Light and dark mode

Without a choice, the system setting applies. The switch in the header sets the
scheme and remembers it. If the choice matches the system setting again, the
page follows the system once more.

## Install and offline use

The calendar is a progressive web app: it can be installed on the home screen,
and the service worker keeps the page and the most recently loaded events
available offline. Installable icons need `site/icon-192.png` and
`site/icon-512.png` in the instance ([Theming](?page=theming#icons)).

## Without JavaScript

With [static pages](?page=seo) enabled, `/events/` already contains today's
events, or those of the next day with events, with links to that day, weekend
and week, to the month pages and to a page per event. Visitors without
JavaScript move through the days, weeks and weekends from there
([What static pages contain](?page=seo#what-static-pages-contain)); they and
search engines see those pages.
