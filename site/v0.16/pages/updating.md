# Updating

An instance contains no code, so updating openLitfass means using a newer
container image. The instance directory stays as it is, unless the release
notes say otherwise.

## Choosing an image tag

The image tag decides how closely an instance follows the core:

| Tag | Gets | For |
|---|---|---|
| `:latest` | the newest release (never a pre-release) | trying releases without choosing a version |
| `:0.16` | every patch release of 0.16 | servers that pull by themselves |
| `:0.16.0` | exactly this release | fully reproducible runs |
| `:edge`, `:main` | every commit on `main` that changes the image (same image), unreleased | trying new features early |
| `:sha-<commit>` | exactly one build of `main` (not every commit has one) | pinning an unreleased state |

A tag can be moved to another image; a digest (`@sha256:…`) cannot. The
template's GitHub Actions workflow therefore pins both, in
`.github/openlitfass/Dockerfile` (recommended):

```dockerfile
FROM ghcr.io/schreibtischhelden/openlitfass:0.16.0@sha256:…
```

The workflow reads the image from this line; nothing is built. Dependabot
(`.github/dependabot.yml`, ecosystem `docker`) checks it weekly and opens a
pull request with the new version and digest, 7 days after a release
(cooldown: a compromised release is usually found and pulled by then). Without
Dependabot, look up the digest with
`docker buildx imagetools inspect ghcr.io/schreibtischhelden/openlitfass:0.16.0`.

For a container on your own server, set the tag in the `docker run` command
or Compose file.

## Verifying an image

Every image pushed from `main` or a version tag comes with a signed
build-provenance attestation: a statement, signed through Sigstore with the
identity of the GitHub Actions run, that this repository's `image.yml`
workflow built exactly this image from a given commit. To check an image
before you use it, run the [GitHub CLI](https://cli.github.com/):

```sh
gh attestation verify oci://ghcr.io/schreibtischhelden/openlitfass:0.16 \
  -R schreibtischhelden/openlitfass
```

The command looks up the image's digest, fetches the attestation and checks
its signature, the repository and the workflow. It ends with a success
message and lists the commit and workflow that built the image; it fails if
the image was not built by this repository. Add `--format json` for the full
statement, for example to read the commit (`sourceRepositoryDigest`).

To make sure a pinned image is the one you checked, pin it by digest, for
example `ghcr.io/schreibtischhelden/openlitfass@sha256:…`; the digest is
printed by `docker pull`.

The image index also carries an SPDX software bill of materials (SBOM) and
BuildKit provenance for each platform. Read them with Docker Buildx:

```sh
docker buildx imagetools inspect ghcr.io/schreibtischhelden/openlitfass:0.16 \
  --format '{{ json .SBOM }}'
docker buildx imagetools inspect ghcr.io/schreibtischhelden/openlitfass:0.16 \
  --format '{{ json .Provenance }}'
```

Images built before 0.13.0 have no attestation and no SBOM. Every pushed
image is also scanned with Trivy for both platforms; the result is in the
run of the [Image workflow](https://github.com/schreibtischhelden/openlitfass/actions/workflows/image.yml).

## Updating to a new release

1. Read the release notes of every version between yours and the new one:
   [releases](https://github.com/schreibtischhelden/openlitfass/releases).
   Changes that require action in an instance are listed under *Breaking
   changes*.
2. Make those changes in the instance, if any.
3. GitHub Actions: merge the Dependabot pull request, or change the `FROM`
   line in `.github/openlitfass/Dockerfile` (version and digest) yourself.
   Container: change the image tag, for example from `:0.15` to `:0.16`.
4. GitHub Actions: the next run uses the new image; the push of the
   `Dockerfile` starts one. Container: pull and restart:

   ```sh
   docker pull ghcr.io/schreibtischhelden/openlitfass:0.16
   docker stop my-calendar && docker rm my-calendar
   docker run -d --name my-calendar … ghcr.io/schreibtischhelden/openlitfass:0.16
   ```

   With Compose: `docker compose pull && docker compose up -d`.
5. Check `data/events.json`, the source status and the site.

The version in use is reported by `fetch`, `build-site` and `serve` with `-version`, by the metric `openlitfass_info{version}` and
in the first log line of `serve`, which also shows the commit, commit time and build time.

## Upgrade notes

### 0.16.0

An instance that has not been migrated still runs, migrated in memory, but
every run logs an error until its files are migrated. The addresses of the
views and static pages change, too. Follow
[Upgrading to 0.16.0](?page=upgrading-0-16).

### 0.15.0

- A field openLitfass does not know is now an error in the configuration
  files ([Unknown fields](?page=configuration#unknown-fields-are-errors)).
- An invalid setting (a flag, an `OL_` variable or a value in
  `instance.json`) now stops `fetch`, `build-site` and `serve` at start with
  exit code 2 instead of being replaced by the default
  ([Environment variables](?page=configuration#environment-variables)). Run
  `fetch` once against a copy of the instance and read the log before the
  update reaches a scheduled run or a `serve` container.
- Each command takes at most one argument, `INSTANCE_DIR`, with the options
  before it; a further argument ends it with exit code 2
  ([Commands](?page=configuration#commands)).
- Inbox events change their ID once: it now comes from the file name
  ([A single event](?page=inbox#a-single-event)). The old ID of an upcoming
  event is kept as an alias, so shared links, saved events and static pages
  still lead to it, provided the previous `data/events.json` is there. The
  old address of a single event's `.ics` file is not kept and returns 404;
  the UIDs in the calendar feeds do not change.
- The label `instance` of `openlitfass_info` is now `instance_name`
  ([Label rename](?page=monitoring#label-rename)).
- `serve` opens a health listener on `127.0.0.1:8081` unless
  `OL_HEALTH_ADDR` is set; several processes on one host need different
  values, or an empty one.
- GitHub Actions: an instance created from an older template has to change
  `.github/workflows/update-events.yml` itself
  ([Workflow of older instances](#workflow-of-older-instances)).

#### Workflow of older instances

Instances copied from the template keep their own workflow file, so three
changes to the template do not reach them. Without the first, a push that
changes only `places.json` takes effect with the next scheduled run; without
the second, a scheduled run and a push run can overlap; without the third, a
run that waited for another one fails to push its data. Add the path to the
list under `on.push.paths`:

```yaml
      - 'places.json'
```

and, at the top level of the file (for example below `permissions`):

```yaml
concurrency:
  group: update-events
  cancel-in-progress: false
```

For the third change, let the job run on the default branch only and check out
the head of the branch instead of the commit that triggered the run. Add `if`
to the job `update`, and `ref` to its checkout step:

```yaml
    if: github.event_name == 'schedule' || github.ref == format('refs/heads/{0}', github.event.repository.default_branch)
```

```yaml
        with:
          ref: ${{ github.ref }}
          persist-credentials: false
```

In the step "Commit and push if changed", replace the lines from
`if git diff --cached --quiet; then` to the closing `fi` with:

```sh
if git diff --cached --quiet; then
  echo "no data changes"
  exit 0
fi
git commit -m "chore(data): update events data"
url="https://x-access-token:${TOKEN}@${GITHUB_SERVER_URL#https://}/${GITHUB_REPOSITORY}.git"
# If something else was pushed during the run, move this one commit
# on top of it and try again. Never force.
for attempt in 1 2 3; do
  git push "$url" "HEAD:refs/heads/${GITHUB_REF_NAME}" && exit 0
  [ "$attempt" -lt 3 ] || break
  git fetch "$url" "refs/heads/${GITHUB_REF_NAME}"
  if ! git rebase --onto FETCH_HEAD HEAD~1; then
    git rebase --abort || true
    echo "::error::The data of this run conflicts with commits pushed during the run; nothing was pushed. A later run redoes the update."
    exit 1
  fi
done
echo "::error::The data commit could not be pushed after 3 attempts."
exit 1
```

This step ends with `exit`, so anything you added below these lines in the
same step no longer runs; put it in a step of its own. If you added a step
that [publishes the site](?page=github-pages), its commit message may name
`GITHUB_SHA`, which is the triggering commit, no longer necessarily the one
the site was built from.

### 0.13.0

- The image no longer contains `git` or `nodejs`; the shell (busybox) stays.
  The template workflow is not affected: it starts the image with
  `docker run` and runs `git` on the runner. If you used the image as a job
  container with `actions/checkout`, you now need an image of your own with
  `git` and `nodejs`, for example built on top of this one.

## Update check

A release build of openLitfass checks for a newer release and writes the
result to the log only:

```text
level=WARN msg="newer openLitfass release available" latest=0.11.0 running=0.10.0 url=https://github.com/schreibtischhelden/openlitfass/releases/tag/v0.11.0
```

- `serve` checks a minute after it starts and then once a day; `fetch`
  checks once per run.
- It asks the GitHub releases API
  (`api.github.com/repos/schreibtischhelden/openlitfass/releases/latest`)
  with the User-Agent `openLitfass/<version> (+https://openlitfass.org)`,
  without the instance's address. No token is needed.
- Nothing is shown to visitors: a public hint would tell everyone which
  instances run an outdated release.
- A failed check (no network, GitHub rate limit) only logs
  the warning `update check failed` and is tried again with the next check. Fetching
  and serving are not affected.
- Development builds (version `dev`, images built from `main` such as
  `:edge`, `:main` and `:sha-<commit>`) do not check.
- `OL_UPDATE_CHECK=false` switches the check off, for example for an
  instance without internet access besides its sources. The template
  workflow `update-events.yml` sets it: Dependabot proposes new images
  there, and on shared runners the GitHub rate limit is often used up.

## Version in the footer

The site does not show which version it runs. To show it, set
`"showVersion": true` in `instance.json`; the footer of the app and of the
static pages then reads "openLitfass 0.10.0". It is off by default for the
same reason as above.

## What versions mean

openLitfass uses [Semantic Versioning](https://semver.org/):

- **Major** (`2.0.0`): an instance has to change something, for example a
  renamed field in `instance.json` or a changed event schema.
- **Minor** (`0.5.0`): new features that existing instances can ignore.
- **Patch** (`0.4.1`): fixes only.

Before `1.0.0`, a minor version may also contain breaking changes; they are
always listed under *Breaking changes* in the release notes.

## Visitors after an update

The service worker of the front end carries an ID calculated from the content
of the app files (HTML, CSS, JavaScript, theme, logo, manifest). A build that
changes one of them gives a new ID, and browsers pick up the new front end on
their next visit; a build that only brings new events keeps the ID, and
nothing is downloaded again except the events page and the data. The bundles,
style sheets and scripts carry a content hash in their file names, so a page
only loads the files of its own build. Visitors with the installed app may need
to close and reopen it once.

## Security fixes

Security fixes go into `main` and the next release. Instances on `:edge`
receive them with the next run; instances on a pinned tag should move to the
newest release. With the template's workflow, Dependabot proposes a release
only after 7 days (cooldown); for a security release, change the `FROM` line
in `.github/openlitfass/Dockerfile` yourself instead of waiting. See the
[security policy](https://github.com/schreibtischhelden/openlitfass/security/policy).
