# Baikal

[![trivy](https://github.com/visibilityspots/dockerfile-baikal/actions/workflows/trivy.yml/badge.svg)](https://github.com/visibilityspots/dockerfile-baikal/actions/workflows/trivy.yml)
[![docker-hub-description](https://github.com/visibilityspots/dockerfile-baikal/actions/workflows/docker-hub-description.yml/badge.svg)](https://github.com/visibilityspots/dockerfile-baikal/actions/workflows/docker-hub-description.yml)
[![build status](https://github.com/visibilityspots/dockerfile-baikal/actions/workflows/main.yml/badge.svg)](https://github.com/visibilityspots/dockerfile-baikal/actions/workflows/main.yml)
[![gitHub release](https://img.shields.io/github/v/release/visibilityspots/dockerfile-baikal)](https://github.com/visibilityspots/dockerfile-baikal/releases)
[![docker image size](https://img.shields.io/docker/image-size/visibilityspots/baikal/latest)](https://hub.docker.com/r/visibilityspots/baikal)
[![docker pulls](https://img.shields.io/docker/pulls/visibilityspots/baikal.svg)](https://hub.docker.com/r/visibilityspots/baikal/)
[![license](https://img.shields.io/badge/license-MIT-blue.svg)](https://opensource.org/licenses/MIT)

A ready-to-go [Baikal](https://sabre.io/baikal/) CalDAV/CardDAV server, published as
[`visibilityspots/baikal`](https://hub.docker.com/r/visibilityspots/baikal), with a
fix so Home Assistant can read its calendars
([sabre-io/dav#1318](https://github.com/sabre-io/dav/issues/1318)).

Forked from the archived
[MrAlucardDante/baikal-docker-hass](https://github.com/MrAlucardDante/baikal-docker-hass),
which stopped at Baikal 0.10.1.

## How the image is built

- **Baikal comes from the upstream release zip**, its checksum pinned in the
  `Dockerfile`, and runs on **Alpine** with nginx and php-fpm 8.4. `ckulka/baikal`
  stops at 0.10.1 and its Debian runtime carried ~180 HIGH/CRITICAL findings, so
  nothing of it is used any more.
- **php-fpm runs as uid 101** (`baikal`), the owner of data written by the
  earlier Debian-based images, so existing volumes keep working without a chown.
- **The Home Assistant fix is a patch** (`home-assistant-timezone.patch`), not a
  copied `Plugin.php`. The `calendar-timezone` property is read both as a plain
  name (`Europe/Paris`, what Home Assistant and Baikal's admin store) and as the
  RFC 4791 `VCALENDAR`. When a sabre/dav update makes the patch stop applying,
  the build fails instead of silently reverting that update.
- **A vulnerable package in the release zip is updated in the builder stage**, and
  only that one (now `twig/twig` 3.32.1, past upstream's `~3.31.1`). Once the zip
  ships it, the build fails so the step gets removed.

## Releasing

CI runs on a tag, through the shared
[github-workflows](https://github.com/visibilityspots/github-workflows): build,
`dgoss` test against `goss.yaml`, multi-arch push to Docker Hub
(amd64, arm/v7, arm64), GitHub release. Tags are `v<baikal version>-<N>`; `N` counts
rebuilds of the same Baikal version (a base image bump, an `apk upgrade`).

A new Baikal version means updating `VERSION` and `SHA256` in the `Dockerfile`
**and** the version string in `goss.yaml`.

That bump is automated. When Argus sees a new Baikal release it starts
`upstream-watch`, which runs `.github/upstream-bump.sh`, commits the bump on a branch `upstream-bump/*`,
runs the same build and `dgoss` test, and opens a pull request with the result.
Merging that PR, or a Dependabot PR that bumps the Alpine base image, makes
`upstream-tag` tag the merge commit `v<version>-<N>` and start the release.
Closing the PR does nothing.

## Upgrading an existing install

When the Baikal version changes, DAV requests redirect to `/admin/install/` until
the upgrade wizard has run once. Back up `Specific/db/db.sqlite` first, then open
`/admin/install/` and start the upgrade.

The volumes are `/var/www/baikal/config` and `/var/www/baikal/Specific`.
