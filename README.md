# openLitfass documentation

Source of the documentation at <https://docs.openlitfass.org> for
[openLitfass](https://github.com/schreibtischhelden/openlitfass), the
self-hosted static events calendar.

This repository holds only the content. The pages are Markdown, rendered in
the browser by
[markdown-pages.js](https://github.com/schreibtischhelden/markdown-pages.js),
which brings its libraries (Showdown, DOMPurify, highlight.js) along in
`assets/vendor/`; the site loads nothing from other hosts.

## Layout

```
site/
  versions.json        the latest released version and the one in preparation
  index.html           leads on to the latest version (forward.js)
  404.html             GitHub Pages' page for unknown paths
  v<X.Y>/              the docs of one openLitfass minor version
    README.md          start page
    pages/<name>.md    one file per page, reachable as ?page=<name>
    header.md          sidebar: logo, search, navigation
    footer.md          footer
    404.md             shown for an unknown ?page=
    index.html         page shell with the Content Security Policy
    assets/
      setup.js         renderer options and saved theme, before rendering
      docs.js          navigation, search, contents, versions, theme switch
      docs.css         layout and colours
      img/             images
scripts/
  assemble.sh          renderer + site/ → finished site
  preview.sh           local preview at http://localhost:8000 (Docker)
  new-version.sh       starts the docs of a new minor version
  check-versions.sh    checks that the version folders are complete (CI)
  version.sh           reads site/versions.json
  renderer-ref.sh      prints the markdown-pages.js release pinned in package.json
package.json           pins the markdown-pages.js release (not an npm package)
.github/
  dependabot.yml       updates that pin and the actions
  workflows/pages.yml  check on pull requests, publish from main
  workflows/dependabot-automerge.yml
```

## Editing

- Write in the folder of the version you describe: the one in preparation for
  what is not released yet, the released one for corrections. A correction that
  holds for several versions is made in each of their folders.
- Write in British English; keep German interface texts as they appear.
- Link between pages with `?page=<name>`, to a section with
  `?page=<name>#<heading-id>` (lower case, spaces as hyphens, punctuation
  removed).
- A new page also needs an entry in that folder's `header.md`; the search
  covers exactly the pages listed there.
- Images go into that folder's `assets/img/`.
- The rendered HTML is sanitised with DOMPurify: `<script>`, `<style>`,
  `<iframe>` and inline event handlers (`onclick`) are removed, and the
  Content Security Policy in `index.html` allows scripts from this site
  only. Put behaviour into `assets/docs.js` and styles into
  `assets/docs.css`.
- Fenced code blocks with a language (` ```json `, ` ```sh `, ` ```yaml `) are
  highlighted; highlight.js is loaded only on pages that have them.

The release steps are in the
[releases page](https://docs.openlitfass.org/?page=releases#documentation-versions).

## Preview

```sh
scripts/preview.sh
```

clones the markdown-pages.js release pinned in `package.json` into
`.renderer/` (again when the pin changes), assembles the site into `.preview/` and serves it with nginx in Docker.
After editing, `scripts/preview.sh assemble` refreshes `.preview/` while the
server keeps running.

## Publishing

`.github/workflows/pages.yml` checks out the markdown-pages.js release
pinned in `package.json`, takes `markdown-pages.js` and `assets/vendor/`
from it, adds `site/` and checks that every file `index.html` loads is there
(job `build`). On a push to `main`, daily and when run by hand it then
force-pushes the result as a single commit to the branch `pages`, with
`CNAME` `docs.openlitfass.org`; GitHub Pages serves that branch. On pull
requests only `build` runs.

Dependabot opens a pull request when markdown-pages.js has a new release
(and for new versions of the actions). `dependabot-automerge.yml` turns on
auto-merge for it except for major updates, so it is merged once `build` is
green. Such a merge does not start a push run, so the daily run publishes it.

## Licence

[MIT](LICENSE). markdown-pages.js and the libraries in `assets/vendor/` keep
their own licences, which are copied into the built site
(`LICENSE-markdown-pages.txt`, `assets/vendor/*/LICENSE*`).
