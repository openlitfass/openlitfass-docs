# Config UI

The [config UI](https://config.openlitfass.org) builds the files of an
instance with forms in the browser. Nothing you enter or load is sent to a
server. Its start page loads a whole instance and checks it, and
[How it works](https://config.openlitfass.org/?page=how-it-works) explains
loading, checking and downloading. This page covers what single forms do
beyond filling in a file; what a setting means is in the
[configuration reference](?page=configuration).

`serve` reads its settings from `instance.json` at start, so restart it after
you changed the file.

## Update an older instance

For an instance in the format of an older openLitfass version, such as one
without `schemaVersion` in `instance.json`, the start page offers an update.
*Show the changes* lists them per file, *Update to …* applies them to the
loaded files, which you then download and commit, and *Keep the format* leaves
the instance as it is. Load `site/css/theme.css` with the instance, or its
colours are not updated
([Upgrading to 0.16.0](?page=upgrading-0-16#2-migrate-the-instance)).

## Test a source with a sample

The [source page](https://config.openlitfass.org/?page=source) can't fetch
the source's URL, because the browser blocks requests to other sites. Paste
what the URL returns instead: the page source of an HTML page, the JSON
response, the RSS feed or the `.ics` file. The source as configured in the
form runs against it, and the page shows the values read from each item, the
events and which of them the [filters](?page=sources#filters) keep. Nothing
is fetched or sent.

A source that an instance would not load has nothing to preview: a field the
core does not know, an unknown type or preset, a missing preset parameter, an
area or a credentials variable the core does not accept. The page then shows
the reason in place of the events.

The test mode does in the browser what the core does in Go, including Go's
regex syntax and time formats, and is checked against the core. It does not do
everything:

- it shows only the first date of a repeating iCalendar event (`RRULE`) and
  only the first day of an HTML, JSON or RSS event over several days;
- it neither checks nor applies opening hours;
- it reads the source in its own language only, not its
  [`translations`](?page=sources#events-in-further-languages);
- it makes none of the requests of [`steps` and `forEach`](?page=source-types#steps);
- it does not apply the [area](?page=sources#area);
- it does not cover `wcs` and `openlitfass` sources;
- it never uses credentials: for a source with a
  [credentials variable](?page=sources#sources-with-credentials), paste a
  sample you fetched yourself with the publisher's login.

## Colours and logo

The [theme page](https://config.openlitfass.org/?page=theme) writes
`site/css/theme.css` ([Theming](?page=theming)). The preview and the contrast
table follow every change.

- A field you leave empty keeps the default colour of openLitfass, shown in
  grey, and is not written.
- Your own rules in an existing `theme.css` stay as they are; the colours go
  into a marked block at its end.
- Write a colour as `#2F3E4E` or `rgb(47 62 78 / 0.5)`, or use the picker. A
  dark field without a value of its own follows the light one, unless
  openLitfass has a separate default for dark mode.
- The contrast table checks the pairs against WCAG 2.2, level AA: 4.5:1 for
  text and 3:1 for controls and symbols. A pair below that is hard to read for
  some visitors. You can keep it all the same.
- The colour of the browser's address bar and of the app icon is set
  separately, as `themeColor` in
  [instance.json](?page=configuration#instancejson).

## Pages

The [pages editor](https://config.openlitfass.org/?page=pages) writes pages of
your own in Markdown, such as the legal notice. Each page goes into the
instance directory twice:

- `site/<name>.html` is the page of the site, in the frame of the calendar's
  other pages: header, footer, the instance's styles, `js/settings.js` and, if
  the instance has one, `site/custom-script.js`. Link it as `<name>.html`.
- `site/<name>.md` next to it is the text, so you can edit the page there
  again. Like everything in `site/`, it is published with the site.

The preview next to the text uses the same renderer, so the page looks the
same, apart from the instance's colours. Keep both files in the instance's
repository.

When you load an instance, the config UI checks whether each HTML page still
matches its text. Only the content counts, not line breaks, indentation or the
order of attributes. If a page was edited by hand or made from another text,
the start page and the pages editor say so and show the first difference; if
only the frame differs (title, styles or scripts, for example from another
version of the config UI), they say that instead. The pages editor can write
the HTML anew. After loading, the HTML follows the text as you edit it.

## Imprint and privacy

The [imprint and privacy page](https://config.openlitfass.org/?page=legal)
asks who runs the instance and writes a German legal notice (*Impressum*) and
privacy policy (*Datenschutzerklärung*): `site/impressum.html` and
`site/datenschutz.html`, with their text in `site/impressum.md` and
`site/datenschutz.md`. openLitfass links them in the footer once `imprintUrl`
and `privacyUrl` in `instance.json` point to `impressum.html` and
`datenschutz.html`; *Add to the instance* sets both.

> **Templates, not legal advice.** They describe what openLitfass itself does:
> no cookies, settings kept in the browser, maps and event images loaded from
> other servers only on request. Check them, adapt them to your situation and
> add everything else your site does
> ([Legal pages](?page=theming#legal-pages)).

A person responsible for the content is only needed if the site publishes
journalistic or editorial content of its own, such as articles
(§ 18 Abs. 2 MStV). Leave those fields empty for a plain calendar.

## Docker Compose

The [Compose page](https://config.openlitfass.org/?page=compose) writes a
`compose.yaml`, an example `.env` and, instead of Compose, a single
`docker run` command for the
[openLitfass image](?page=setup#run-as-a-container). The container serves the
site and fetches the sources.

- A variable is only written when you set it on the page. It wins over the
  same setting in `instance.json`; leave a field empty or on *As in
  instance.json* to keep that ([Precedence](?page=configuration#precedence)).
- With a reverse proxy on the same host, publish the site on this computer
  only. `serve` speaks plain HTTP, so put HTTPS in front of it
  ([HTTPS](?page=setup#https-and-a-custom-domain)). With the Traefik labels,
  the site's port is not published at all.
- With secret files for the
  [credentials of sources](?page=sources#credentials-from-a-file), put each
  value into `secrets/<name>.txt` next to `compose.yaml`, readable by the user
  of the container, and keep that folder out of Git.
