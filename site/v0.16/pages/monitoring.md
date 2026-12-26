# Monitoring

openLitfass reports the state of an instance in three places: the
`status` field of every source file, the `/healthz` endpoint and Prometheus
metrics at `/metrics`. The last two are provided by `serve`, that is, when
the instance runs as a container.

Anyone who can reach the site can also reach its port, so the public port
tells them only whether the site is up. Everything else (version, source
names, errors, metrics) is served on a second port that you switch on with
`OL_METRICS_ADDR` and do not publish:

| | Public port (`OL_LISTEN_ADDR`, 8080) | Metrics port (`OL_METRICS_ADDR`) |
|---|---|---|
| `/healthz` | `200` or `503`, `{"serving":true}` | `200` or `503`, full status |
| `/livez` | `200`, `{"alive":true}` | `404` |
| `/metrics` | `404` | Prometheus metrics |

Without `OL_METRICS_ADDR` the second port does not exist: there are no
metrics and no detailed status, only the log. `serve` says which case
applies in one log line at start.

## Switching endpoints off

Each of the three endpoints can be switched off, in `instance.json` or with
an `OL_` variable, which wins when both are set
([Precedence](?page=configuration#precedence)). All three are on by
default.

| `instance.json` | Variable | Switched off |
|---|---|---|
| `publicHealthz` | `OL_PUBLIC_HEALTHZ` | `/healthz` and `/livez` on the public port answer `404`, like any missing page |
| `metrics` | `OL_METRICS` | `/metrics` on the metrics port answers `404` |
| `detailedStatus` | `OL_DETAILED_STATUS` | `/healthz` on the metrics port answers `404` |

```json
{
  "publicHealthz": false,
  "detailedStatus": false
}
```

`metrics` and `detailedStatus` only matter when `OL_METRICS_ADDR` opens the
metrics port. With both off, `serve` does not open it at all. The address
itself is set only in the environment, since it belongs to the container
and its published ports, not to the instance.

Switching off `publicHealthz` hides the endpoint from visitors without
breaking the image's `HEALTHCHECK`, which asks the port of `OL_HEALTH_ADDR`
(see [Health endpoint](?page=monitoring#health-endpoint)). Checks from
outside the container that ask the public port, such as a reverse proxy or
an uptime monitor, need another target first: the metrics port, with
`detailedStatus` left on. If `OL_HEALTH_ADDR` is set to nothing as well,
no `/healthz` is left: `serve` still starts, but logs a warning, and the
`HEALTHCHECK` reports the container as unhealthy.

## Source status

Whether a source still works is written into its own file after every
attempt (`lastAttempt`, `lastSuccess`, `lastError`); see
[Health status](?page=sources#health-status). With the GitHub Actions
workflow, the status is committed together with the data, so the history of
a source is in Git:

```sh
git log -p -- sources/buehne.json
```

A quick overview of all sources that failed on their last attempt:

```sh
grep -l '"lastError"' sources/*.json
```

## Health endpoint

On the public port, `GET /healthz` answers what a health check needs and
nothing more:

```json
{"serving":true}
```

It answers `503 Service Unavailable` with `{"serving":false}` until the
first build is online, then `200`, and `503` again once shutdown starts
([Liveness and readiness](?page=monitoring#liveness-and-readiness)). A failing source does not make the
instance unhealthy.

From 0.16 on, `serve` opens its ports before the first build and builds in
the background: until the build is online, the site and `/healthz` answer
`503`, and `/livez` answers `200`. Up to 0.15, connections are refused until
the first build is done.

The first build usually takes seconds, but on slow storage (for example a
bind-mounted Windows folder) it can take several minutes. The image's
`HEALTHCHECK` therefore has a start period of 10 minutes: until the first
successful check, failures do not count and the container shows `starting`.

The site's port holds a limited number of connections
([Connection limit](?page=setup#connection-limit)), so a health check on
it waits with the visitors when the site is full. `OL_HEALTH_ADDR` opens
a third port that answers the same `/healthz`, nothing else, and is not
part of the limit. Unless `OL_HEALTH_ADDR` is set, `serve` opens it on
`127.0.0.1:8081`, reachable only from the same machine (in the image: from
inside the container), and the image's `HEALTHCHECK` asks there, so
`docker ps` shows whether the container is healthy however busy the site
is. Checks from outside the container (a reverse proxy, Kubernetes
probes, an uptime monitor) keep using the site's port, or the metrics
port where they can reach it. If `8081` is taken, which can happen with
host networking, set `OL_HEALTH_ADDR` to another `host:port`, or to
nothing: then the port is not opened and the `HEALTHCHECK` uses the
site's port. The same applies outside a container: several `serve`
processes on one host need different `OL_HEALTH_ADDR` values (or an empty
one), or the second one fails to start on the taken port.

The `HEALTHCHECK` reads the variables only, not the `-health-addr` or `-addr`
flags; with an empty `OL_HEALTH_ADDR` it asks port `8080`, whatever
`OL_LISTEN_ADDR` says. An address without a host (`:8081`) or on `0.0.0.0`
is asked on `127.0.0.1`.

### Liveness and readiness

`/healthz` is the readiness check: it answers `503` as soon as `serve`
starts to shut down (on `SIGTERM` or `SIGINT`), so a load balancer can stop
sending visitors ([Shutdown](?page=monitoring#shutdown)).

`GET /livez` is the liveness check: it answers `200` with
`{"alive":true}` as long as the process runs, before the first build and
during shutdown. It is served on the same ports as the minimal
`/healthz` (the site's port and the `OL_HEALTH_ADDR` port) and is removed
together with it by `publicHealthz` ([Switching endpoints
off](?page=monitoring#switching-endpoints-off)). Use it to decide whether
to restart a container, never `/healthz`: a restart would not make a
missing first build or a shutdown go away.

A Compose service restarts on its own and needs no probe for this. In
Kubernetes:

```yaml
livenessProbe:
  httpGet: {path: /livez, port: 8080}
readinessProbe:
  httpGet: {path: /healthz, port: 8080}
```

The image's `HEALTHCHECK` keeps asking `/healthz`. With a Compose
`healthcheck:` of your own, `/livez` is the one that never fails while the
process runs.

### Shutdown

From 0.15 on, `serve` stops in this order on `SIGTERM` or `SIGINT`:

1. `/healthz` answers `503`, `/livez` still `200`. A running fetch is
   cancelled and writes nothing, and no new one starts. From 0.16 on, a
   running build is cancelled, too: the unfinished build is never served and
   is removed by a later one.
2. For the **shutdown delay** the site keeps accepting and serving requests
   as before. The delay is `0` by default. From 0.16 on there is no delay
   while there is no build to serve yet.
3. The site's port closes and open requests finish, within 8 s.
4. The `OL_HEALTH_ADDR` port and the metrics port close, and the process
   ends. Until then they answer `503` on `/healthz`; the site's port does so
   only until step 3.

A second `SIGTERM` or `SIGINT` ends the process at once. Each step is logged
at `info` level.

The exit status is `0` after a signal, from 0.16 on also when it interrupted
a build or a fetch. It is `1` if open requests or background tasks do not end
within 8 s.

A load balancer needs a few health checks to notice the `503`. Without a
delay the site's port closes before that, and visitors sent there in the
meantime get an error. Set the delay with `shutdownDelaySeconds` in
`instance.json` (whole seconds), `OL_SHUTDOWN_DELAY` or `-shutdown-delay`
(durations such as `10s`), from 0 to 60 s.

Rule of thumb: probe interval times failure threshold, plus one or two
seconds. A check every 5 s that needs two failures gives 11 to 12 s.

| In front of `serve` | Typical delay |
|---|---|
| Traefik, HAProxy, nginx | 5 to 15 s |
| Kubernetes | 5 to 10 s |
| a single container, nothing to switch to | `0` |

The upper bound is the time the container runtime waits before it kills the
process: `docker stop` and Docker Compose wait
[10 s](https://docs.docker.com/reference/cli/docker/container/stop/) for Linux
containers by default, Kubernetes
[30 s](https://kubernetes.io/docs/concepts/workloads/pods/pod-lifecycle/).
The delay plus the time open requests need (up to 8 s) must stay below it;
otherwise raise `stop_grace_period` in Compose (or `docker stop --timeout`)
or `terminationGracePeriodSeconds` in Kubernetes:

```yaml
services:
  calendar:
    image: ghcr.io/schreibtischhelden/openlitfass:0.16
    stop_grace_period: 20s       # delay + up to 8 s for open requests
    environment:
      OL_SHUTDOWN_DELAY: 10s
```

The delay helps only if something checks `/healthz` and has another instance
to send visitors to. With
`publicHealthz` switched off and no health or metrics port reachable for the
load balancer, it sees no `503`.

On the metrics port, `GET /healthz` returns the full state of `serve` with
the same status codes:

```json
{
  "instance": "Musterstadt-Termine",
  "serving": true,
  "lastFetch": "2026-11-23T20:37:46Z",
  "lastFetchOk": true,
  "events": 412,
  "failedSources": ["kiezkalender"],
  "lastBuild": "2026-11-23T20:37:47Z",
  "nextFetch": "2026-11-24T02:37:46Z"
}
```

| Field | Meaning |
|---|---|
| `serving` | a build is online |
| `lastFetch`, `nextFetch` | time of the last and the next fetch run |
| `lastFetchOk` | the last fetch run succeeded |
| `lastError` | error of the last run, if any |
| `events` | number of published events |
| `failedSources` | sources whose last attempt failed |
| `lastBuild` | time of the last successful build |

```sh
curl http://127.0.0.1:9090/healthz
```

## Prometheus metrics

`/metrics` serves metrics in the Prometheus text format on the metrics port.
Set `OL_METRICS_ADDR` and publish that port only where Prometheus can reach
it, not to the internet:

```sh
docker run -d … -p 8080:8080 -p 127.0.0.1:9090:9090 -e OL_METRICS_ADDR=:9090 ghcr.io/schreibtischhelden/openlitfass:0.16
```

Without `OL_METRICS_ADDR` there are no metrics; `/metrics` on the main port
answers `404`.

### Migrating from 0.10 and earlier

Up to 0.10, `/metrics` was also served on the main port when
`OL_METRICS_ADDR` was not set, and `/healthz` there returned the full
status. Both showed the version and the names and errors of the sources to
every visitor. From 0.11 on:

- If Prometheus scrapes `/metrics` on the main port, set
  `OL_METRICS_ADDR=:9090`, publish that port for Prometheus only (for
  example `-p 127.0.0.1:9090:9090`) and change the scrape target to it.
- If a script or dashboard reads fields such as `failedSources` or
  `lastError` from `/healthz`, point it at `/healthz` on the metrics port.
- Health checks that only look at the status code of `/healthz`, including
  the image's `HEALTHCHECK`, keep working unchanged.

| Metric | Type | Meaning |
|---|---|---|
| `openlitfass_info{version,instance_name}` | gauge | always 1; carries the version and the instance name (up to 0.14 the label was `instance`, see [Label rename](?page=monitoring#label-rename)) |
| `openlitfass_up` | gauge | 1 = the site is being served |
| `openlitfass_fetch_interval_seconds` | gauge | configured fetch interval |
| `openlitfass_last_fetch_timestamp_seconds` | gauge | last fetch (Unix time) |
| `openlitfass_next_fetch_timestamp_seconds` | gauge | next fetch (Unix time) |
| `openlitfass_last_build_timestamp_seconds` | gauge | last build (Unix time) |
| `openlitfass_fetch_runs_total{result}` | counter | fetch runs: `ok`, `partial` (some sources failed), `failed`, `nothing`, `error` |
| `openlitfass_builds_total{result}` | counter | builds: `ok`, `failed` |
| `openlitfass_http_requests_total{code}` | counter | requests by status class (`2xx`, `4xx`, …) |
| `openlitfass_http_request_duration_seconds{code}` | histogram | request duration in seconds by status class; buckets `0.005` to `10` and `+Inf`, with `_bucket{le}`, `_sum` and `_count` |
| `openlitfass_http_connections` | gauge | connections open on the site's port |
| `openlitfass_http_connections_limit` | gauge | most connections held open at a time ([Connection limit](?page=setup#connection-limit)) |
| `openlitfass_http_idle_connections_closed_total` | counter | idle connections closed to make room for new ones |
| `openlitfass_http_connections_refused_total` | counter | connections turned away with a `503` because their client address already held `maxConnectionsPerClient` connections while the site's port was crowded |
| `openlitfass_fetch_duration_seconds` | gauge | duration of the last fetch run |
| `openlitfass_source_up{source}` | gauge | 1 = the source's last attempt succeeded |
| `openlitfass_source_last_success_timestamp_seconds{source}` | gauge | last success of the source |
| `openlitfass_source_fetch_duration_seconds{source}` | gauge | duration of the source's last fetch |
| `openlitfass_source_fetched_events{source}` | gauge | events from the source in the last run, before merging |
| `openlitfass_source_carried_events{source}` | gauge | events kept from the previous run because the source failed |
| `openlitfass_source_blocked{source,reason}` | gauge | 1 = a publisher signal stopped the source in the last run; `reason`: `robots` ([robots.txt](?page=sources#user-agent-and-robotstxt)), `tdm` (TDM reservation), `noindex` (noindex/noarchive) or `auth` (401/403 without credentials) ([other opt-out signals](?page=sources#other-opt-out-signals)), all with events removed, or `rate-limit` ([429 or 503 with Retry-After](?page=sources#request-throttling), events kept) |
| `openlitfass_source_http_cache_hits{source}` | gauge | responses of the source in the last run that the server confirmed unchanged (304) and that came from the [HTTP cache](?page=sources#http-cache) |
| `openlitfass_events` | gauge | published events |
| `openlitfass_events_cancelled` | gauge | published cancelled events |
| `openlitfass_events_merged` | gauge | events merged from several sources |
| `openlitfass_events_by_source{source}` | gauge | published events per source |
| `openlitfass_events_by_category{category}` | gauge | published events per category |
| `openlitfass_go_goroutines` | gauge | live goroutines |
| `openlitfass_go_heap_objects_bytes` | gauge | memory held by heap objects |
| `openlitfass_go_memory_total_bytes` | gauge | all memory mapped by the Go runtime |
| `openlitfass_go_gc_cycles_total` | counter | completed garbage collection cycles |
| `openlitfass_go_gc_pause_seconds_total` | counter | estimated CPU time spent in stop-the-world garbage collection pauses |

`openlitfass_source_up` and `openlitfass_source_last_success_timestamp_seconds`
are taken from the `status` fields at every scrape, so they are also correct
when a CI workflow does the fetching and `serve` only serves
(`OL_FETCH_INTERVAL=0`). The other per-source metrics and
`openlitfass_fetch_duration_seconds` exist only when `serve` fetches itself.

### Label rename

From 0.15 on, the label `instance` of `openlitfass_info` is called
`instance_name`. Prometheus already attaches its own `instance` label (the
scrape target) and renamed the exporter's label to `exported_instance`.
Queries, dashboards and alerts that use `openlitfass_info{instance=…}` or
`exported_instance` must use `instance_name` instead.

Example for the 95th percentile of the request duration:

```promql
histogram_quantile(0.95, sum by (le) (rate(openlitfass_http_request_duration_seconds_bucket[5m])))
```

### Scrape configuration

```yaml
scrape_configs:
  - job_name: openlitfass
    static_configs:
      - targets: ["calendar-host:9090"]
```

### Example alerts

```yaml
groups:
  - name: openlitfass
    rules:
      - alert: OpenLitfassSourceDown
        expr: time() - openlitfass_source_last_success_timestamp_seconds > 86400
        labels: { severity: warning }
        annotations: { summary: "Source {{ $labels.source }} has not succeeded for more than a day" }
      - alert: OpenLitfassNoFetch
        expr: time() - openlitfass_last_fetch_timestamp_seconds > 2 * openlitfass_fetch_interval_seconds and openlitfass_fetch_interval_seconds > 0
        labels: { severity: warning }
        annotations: { summary: "{{ $labels.instance }}: no fetch for two intervals" }
      - alert: OpenLitfassDown
        expr: openlitfass_up == 0
        for: 5m
        labels: { severity: critical }
```

## Logs

All commands log to standard error: every source with its number of events
or its error, skipped files, unknown categories, unresolved place
references, and a warning when a newer release is available
([Update check](?page=updating#update-check)). With Docker:

```sh
docker logs --since 6h my-calendar
```

With GitHub Actions, the log of each run is in the *Actions* tab.

### Format

Each line is one record: a time, a level, a fixed message and the data as
fields. The default format is `text`:

```text
time=2026-12-22T22:10:17.285Z level=INFO msg="source fetched" source=beispiel-ical events=82 cache_hits=0 duration=2.35s
time=2026-12-22T22:10:17.290Z level=ERROR msg="source failed" source=beispiel-rss duration=30s err="fetch https://kulturzentrum.example/events/feed: unexpected status 503 Service Unavailable"
```

With `json` (`OL_LOG_FORMAT=json`, `instance.json` `logFormat`, flag
`-log-format`) each line is a JSON object with the same fields, for log
systems such as Loki or Elasticsearch:

```json
{"time":"2026-12-22T22:10:17.285Z","level":"INFO","msg":"source fetched","source":"beispiel-ical","events":82,"cache_hits":0,"duration":2350000000}
```

In `json`, `duration` is in nanoseconds. Text from outside, such as the
error message of a publisher's server, is cut after 500 bytes, and its
control characters and line breaks are replaced with `�` (U+FFFD), so it
cannot forge log lines.

### Levels

| Level | Meaning |
|---|---|
| `error` | a failed source or run, a broken source or inbox file, a failed build, an instance in an outdated format ([Upgrading to 0.16.0](?page=upgrading-0-16#2-migrate-the-instance)) |
| `warn` | likely misconfiguration, or input that was ignored or cut: an `OL_` variable that differs from `instance.json`, dropped items, deprecated fields, a newer release |
| `info` | normal progress: the settings, each source with its events, the files written, the site built |
| `debug` | details, such as the number of static pages, place pages and sitemap entries |

`OL_LOG_LEVEL` (`instance.json` `logLevel`, flag `-log-level`) sets the
lowest level shown; the default is `info`. An invalid format or level stops
the command at start with exit code 2.

### Main fields

| Field | Meaning |
|---|---|
| `source` | name of the source |
| `file`, `dir` | file or directory in the instance |
| `url` | address of a request, without credentials |
| `err` | the error, cut after 500 bytes |
| `duration` | time a source took |
| `events`, `count` | number of events or items |
| `latest_client` | client address of the [connection limit](?page=setup#connection-limit), as `OL_LOG_CLIENT_IP` allows |
| `detail` | text of an `http server error` line, written by Go's HTTP server (a panic with its stack, a TLS handshake error); addresses in it follow `OL_LOG_CLIENT_IP` |
