# Development

This page is for people who work on the core:
[schreibtischhelden/openlitfass](https://github.com/schreibtischhelden/openlitfass).

## Repository layout

```
openlitfass/
  backend/
    cmd/openlitfass/      entry point of the image: the three commands in one binary
    cmd/fetch/            entry point: fetch sources, write JSON
    cmd/build-site/       entry point: assemble the static site
    cmd/serve/            entry point: fetch, build and serve in a loop
    internal/commands/    the commands behind the entry points: flags, exit codes
    internal/settings/    flags, OL_ variables and instance.json resolved into one set of
                          settings; version of the build
    internal/app/         fetch run: sources, merge, write <instance>/data/
    internal/site/        site build: front end, theme, static pages, feeds, sitemap, embed
    internal/server/      HTTP server of serve: connection cap, timeouts, health, metrics
    internal/update/      daily check for a newer release (log only)
    internal/instance/    loads <instance>/instance.json, knows the paths
    internal/model/       event schema, instance time zone and clock (model.Clock)
    internal/config/      loads <instance>/sources/*.json, writes the status back
    internal/mapping/     dot paths and the field-mapping engine
    internal/htmlsel/     small CSS selector engine for html sources
    internal/addresses/   coordinates of a postal address from an index made of
                          OpenStreetMap data
    internal/i18n/        the text catalogues of web/locales/ for the Go side
    internal/langtag/     checks and compares language tags
    internal/httpfetch/   HTTP transport of all sources: User-Agent, robots.txt and other
                          opt-outs, per-host throttle, HTTP cache, private-address guard
    internal/sources/     Source interface, RSS/JSON/iCal/HTML/wcs fetchers, inbox,
                          timeouts, panic recovery, filters
    internal/categories/  category registry and icons
    internal/places/      places.json
    internal/openinghours/  opening_hours parser, hours table of the place pages
    internal/merge/       same event from several sources: dedupe, exact and fuzzy merge,
                          stable IDs, aliases
    internal/writer/      validation, sorting, JSON output
    internal/atomicfile/  crash-safe file writes
    internal/cli/         common command-line handling
    internal/days/        day patterns and holiday lists
    internal/ics/         iCalendar writer for the feeds
    internal/logging/     log setup (slog)
    internal/strictjson/  rejects unknown fields
    internal/textclean/   cleaning of foreign text and URLs
  web/                    front end: index.html, js/, css/, templates/, sw.js
    js/main.js            entry of the app (ES modules)
    js/lib/               logic without DOM access, unit tested
    js/ui/                controls
    js/views/             the views
    js/i18n.js            t(): the texts of the page language
    locales/              one catalogue of texts per language (en.json, de.json)
  e2e/                    browser tests (Playwright) and type check, the only place with npm
  types/                  shapes of the data the front end reads, for the type check
  example-instance/       template instance, also used by the CI smoke test
  pages/                  project website openlitfass.org
  scripts/check.sh        all checks, as run by CI
  Containerfile
```

The front end is plain JavaScript, HTML and CSS with no framework, no npm
and no build step for development (npm is used only by the browser tests and the type check,
from `e2e/`). The back end depends only on the Go standard library,
`golang.org/x/net`, `github.com/evanw/esbuild` (bundling in `build-site`) and
`github.com/temoto/robotstxt`. New dependencies need a good reason.

The site's Content Security Policy (`backend/internal/site/csp.go`) allows
no inline scripts: put scripts in `web/js/`, never in `<script>` blocks or
`on…` attributes of the pages or of HTML built in JavaScript. A test fails
when a generated page contains an inline `<script>` block.

It allows no inline styles either: use classes in the style sheets or set
values from a script (`element.style`), not `style` attributes or `<style>`
elements. A test checks the HTML and SVG files in `web/`.

## Running locally

With Go installed:

```sh
cd backend
go run ./cmd/fetch ../example-instance
go run ./cmd/build-site -web ../web ../example-instance      # → example-instance/public/
go run ./cmd/serve -web ../web -interval 0 ../example-instance   # → http://localhost:8080
```

Without Go, with Docker or Podman only (build context: repository root):

```sh
docker build -t openlitfass -f Containerfile .
docker run --rm -v "$PWD/example-instance:/instance" -p 8080:8080 -e OL_FETCH_INTERVAL=0 openlitfass
```

`fetch` changes the instance directory (status fields, deleted inbox
files). Check `git status` of the instance before committing, and leave such
changes out unless they are wanted. Against the example instance, `fetch`
writes nothing, because it has only templates.

To try changes against a real instance, mount it instead of
`example-instance`, for example a clone of
[weissens.ee](https://github.com/weissensee/weissens.ee).

`build-site` and `serve` [bundle the scripts](?page=architecture#the-front-end).
While working on the front end, add `-bundle=false`: the pages then load the
modules one by one, as they are in `web/js/`. The browser tests run against
the bundles.

> **Note:** after changing front-end files, the service worker may keep
> serving the old scripts. Unregister it and clear the site data in the
> browser's developer tools, then reload.

## Checks before pushing

`scripts/check.sh` runs the checks of CI in Docker (no local Go or Node
needed). The default run leaves out some that CI requires (`workflows`,
`image` and `e2e`; CodeQL runs only on GitHub). It works from any directory, in
Git Bash on Windows as well.

```sh
scripts/check.sh              # everything, in this order:
scripts/check.sh fmt          # gofmt
scripts/check.sh vet          # go vet
scripts/check.sh lint         # golangci-lint, configured in .golangci.yml
scripts/check.sh tidy         # go mod tidy -diff
scripts/check.sh verify       # go mod verify
scripts/check.sh test         # go test -race -shuffle=on, prints the coverage total
scripts/check.sh lint-js      # Biome linter on web/js and web/sw.js, configured in biome.json
scripts/check.sh types        # type check of web/js and web/sw.js, see Front-end type check
scripts/check.sh js           # front-end unit tests, node --test
scripts/check.sh smoke        # build-site against example-instance/
scripts/check.sh vuln         # govulncheck

scripts/check.sh workflows    # actionlint and zizmor on all workflows
scripts/check.sh containerfiles  # hadolint and the Docker build checks
scripts/check.sh image        # build the image, Trivy scan of it and of the Containerfile
scripts/check.sh pushed       # Trivy scan of a pushed image, amd64 and arm64 (CHECK_IMAGE)
scripts/check.sh fuzz         # every fuzz target for 30 seconds, see Fuzzing
scripts/check.sh e2e          # browser tests, see Browser tests
scripts/check.sh bench        # benchmarks against BENCH_BASE, see Benchmarks
```

`workflows`, `image`, `pushed`, `fuzz`, `bench` and `e2e` are not part of the
default run.
`pushed` scans the image named in `CHECK_IMAGE`, for example
`CHECK_IMAGE=ghcr.io/schreibtischhelden/openlitfass:edge scripts/check.sh pushed`. The Go version
comes from the image `golang` in `scripts/check-tools/Dockerfile` (it must match `backend/go.mod`); govulncheck is pinned at the
top of the script, the tool images (golang, golangci-lint, actionlint, zizmor, Trivy, Node, Biome,
Playwright) are pinned by version and digest in `scripts/check-tools/Dockerfile`, which Dependabot updates. Coverage is shown, not enforced.

`.golangci.yml` enables, besides the standard linters, `gosec`, `bodyclose`,
`noctx`, `errorlint`, `revive`, `unconvert`, `gocritic`, `perfsprint`,
`prealloc`, `funlen`, `gocognit` and `nestif` (size and complexity limits), and
checks formatting with `gofmt` and `goimports`. An intentional finding is silenced on its line with
`//nolint:<linter> // <reason>`; the reason is required.

Run the fast checks before every push:

```sh
printf '#!/bin/sh\nexec scripts/check.sh fmt vet lint test\n' > .git/hooks/pre-push
chmod +x .git/hooks/pre-push
```

### Parallel runs and clean-up

Several checkouts, for example git worktrees, can run the checks at the same
time. Images and containers carry an id of the checkout, a checksum of its
path, which `CHECK_ID` overrides: `openlitfass:e2e-<id>`,
`openlitfass:check-<id>` and `ol-e2e-site-<id>-<pid>`. npm modules go into
anonymous volumes. Only caches are shared, in the volumes `ol-gocache`,
`ol-gomod`, `ol-lintcache` and `ol-trivycache`.

```sh
scripts/check.sh clean                                # images and containers of this checkout
docker images --filter label=openlitfass.checkout     # images of all checkouts, with their names
docker ps -a --filter label=openlitfass.checkout      # containers of all checkouts
```

Run `clean` before removing a worktree. Earlier versions of the script used
fixed names; what they left behind can be removed once no checkout runs an
old version:

```sh
docker image rm openlitfass:e2e openlitfass:check
docker volume rm ol-e2e-modules ol-types-modules
```

## Tests

Go tests live next to the code (`*_test.go`); fixtures such as a real `.ics`
export or a saved HTML page go into `testdata/`. Write tests in the
arrange, act, assert pattern and cover new behaviour, including the error
paths.

### Front-end tests

Pure functions of the front end, without DOM access, live in `web/js/lib/`
(for example `distance.js` for the [nearby filter](?page=usage#nearby)) and
have unit tests next to them in `<name>.test.js`. They run with Node's built-in test runner, with no npm
packages and no `package.json`:

```sh
scripts/check.sh js                    # in Docker, as CI runs it
node --test "web/js/**/*.test.js"      # with Node 22 or later installed
```

The scripts are ES modules, so the tests import them directly.
`build-site` leaves `*.test.js` out of the published site. A test left on
`only` fails the run (`--test-forbid-only`). The
[browser tests](#browser-tests) cover the main paths through the page; check
the rest (for example swiping, maps, the geolocation prompt) in the browser
against the dev server.

### Browser tests

`scripts/check.sh e2e` runs the [Playwright](https://playwright.dev/) tests in
`e2e/` on Chromium, Firefox and WebKit. Only Docker is needed:

1. `e2e/prepare-instance.js` copies `example-instance/` to `e2e/.instance/`
   and moves the event dates so that there are events today. The browser
   clock of the tests is fixed on that day.
2. The image is built and serves this copy, with static pages and the embed
   page.
3. The tests run in the Playwright image, in the network of the server, so
   that the site is on `localhost`, which the service worker needs. `npm ci`
   runs in that container; its packages go into an anonymous volume that is
   removed with the container.

```sh
scripts/check.sh e2e
E2E_LANGUAGES=en scripts/check.sh e2e
E2E_ARGS="--project=firefox list.spec.js" scripts/check.sh e2e
```

After a failure, `e2e/test-results/` holds the context of each failed test.
The workflow `e2e.yml` also keeps an HTML report and the traces of retried
tests.

The suite runs once per interface language (`E2E_LANGUAGES`, default `de en`),
with the other one as a further language. Specs take texts from the catalogue
(`t()` in `e2e/fixtures.js`) and never hard-code them.

The specs locate elements by role, accessible name and visible text, and
never depend on internals of the scripts. A known bug is marked with
`test.fail` and its issue. `axe.spec.js` checks the views in both colour
schemes against the WCAG 2.0 to 2.2 rules of level A and AA with
[axe](https://github.com/dequelabs/axe-core), in Chromium and in the German run
only. A new version of `@playwright/test` needs the
Playwright image of the same version in `scripts/check-tools/Dockerfile`.
WebKit is Playwright's Linux build, not Safari.

### Front-end lint

`scripts/check.sh lint-js` runs [Biome](https://biomejs.dev/) from its
official container image, without npm. It checks `web/js/` and `web/sw.js`
with the recommended rules; a warning or an error fails the run. The
formatter is off.

In addition, `biome.json` makes `noVar` and `noImportCycles` errors and turns
off `useMathMinMax` and `useTemplate`.
`web/js/theme-init.js` is minified by hand and not linted.

### Front-end type check

`scripts/check.sh types` type-checks `web/js/` and `web/sw.js` from their
JSDoc comments with [TypeScript](https://www.typescriptlang.org/), in `strict`
mode. TypeScript only checks: there is no TypeScript source and nothing is
compiled. It is installed with `npm ci` from `e2e/package-lock.json` in the
Node image; its packages stay in the volume `ol-types-modules`.

- `tsconfig.web.json` covers the scripts of the pages, `tsconfig.sw.json` the
  service worker, which has other globals. Both extend `tsconfig.base.json`;
  `tsconfig.json` points editors to them. They are in the repository root,
  because files in `web/` are published with every site.
- Unit tests (`*.test.js`) are not type-checked.
- `types/` declares the data the front end reads (events, places, categories,
  `data/site.json`) and its state. Keep it in step with the Go side.
- Where the checker cannot know a type, say it with a JSDoc cast:
  `/** @type {HTMLElement} */ (element)`. Where a finding cannot be fixed
  yet, use `// @ts-expect-error` with a reason.

### Browser support

The front end targets features that are
[Baseline Widely available](https://web.dev/baseline). Check a new feature at
[webstatus.dev](https://webstatus.dev/) before using it. Two newer features
that the style sheets in `web/css/` use (status as of 2026-12-23):

| Feature | Baseline status |
|---|---|
| [`:has()`](https://webstatus.dev/features/has) | Widely available since 2026-06-19 |
| [`color-mix()`](https://webstatus.dev/features/color-mix) | Widely available since 2025-11-09 |

### Verified against real sources

Beyond the automated checks, the source types have been verified against
real data:

- `json`: a WordPress site with "The Events Calendar" (four pages, 192 events
  in 30 days), with pagination, a template address, `categoryMap` and HTML
  cleaning.
- `ical`: an Events Manager export; a test fixture in this format, with
  made-up content, plus tests for time zones, all-day events, `RRULE`, `EXDATE`
  and `RECURRENCE-ID`.
- `wcs`: a "Weekly Class Schedule" calendar, 95 events, with status field and
  `sources.json`; an inbox event included in the same run.
- `rss`: a source of weissens.ee.
- `html`: a fixture modelled on a Joomla JEvents list: selector engine,
  German month names, all-day events, cancellation markers in titles.
- `build-site` against the example instance and weissens.ee: complete site
  including manifest, `site.json` and stamped service worker.

## Fuzzing

The parsers that read untrusted input from the web have native Go fuzz
tests (in `internal/htmlsel`, `internal/mapping`, `internal/sources`,
`internal/httpfetch`, `internal/textclean` and `internal/openinghours`): selectors and matching, text cleaning, regexes and
time layouts of the field mapping, iCalendar files, HTML pages, the collect
rules and URL templates of steps, inbox files, the WCS fields, RSS feeds,
the opt-out signals (`tdmrep.json`, the HTML head), `robots.txt` and opening
hours. They look
for panics, hangs and broken invariants, such as an iCalendar event outside
the fetch window.

Every `go test` replays the seed inputs and the failing inputs kept in
`testdata/fuzz/`, so CI checks them on every push. To search for new
inputs:

```sh
scripts/check.sh fuzz                                   # every target, 30 seconds each
FUZZ_TIME=10m FUZZ_TARGET=FuzzParseICal scripts/check.sh fuzz
```

A failing input is written to `testdata/fuzz/<target>/` next to the package.
Fix the bug and commit that file with the fix: it then guards against the
regression. `security.yml` fuzzes every target for 2 minutes once a week
and keeps failing inputs as a workflow artifact.

## Benchmarks

Benchmarks cover the expensive paths: HTML extraction, iCalendar parsing of
a real export and of recurring series, and building a site with 500 events.

```sh
scripts/check.sh bench                         # against origin/main
BENCH_BASE=v0.4.0 scripts/check.sh bench       # against any ref
BENCH_COUNT=20 BENCH_THRESHOLD=10 scripts/check.sh bench
```

It runs every benchmark several times on the base and the working tree,
prints the `benchstat` comparison and warns about time regressions above the
threshold (default 15 %). It never fails; timings on shared machines vary.
Results stay in `.bench/`. On a pull request, the label `benchmark` runs the
same comparison in CI.

## A source with custom Go code

For formats that no source type covers (login forms, POST requests, other
kinds of authentication than HTTP Basic or Bearer):

1. Copy `internal/sources/example.go` as a template.
2. Implement the `Source` interface: `Name()` and
   `Fetch(ctx) ([]model.Event, error)`.
3. Register it at the end of `All()` in `internal/sources/source.go` with
   `append(all, harden(withCommonFilters(src, cfg, clk, l), l))`, so it gets the
   same timeout, panic recovery and filters as the built-in types (status
   tracking applies to source files only).
4. Take the `model.Clock` that `All()` passes in: its `Now` instead of
   `time.Now`, its `LocalParts(t)` for times. Always set `Price` explicitly:
   the zero value would show as "null €".

Prefer extending a generic type (a new mapping option, a selector feature)
over a source for a single website: the core contains no location-specific
code.

## Continuous integration

| Workflow | Runs | Does |
|---|---|---|
| `ci.yml` | every push and pull request | `scripts/check.sh`, the type check in a job of its own |
| `security.yml` | all pull requests; weekly; by hand | actionlint, zizmor, Trivy; weekly also govulncheck and fuzzing |
| `codeql.yml` | pushes to `main`, pull requests, weekly | CodeQL for Go, JavaScript and workflows |
| `scorecard.yml` | weekly | OpenSSF Scorecard |
| `e2e.yml` | pushes to `main` and all pull requests | `scripts/check.sh e2e` |
| `bench.yml` | pull requests with the label `benchmark` | benchmark comparison |
| `image.yml` | pushes to `main` that change code; `v*` tags | Trivy gate, multi-arch image with SBOM and attestation to ghcr.io, Trivy scan of the pushed image |
| `release.yml` | `v*` tags | GitHub release ([Releases](?page=releases)) |
| `pages.yml` | pushes to `main` that change `pages/` | project website |
| `baseline.yml` | pushes to `main`, pull requests | checks the repository's baseline files |

- Every workflow grants the `GITHUB_TOKEN` only `contents: read`; write
  permissions are set on the single job that needs them.
- Every action is pinned to a commit SHA with its version as a comment.
  Dependabot proposes updates weekly for Go modules, base images, actions
  and the npm packages of `e2e/`, after a seven-day cooldown.

### Container image

`image.yml` builds `linux/amd64` and `linux/arm64` and pushes to
`ghcr.io/schreibtischhelden/openlitfass`:

| Tag | When |
|---|---|
| `main`, `edge` | every build of `main` (same image), unreleased |
| `sha-<short>` | every build |
| `1.2.3`, `1.2`, `latest` | Git tag `v1.2.3` |

The version, commit, commit time and build time shown by `-version` come in as
build arguments (`VERSION`, `COMMIT`, `COMMIT_TIME`, `BUILD_TIME`), filled by
`image.yml`; a local `docker build` without them shows `dev` and `unknown`.
The Go stage cross-compiles on the build machine's architecture, which is
much faster than emulation. The runtime image is Alpine without `git` or
`nodejs`, runs as `65532:65532` and has a `HEALTHCHECK`. Both base images
are pinned by digest, and Dependabot updates them. The Go stage comes from
the layer cache; the runtime stage is always built fresh, so every push gets
current Alpine packages.

Before the push, a Trivy gate scans a local build; fixable CRITICAL or HIGH
vulnerabilities stop the push. BuildKit adds an SPDX SBOM and provenance
(`mode=max`) for each platform to the image index, and
`actions/attest-build-provenance` signs a build-provenance attestation for
the pushed digest and stores it with the repository and in the registry.
The job holds `id-token: write` and `attestations: write` for that, besides
`packages: write`. Last, `scripts/check.sh pushed` scans the pushed image by
digest for both platforms. How to check an image:
[Verifying an image](?page=updating#verifying-an-image).

## Contributing

1. Open an issue first, or comment on an existing one.
2. Branch from `main` (`feat/…`, `fix/…`, `docs/…`).
3. Commit messages and pull-request titles follow
   [Conventional Commits](https://www.conventionalcommits.org/):
   `type(scope): description`, for example
   `fix(web): keep the date bar on today after midnight`. Common scopes:
   `sources`, `inbox`, `places`, `categories`, `config`, `backend`, `web`,
   `pages`, `image`, `example`, `ci`, `deps`.
4. Run `scripts/check.sh`.
5. Open a pull request with `Closes #<issue>` and a label (`bug`,
   `enhancement`, `documentation`, `breaking`); the label decides the section
   in the release notes.

Documentation, comments, commits and issues are written in British English. So
are the interface texts of the base language (`en`), translated into German; a
new text needs both catalogues, and tests fail on missing or unused keys.

## The project website

`pages/` contains the website [openlitfass.org](https://openlitfass.org), a
single static page. `pages.yml` copies it (plus `web/logo.svg`) into the
branch `pages` on every push to `main` that changes it; GitHub Pages serves
that branch with the custom domain from `PAGES_DOMAIN`. DNS works as
described in [Publishing on GitHub Pages](?page=github-pages#2-dns).

## This documentation

The documentation lives in
[openlitfass/openlitfass-docs](https://github.com/openlitfass/openlitfass-docs):
Markdown files in `site/`, rendered in the browser by
[markdown-pages.js](https://github.com/schreibtischhelden/markdown-pages.js).
`package.json` pins the markdown-pages.js release, which Dependabot raises. On
every push to `main`, and once a day, a workflow builds that release (the
script and the libraries in `assets/vendor/`) with `site/` and publishes the
result to the branch `pages`. The site loads
nothing from other hosts.

- Every minor version has a folder of its own
  ([Documentation versions](?page=releases#documentation-versions)). A page is
  `site/v<X.Y>/pages/<name>.md`, reachable as `?page=<name>`; the navigation is
  `site/v<X.Y>/header.md`. Links between pages use `?page=<name>#<heading-id>`.
- The rendered HTML is sanitised (DOMPurify) and the page has a Content
  Security Policy: `<script>`, `<style>`, `<iframe>` and inline event
  handlers in Markdown are removed. Behaviour belongs in
  `assets/docs.js` of the version folder, styles in its `assets/docs.css`.
- `scripts/preview.sh` builds the same site locally and serves it at
  <http://localhost:8000> (Docker).
- Update the documentation in the same pull request cycle as the feature:
  open a pull request in openlitfass-docs alongside the one in the core.
