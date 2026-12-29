# Releases

openLitfass is released in versions. A version is a Git tag; the tag, the
milestone, the GitHub release and the container image all carry the same
number.

```
GitHub Project "openLitfass roadmap"   (board + roadmap view, grouped by milestone)
  └─ issues ──► milestone v0.5.0 ──► git tag v0.5.0 ──► release.yml: GitHub release, milestone closed
                                                   └──► image.yml:   ghcr.io/…/openlitfass:0.5.0, :0.5, :latest
```

- Release notes: [GitHub releases](https://github.com/schreibtischhelden/openlitfass/releases)
- Roadmap: [openLitfass roadmap](https://github.com/orgs/schreibtischhelden/projects/5)

For operators, [Updating](?page=updating) explains the image tags and how to
move to a new version. The rest of this page describes how maintainers
release.

## Versions

[Semantic Versioning](https://semver.org/) with a `v` prefix on tags:
`v0.4.0`, `v1.0.0`.

- **Major:** an instance has to change something.
- **Minor:** new features that existing instances can ignore.
- **Patch:** fixes only.

Before `v1.0.0`, a minor version may also contain breaking changes; they are
listed under *Breaking changes*. Pre-releases use a suffix (`v0.5.0-rc.1`):
they get a GitHub release marked as pre-release, do not close the milestone
and do not move the `:0.5` image tag.

A published version is never replaced: the *Image* workflow stops before
building when the version tag exists already, so release a new patch version
instead. `latest` moves only to the highest release version.

## Roadmap

The GitHub Project *openLitfass roadmap* contains the issues of the core.

| Field | Values | Purpose |
|---|---|---|
| Status | `Ideas`, `Planned`, `In Progress`, `Done` | board columns |
| Milestone | `v0.5.0`, … | which release an item goes into |
| Labels | see below | release-note sections |

New issues start in `Ideas`; an idea becomes a plan with a milestone and the
status `Planned`. Closed issues move to `Done`. Issues of instance
repositories cannot be added (a project only accepts repositories of the same
owner); instance work is tracked in the instance.

## Labels

| Label | Release-note section |
|---|---|
| `breaking` | Breaking changes |
| `enhancement` | New features |
| `bug` | Fixes |
| `documentation` | Documentation |
| `skip-changelog` | left out |

Pull requests without a label end up under "Other changes".

## Release notes

The *Release* workflow assembles the notes from four parts:

1. **Highlights:** the message of the annotated tag, without its first line;
   a few hand-written points for users and operators.
2. **Roadmap items:** the closed issues of the milestone, with their labels.
3. **Pull requests:** GitHub's generated notes, sorted by label
   (`.github/release.yml`), with a full-changelog link.
4. **Commits:** every commit since the previous tag (without merge commits),
   collapsed.

A line naming the container image follows.

## Release candidates of 0.16

What came with which candidate; each one contains all earlier ones, and
v0.16.0 is the same code as rc.10. Test
images are `ghcr.io/schreibtischhelden/openlitfass:0.16.0-rc.<n>`.

### rc.10

- `durationStep` and `durationExtra` set how the duration of events without an
  end time is rounded and lengthened
  ([#535](https://github.com/schreibtischhelden/openlitfass/issues/535)).
- The app shows no line with the number of events above the list any more; with
  a filter or a search the sidebar names the number of matches. Static pages
  keep the line
  ([#534](https://github.com/schreibtischhelden/openlitfass/issues/534)).
- The gap below the strip of running events equals the gap between its entries.
- A `wcs` source with a `daysAhead` of more than 30 delivers its events again,
  and an answer without any event counts as a failure of the source
  ([#542](https://github.com/schreibtischhelden/openlitfass/issues/542)).
- **Breaking change:** no price information means "price unknown", not free
  ([#540](https://github.com/schreibtischhelden/openlitfass/issues/540));
  see [Migration](#price-default-in-016).

#### Price default in 0.16

Up to 0.15, and in the candidates up to rc.9, an event without a price was
shown as free. Now it shows no price and the filter for free entry leaves it
out. Where the events really are free, say so:

| Where | Before | Add |
|---|---|---|
| source without a `price` mapping, `infomax` preset | all events free | `"price": { "unknownIfMissing": false }` in `mapping` |
| source with `amountPath`, `advancePath` or `doorPath` | a missing value, or a text that is not a number, was free | `"unknownIfMissing": false` in `price` |
| inbox file without `price` | free | `"price": { "free": true }` |


### rc.9

- The search commands also filter the saved events and the places. `date:`
  replaces `period:` and knows `tomorrow`, `/events` takes `place:`, and the
  distances are 1, 3, 5 and 10 km.
- A place in `places.json` can have `features` (`free`, `family`, `ticket`,
  `registration`), which its events inherit.
- `/places date:` lists the places open then, by their opening hours, and
  counts those without.
- The *About* and *Settings* links below the list appear only where there is no
  bottom navigation
  ([#519](https://github.com/schreibtischhelden/openlitfass/issues/519)).
- The view of one day has no day heading: the date bar names the day
  ([#520](https://github.com/schreibtischhelden/openlitfass/issues/520)).
- Stepping to another day keeps the date bar as it is
  ([#521](https://github.com/schreibtischhelden/openlitfass/issues/521)).
- The strip of running events stays under the date bar while today is shown
  ([#522](https://github.com/schreibtischhelden/openlitfass/issues/522)).
- Events without an end time can have a duration: `defaultDuration` for the
  instance and per source, and the mapping field `duration`
  ([#532](https://github.com/schreibtischhelden/openlitfass/issues/532)).
- `showEstimatedEnd` shows the start plus that duration as an end time; off by
  default.
- A running event stands in the strip only while its card is off screen; the
  strip lies over the list
  ([#530](https://github.com/schreibtischhelden/openlitfass/issues/530)).
- The page no longer jumps when the date bar becomes one line.

### rc.8

- Maps have a dark set of tiles for dark mode. Operators with tiles of their
  own take over the current `render-map.yml` and run *Render map* once, which
  fills `tiles/dark/`; the template workflows changed.
- Maps zoom smoothly, with two fingers and in steps.
- Events that are still running stand in a strip where the list opens. It
  scrolls with the list and no longer sticks.
- A week in day columns shows every event of each day.
- On phones the date bar becomes one line while scrolling down.
- With static pages there is a page per day, week and weekend, so that
  visitors without JavaScript can move through the events as in the app.
- `daysAhead` can be set for the whole instance (`instance.json`,
  `OL_DAYS_AHEAD`, `-days-ahead`); a source may override it.

### rc.7

- The template workflow runs `fetch` without the update check
  (`OL_UPDATE_CHECK=false`): Dependabot proposes new images there.
- The Containerfile and the Dockerfiles are linted with hadolint.
- The map is rendered once a month.
- The folder of the default language (`/de/` on a German site) leads to its
  events in one hop and no longer follows the browser's language.

### rc.6

- Maps show at once when the tiles are the site's own.
- A red line marks the edge of the map area.
- With `mapBorder` the maps show the border of a place; run *Render map* with
  the current `render-map.yml`.
- Installed apps keep their identity also without `baseUrl`.
- Every further language has calendar feeds of its own, with the translated
  texts where events have them.
- `title` and `description` of an instance can be given per language.

### rc.5

- Every view has its own path with an English word in every language, such as
  `/events/` or `/de/events/`; the default language has no folder. The static
  pages moved from `termine/` and `orte/` to `events/` and `places/`, and the
  old addresses lead to the new ones.
- The embed has English parameters and the calendar feeds are in `feeds/`; the
  German parameters and the files in `kalender/` keep working.
- The static list of the next seven days is dropped: `/events/` has the first
  day with events prerendered.
- The overview map fills wide screens.
- Maps load on click by default, also with the site's own tiles.
- On touch screens two fingers move the map and one finger scrolls the page.
- Addresses without a postcode are looked up in the index of addresses; an
  address with several matches gets no point.

### rc.4

- The dates of a period sit in one box between the arrows of the date bar.
- The bundles, `data.js`, the style sheets and the start scripts carry a
  content hash in their file names, so a page only loads the files of its own
  build.
- Content in further languages: a source names under `translations` what
  differs per language, and `fetch` stores the translated texts in
  `data/translations.<language>.json`.
- The language of the content is set apart from the interface language:
  `language` in a source, then `contentLanguage` of the instance, then
  `language`.
- Maps without a third party: a workflow renders the map tiles of the instance
  area from an OpenStreetMap extract, and the maps can be moved and zoomed.
- Addresses without coordinates are resolved from an index of streets and house
  numbers written by the same workflow.
- Examples, fixtures and docs use one fictional scenario.

### rc.3

- The date bar offers Day, Weekend and Period; a period is chosen with two date
  fields, from and until, instead of a number of days.
- An instance can run under a path of a domain, such as
  `https://example.org/calendar/`: `baseUrl` with a path is enough.

### rc.2

- `build-site` bundles and minifies the front end with a source map; a first
  visit loads 3 scripts instead of 57. `-bundle=false` or `OL_BUNDLE=false`
  keeps the separate modules.

### rc.1

- The first candidate of 0.16.0, with everything in it that is not listed
  above. An instance without `schemaVersion` keeps running: the core migrates
  it in memory and logs an error until it is migrated with the config UI.

## Documentation versions

Each minor version has its own docs in a folder named after it, such as
`/v0.15/`. <https://docs.openlitfass.org> leads to the newest released
version. The docs have versions from 0.15 on; older releases have none. A version
in preparation is marked as such; it describes the release
candidates, and this page lists what came with each of them.
`site/versions.json` in
[openlitfass-docs](https://github.com/openlitfass/openlitfass-docs)
names the released and the prepared version.

- **Starting a minor or major version:** run `scripts/new-version.sh 0.17`.
  It copies the latest docs to `site/v0.17/` and marks that version as in
  preparation. Its docs are written there.
- **Release candidate:** add what is new since the previous one, from the tag
  message, to the list of release candidates in the folder of that version.
- **Release:** in `site/versions.json`, set `latest` to the version and
  `preparation` to `null`. Nothing is copied or renamed.
- **Patch release:** correct the folder of its minor version where needed.

The latest version, the one in preparation and the three newest older ones are
kept; delete older folders when a new one is started.

## Releasing a version

1. Check the milestone: closed issues belong to it; move open ones to the
   next milestone.
2. Make sure `main` is green. Both workflows require the tagged commit to be
   on `main` with every required check successful; they wait up to 30 minutes
   for checks that are still running.
3. Write the highlights into a file: the first line is the title, then a
   blank line and the bullet points.

   ```text
   openLitfass v0.5.0

   - Places show their opening hours.
   - Inbox: day lists in `holidays.json`.
   - Fixed: …
   ```

   Put paths and placeholders in backticks; GitHub drops text in angle
   brackets such as `<instance>` as an HTML tag. Do not start a line with
   `#`; Git removes such lines from the tag message.

4. Tag and push:

   ```sh
   git tag -s v0.5.0 -F notes.txt
   git push origin v0.5.0
   ```

5. The *Release* workflow creates the GitHub release and closes the
   milestone; the *Image* workflow publishes `:0.5.0`, `:0.5` and `:latest`.
6. Create the next milestone.

A tag without a matching milestone still gets a release, with a warning and
without roadmap items. A lightweight tag (without `-a` or `-s`) gives a
release without highlights.
