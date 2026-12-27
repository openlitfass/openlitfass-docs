# Maps

Event and place pages show a map, and the places page an overview of all
places. Visitors move and zoom it with the mouse, two fingers, the buttons or the
keyboard. One finger on a touch screen, and the mouse wheel on its own, scroll
the page. No map library is involved.

A map follows two fingers and settles on the nearest zoom level, so a pinch of
less than about 1.4 times returns to the level it started on. Steps with the
buttons, the keys, a double-click or Ctrl and the wheel are animated briefly,
unless the visitor's system asks for reduced motion.

Out of the box the tiles come from the servers of OpenStreetMap, after a
click. An instance can also serve [its own tiles](#tiles-of-your-own): the map
then appears at once and visitors contact nobody else.

With an [index of addresses](#addresses-without-coordinates), events and places
appear on the map even if nobody has entered their coordinates.

## Settings

In `instance.json`:

```json
{
  "mapTiles": "tiles/{z}/{x}/{y}.webp",
  "mapArea": { "south": 51.12, "west": 10.40, "north": 51.20, "east": 10.50 },
  "mapMinZoom": 12,
  "mapMaxZoom": 17
}
```

| Field | Default | Meaning |
|---|---|---|
| `mapTiles` | the servers of OpenStreetMap | address of the tiles, with `{z}`, `{x}` and `{y}` once each: a path within the site without a leading slash, or an `https` address |
| `mapArea` | – | the area of the map in degrees; the map ends at its sides |
| `mapMinZoom` | `12` with `mapTiles`, else `0` | lowest zoom level, 0 to 20 |
| `mapMaxZoom` | `17` | highest zoom level, 0 to 20 |
| `mapBorder` | – | number of an OpenStreetMap relation whose [border](#border-of-a-place) the maps show |

`OL_MAP_TILES` and `-map-tiles` override `mapTiles`.

| Tiles from | Shown |
|---|---|
| the site itself (a path) | at once |
| another server | after a click; the note below the button names the server |

What a visitor has chosen in the [settings](?page=settings) wins in both cases.

A red line marks the edge of `mapArea` when the tiles are your own. On the two
lowest zoom levels it frames the area; closer up the map ends at it. A point
outside `mapArea` then gets no map, only the link for the route.
The map of all places leaves out places outside `mapArea`, whatever the tiles
come from, unless all of them are outside.

> **Note:** the tiles have to come from OpenStreetMap data: the map credits
> OpenStreetMap. A server that asks for another credit does not fit.

## Border of a place

With tiles of your own the maps can show the border of a place, such as the
district the site is about, as a dashed line.

1. Find the place on [openstreetmap.org](https://www.openstreetmap.org/) and
   take the number of its relation from the address of its page
   (`/relation/408308`).
2. Set `mapBorder` in `instance.json` to that number and push it.
3. Start *Actions → Render map → Run workflow*.

The workflow asks
[Nominatim](https://nominatim.org/) of OpenStreetMap once per run for the
outline, simplified to about 10 m, and stores it as `tiles/border.json` next to
the tiles. Visitors get it from the site; their browsers ask no other server.
An instance with an older copy of `render-map.yml` needs the current one.

Without the file, or with one of another relation, the maps show no border and
`build-site` warns. Without GitHub Actions, put a file of this form into
`site/tiles/`, with the points as longitude and latitude:

```json
{ "relation": 408308, "rings": [[[13.45, 52.55], [13.48, 52.55], [13.47, 52.57], [13.45, 52.55]]] }
```

The [theme](?page=theming) colours are `--color-map-border` and
`--color-map-border-halo`, the line below it, and on
[dark tiles](#dark-map) `--color-map-border-on-dark` and
`--color-map-border-halo-on-dark`.

## Tiles of your own

The workflow
[`render-map.yml`](https://github.com/schreibtischhelden/openlitfass/blob/main/example-instance/.github/workflows/render-map.yml)
renders the tiles of `mapArea` on GitHub Actions.

1. Copy `render-map.yml` from the example instance into `.github/workflows/`.
   In an older instance, also copy the step "Get the map tiles and the index of
   addresses" of `update-events.yml`, and add `site/tiles/` to `.gitignore`.
2. Set `mapArea` in `instance.json` and push it to the default branch. On
   [openstreetmap.org](https://www.openstreetmap.org/export), *Export* shows the
   four sides of the visible section.
3. Start *Actions → Render map → Run workflow*. It writes the tiles into the
   branch `tiles`.
4. Set `mapTiles` to `tiles/{z}/{x}/{y}.webp` and push. The next run of
   `update-events.yml` puts the tiles into the site.

The workflow runs once a month for newer map data; the schedule line is yours
to change. Run it by hand after a change of the area or the zoom levels. Each
run replaces the branch, so the repository does not collect old tiles.

### Dark map

`render-map.yml` renders two sets of tiles: a light one into `tiles/` and a
dark one into `tiles/dark/`. In dark mode the maps show the dark set and follow
a change of the colour scheme. No setting in `instance.json` is needed:
`build-site` uses the dark set when `tiles/dark/` is in the site. Without it,
dark mode shows the light map, slightly dimmed.

`MAP_STYLE_DARK` in the workflow chooses the style (default `colorful-dark`);
leave it empty to render no dark set. An instance with an older copy of
`render-map.yml` takes over the current one and runs it once.

The [theme](?page=theming) colours of the marks on dark tiles are
`--color-map-edge-on-dark`, `--color-map-border-on-dark`,
`--color-map-border-halo-on-dark` and `--color-map-point-outline-on-dark`.

### Size

Each zoom level has about four times as many tiles as the one before. For a
city district of 5 × 6 km:

| Zoom levels | Tiles | Size |
|---|---|---|
| 12 to 16 | 370 | 7 MB |
| 12 to 17 | 1,266 | 18 MB |

The lowest levels are rendered wider than the area, so that the map of all
places fills its frame on wide screens. The numbers are those of one set: the
[dark set](#dark-map) has as many tiles again and almost doubles the space.

House numbers are readable from level 17. The workflow stops above 20,000 tiles
(`MAX_TILES`, counted for one set), because an area of that size is more likely
a slip.

### Without GitHub Actions

`build-site` and `serve` copy everything in `site/` into the site, so
`site/tiles/` is all they need. With the branch `tiles` in your repository:

```sh
git fetch origin tiles
git archive FETCH_HEAD tiles | tar -x -C site
```

Tiles from any other renderer work, too, if they are 256 or 512 pixels wide and
follow the usual `{z}/{x}/{y}` scheme.

> **Important:** do not download tiles in bulk from `tile.openstreetmap.org`.
> Its [usage policy](https://operations.osmfoundation.org/policies/tiles/)
> forbids it.

## Addresses without coordinates

Many sources name an address but no coordinates. `fetch` can look them up in an
index of the house numbers and streets in the area. It asks no geocoder, and
the index is not part of the site.

1. In `render-map.yml`, set `EXTRACT_URL` to the smallest region of
   [Geofabrik](https://download.geofabrik.de) that contains the area, for example
   `https://download.geofabrik.de/europe/germany/berlin-latest.osm.pbf`.
2. Run the workflow. It adds `addresses.json` to the branch `tiles`, and
   `update-events.yml` hands it to `fetch` as `cache/addresses.json`.

`fetch` then looks up

- events without coordinates that are not at a [place](?page=places) with some;
- places without `lat` and `lon`. The result goes to
  `data/place-coordinates.json`; `places.json` stays as it is.

Coordinates from a source or from `places.json` always win.

### Which addresses are found

An address that does not match clearly gets no point rather than a wrong one.

| Address | Found |
|---|---|
| `Musterstraße 4, 12345 Musterstadt` | yes |
| `Community centre, room 2, Musterstr. 4, 12345 Musterstadt` | yes: one part has to start with the street, "Str." counts as "Straße" |
| `Musterstraße 4 c, 12345 Musterstadt` | yes, at number 4 if the map does not know 4c |
| `Musterstraße, 12345 Musterstadt` | the middle of the street, if it is at most 1 km long and exists once in the area |
| `Musterstraße 4, Musterstadt` | yes, if the area has this address only once |
| `Musterstraße 4, 54321 Anderswo` | no, if no address in the area has this postcode |
| `Musterstraße 99, 12345 Musterstadt` | no, if the map does not know number 99 |

Without a postcode, an address counts as one in the area. If it fits several
places there, it gets no point, and the log line `addresses match several places`
names it: add the postcode. An address in another town without a postcode can
land on a street of the same name in the area, so sources that reach beyond it
should name postcodes.

The log line `addresses looked up` says how many events and places got
coordinates and how many addresses of events found no match.

> **Note:** the [`area`](?page=sources#area) of a source uses these coordinates
> too. A source that dropped events for lack of coordinates can keep more of
> them once there is an index.

A missing or unreadable index never stops a run: it is logged, and the
addresses stay without coordinates.

### Making the index yourself

The workflow uses [osmium](https://osmcode.org/osmium-tool/) and the command
`address-index` of the image:

```sh
osmium extract --bbox 10.40,51.12,10.50,51.20 -o area.osm.pbf region.osm.pbf
osmium tags-filter -o addresses.osm.pbf area.osm.pbf nwr/addr:housenumber w/highway nwr/place=square
osmium export -f geojsonseq -x print_record_separator=false -o addresses.geojsonseq addresses.osm.pbf
docker run --rm -i -v "$PWD/cache:/out" ghcr.io/schreibtischhelden/openlitfass \
  openlitfass address-index -out /out/addresses.json < addresses.geojsonseq
```

## Licence

Tiles and index are made from OpenStreetMap data, which is under the
[Open Database License](https://www.openstreetmap.org/copyright). The maps show
the credit "© OpenStreetMap contributors" themselves. The branch `tiles` carries the notice
for anyone who copies its files.
