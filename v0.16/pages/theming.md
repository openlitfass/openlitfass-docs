# Theming

Every instance uses the same front end from the core. It gets its own look
from the files in its `site/` directory, which `build-site` lays over the
core's `web/` directory: a file in `site/` replaces the core file with the
same path, and any other file is added.

```
site/
  css/theme.css        colour tokens
  logo.svg             logo in the header and source of the favicon
  icon-192.png         optional: PWA and touch icon
  icon-512.png         optional: PWA icon
  impressum.html       legal notice (if imprintUrl points here)
  datenschutz.html     privacy policy (if privacyUrl points here)
  404.html             optional: your own page for unknown addresses
  custom-script.js     optional: your own script on every page
  …                    any other files: fonts, images, robots.txt
```

The site itself uses the directories `events/`, `weekend/`, `period/`,
`places/`, `saved/`, `about/`, `settings/` and `feeds/`, and one per further
[language](?page=languages), such as `de/`. Do not use these names in `site/`.

## Colours

`web/css/tokens.css` in the core defines all colours, sizes and layers as CSS
custom properties ("tokens"). The other style sheets use only these names, so
an instance changes its look by overriding them in `site/css/theme.css`:

```css
:root {
  --color-primary-50: #E3E7E8;
  --color-primary-200: #9EABAE;
  --color-primary-500: #17383D;
  --color-primary-700: #112A2E;
  --color-primary-900: #0A1B1E;
  --color-neutral-50: #F3ECDD;
  --color-accent-500: #B5502F;
}
```

The config UI's [theme page](https://config.openlitfass.org/?page=theme)
writes this file with a preview for light and dark mode and a contrast check.
It writes its colours into a marked block at the end and keeps the rest.

| Token | Used for |
|---|---|
| `--color-primary-50` … `-900` | header, buttons, active elements; the dark mode is built from the dark shades |
| `--color-neutral-0` … `-900` | page and card backgrounds, text |
| `--color-accent-500` | fills, such as chosen filters and the logo accent |
| `--color-success-*`, `--color-warning-*`, `--color-danger-*`, `--color-info-*` | running events (success), cancelled, sold out and the line around the map area (danger), warning, information; each with `-100`, `-500` and `-text-on-500` |
| `--bg-page`, `--bg-surface`, `--text-primary`, `--text-secondary`, `--border-color`, `--accent-primary`, `--accent-primary-text`, `--focus-ring`, `--focus-ring-text` | the light and dark theme, derived from the scales above |

Overriding the scales is usually enough; most theme tokens follow, a few are
fixed values in `tokens.css`. Up to 0.15 the state tokens were called
`erfolg`, `warnung` and `fehler`; the old names no longer work
([Upgrading to 0.16.0](?page=upgrading-0-16#3-own-pages-and-theme)).

### Colour roles

The style sheets use these roles, which by default follow the tokens above. A
theme can override them, too:

| Token | Used for |
|---|---|
| `--color-bg`, `--color-surface`, `--color-border` | page, cards, lines |
| `--color-text`, `--color-text-muted` | text |
| `--color-primary`, `--color-primary-mid`, `--color-primary-light`, `--color-primary-text` | header and brand; `-primary-text` is the brand colour on a surface |
| `--color-on-primary`, `--color-on-accent` | text on the header and on accent fills |
| `--color-accent`, `--color-accent-text` | accent fills; accent as text and icons (mixed from the accent, darker in light and lighter in dark mode) |
| `--color-surface-ended`, `--color-text-ended`, `--color-disabled` | ended events and disabled controls, in solid colours rather than opacity |
| `--color-danger-surface`, `--color-on-danger-surface` | cancellation notice |
| `--color-hover`, `--color-backdrop`, `--color-shadow`, `--color-shadow-strong` | hover, backdrop of sheets and dialogs, shadows |
| `--color-search-bg`, `--color-search-text`, `--color-search-hover` | search field and its suggestions |
| `--color-map-pin-outline` | outline of the map pin |
| `--color-map-edge`, `--color-map-border`, `--color-map-border-halo` | edge of the area of your own map tiles; border of a place and the line below it |
| `--color-map-edge-on-dark`, `--color-map-border-on-dark`, `--color-map-border-halo-on-dark`, `--color-map-point-outline-on-dark` | the same marks on [dark map tiles](?page=maps#dark-map), and the outline of the points of the overview map |

Choose an accent that differs clearly from the state colours, above all from
danger: a label in the accent must not read as "cancelled".

### Sizes and layers

| Tokens | Meaning |
|---|---|
| `--text-xs`, `-sm`, `-base`, `-lg`, `-xl`, `--leading-tight`, `-normal` | type sizes and line heights |
| `--space-1` … `--space-7` | spacing: 4, 8, 12, 16, 24, 32, 48 px |
| `--radius-s`, `-m`, `-pill` | corners |
| `--container`, `--container-narrow`, `--sidebar` | widths of the page, of text pages and of the filter sidebar |
| `--z-sticky`, `-header`, `-sheet`, `-dialog`, `-toast`, `-skip-link` | layer order |
| `--control-min` | minimum size of controls (44 px, 36 px with a mouse) |

### Contrast and forced colours

The default theme meets WCAG 2.2 AA (4.5:1 for text, 3:1 for components) in
both modes. Check your own colours with the theme page or a contrast checker.
In the forced colour modes of the operating system (for example Windows
contrast themes), focus, the active navigation item, chosen chips, suggestions
and the saved star use the system's selection colour, so they stay visible.

### Hand-written pages

A page of your own that should look like the calendar links the core's style
sheets in this order, the theme between them:

```html
<link rel="stylesheet" href="css/tokens.css">
<link rel="stylesheet" href="css/theme.css">
<link rel="stylesheet" href="css/style.css">
```

### Dark mode

Visitors can switch between light and dark mode; the choice is set as
`data-theme="dark"` or `data-theme="light"` on `<html>`. Rules for dark mode
in `theme.css` must therefore cover both the system setting and the switch:

```css
@media (prefers-color-scheme: dark) {
  :root:not([data-theme="light"]) { --bg-page: #0A1B1E; }
}
[data-theme="dark"] { --bg-page: #0A1B1E; }
```

With only the media query, the system setting would win even when a visitor
has chosen light mode.

## Logo

`site/logo.svg` replaces the core's logo in the header. It is **inlined**
into the page, so:

- use `stroke="currentColor"` or `fill="currentColor"` for the parts that
  should take the header's text colour;
- give accent parts the class `logo-mark__accent`; they are filled with
  `--color-accent-500`;
- keep a `viewBox` (for example `0 0 24 24`) and no fixed colours for the
  main shape;
- use presentation attributes (`fill="…"`, `stroke-width="2"`) rather than
  `style` attributes or a `<style>` element. A logo with inline styles is
  still shown as designed, but the pages then have to allow inline styles in
  their [Content Security Policy](?page=setup#security-headers), and the
  build logs a warning.

`build-site` derives `favicon.svg` from the logo: the logo in white on a
rounded square in `themeColor` from `instance.json`, with a fixed accent
colour.

## Icons

For an installable app and a sharp home-screen icon, add
`site/icon-192.png` and `site/icon-512.png` (square PNGs). They are linked
only if present; `build-site` writes `manifest.webmanifest` with `name`,
`shortName` and `themeColor` from `instance.json`.

## Fonts

The core uses the system font stack, so no font is downloaded. To use your
own font, put the font files into `site/` (for example `site/fonts/`) and
declare them in `theme.css` with `@font-face`. Host fonts yourself rather
than loading them from a third-party service, which would receive every
visitor's IP address.

## Custom script

If `site/custom-script.js` exists, every generated page loads it at the end
of `<head>` with `defer`: the pages of the app and, with static pages enabled,
the event, month and place pages. Without the file, no script tag is added.
The [embeddable list](?page=embed) (`embed.html`) never loads it, because
it runs on other websites.
It survives core updates, so it is the place for your own additions, for
example privacy-friendly visitor statistics such as a self-hosted Plausible
or Umami. The example instance contains this as a template,
`site/custom-script.example.js`; rename it to `custom-script.js` to use it.
The script can load the provider's script itself:

```js
const s = document.createElement("script");
s.defer = true;
s.src = "https://stats.musterstadt.example/js/script.js";
s.dataset.domain = "termine.musterstadt.example";
document.head.appendChild(s);
```

Keep in mind:

- The app switches views without loading a page: it changes the path
  (`/places/`) and the part after `#` (`#<event-id>`) with the History API. A
  statistics script counts the first page view; whether it also counts
  these switches depends on the provider and its mode for such apps.
- `/` leads on to `/events/`. The script does not run on `/`, and the page
  visitors come from there is the site itself, so link to `/events/` where you
  want to know the website that sent them.
- The service worker keeps neither `custom-script.js` nor scripts from
  other origins in its offline cache; offline, they are simply not loaded.
- The site's Content Security Policy
  ([Security headers](?page=setup#security-headers)) allows scripts and
  connections over `https:` as soon as `custom-script.js` exists, so the
  provider's script can load, and inline styles, for tools that add a
  `<style>` element. Style sheets from other hosts stay blocked. So do inline
  scripts and event handler attributes: add code to `custom-script.js`, not
  to the pages. If your hosting sends a stricter policy of its own, allow the
  script's origin there.
- Describe the tool in your privacy policy (see below), and add a consent
  banner if your tool requires one.

## Legal pages

The example instance contains templates for a legal notice
(`site/impressum.html`) and a privacy policy (`site/datenschutz.html`).
Adapt them and point `imprintUrl` and `privacyUrl` in `instance.json` to
them, or link existing pages with absolute URLs.

Such pages of your own may use `style` attributes and `<style>` elements:
`serve` allows inline styles for the HTML files from `site/`, and hosting
without security headers (GitHub Pages) applies no policy to them unless the
page sets one itself. Inline scripts are blocked where `serve` sends the
policy.

The privacy policy should mention:

- the host of the site and its server logs;
- the map tiles from `tile.openstreetmap.org`, which are loaded after a click
  on *Show map*, or at once if the visitor has chosen so in the
  settings, and receive the visitor's IP address; not needed with
  [tiles of your own](?page=maps#tiles-of-your-own);
- event images, if a source has them enabled, loaded from the organiser's
  server, which receives the visitor's IP address;
- that saved events and the visitor's [settings](?page=settings), such as the
  light/dark choice and a chosen language, are stored only in the browser;
- whatever `site/custom-script.js` loads, if you use it.

openLitfass itself sets no cookies and uses no tracking.

## Texts

The interface texts come from the core's catalogues, `web/locales/en.json` and
`web/locales/de.json`, in the [languages](?page=languages) of the site.
Instances cannot change single texts yet. The instance controls `name`,
`title`, `description` and `about` in
[instance.json](?page=configuration#instancejson).

A copy of the whole `web/` directory has to follow the core: it needs both
catalogues and the current templates.
