# Baikal with the Home Assistant calendar-timezone fix (sabre-io/dav#1318).
#
# Baikal is downloaded from the upstream release and runs on Alpine with nginx
# and php-fpm 8.4. The fix is a patch instead of a whole copied Plugin.php, so
# a sabre/dav update cannot be silently reverted: when the patch no longer
# applies, the build fails. It accepts calendar-timezone both as a plain name
# ("Europe/Paris") and as a VCALENDAR.
# The builder only produces PHP files, identical on every architecture: run it on
# the build platform, not under emulation.
FROM --platform=$BUILDPLATFORM docker.io/library/alpine:3.25 AS builder

ARG VERSION=0.13.1
ARG SHA256=c24875733394dcf4f2f95bb18dac0e9eacc4392082e1960f08122c18304ccd56

ADD https://github.com/sabre-io/Baikal/releases/download/${VERSION}/baikal-${VERSION}.zip /tmp/baikal.zip
COPY home-assistant-timezone.patch /tmp/
RUN echo "${SHA256}  /tmp/baikal.zip" | sha256sum -c - && \
    apk add --no-cache unzip patch && \
    unzip -q /tmp/baikal.zip -d / && \
    patch -d /baikal -p1 --forward < /tmp/home-assistant-timezone.patch && \
    grep -q 'function readCalendarTimeZone' /baikal/vendor/sabre/dav/lib/CalDAV/Plugin.php

# The vendor/ of the release zip lags behind security fixes (Trivy flags
# vendor/composer/installed.json). Update only the flagged package, to the exact
# fixed version. Upstream pins twig ~3.31.1, and the zip has no composer.json or
# lock (upstream deletes them): both are written from installed.json, which keeps
# every other package at the shipped version. Composer stays in this stage. Once
# the zip ships this twig or newer the build fails: remove this step then.
RUN apk add --no-cache \
      composer \
      php85 \
      php85-ctype \
      php85-curl \
      php85-dom \
      php85-iconv \
      php85-mbstring \
      php85-openssl \
      php85-phar \
      php85-simplexml \
      php85-xmlreader \
      php85-xmlwriter \
      php85-zip && \
    cd /baikal && \
    php85 -r ' \
      $packages = json_decode(file_get_contents("vendor/composer/installed.json"), true, 512, JSON_THROW_ON_ERROR)["packages"]; \
      $require = array_column($packages, "version", "name"); \
      if (version_compare(ltrim($require["twig/twig"], "v"), "3.32.1", ">=")) { \
        fwrite(STDERR, "the release ships a patched twig: remove this step\n"); \
        exit(1); \
      } \
      $require["twig/twig"] = "3.32.1"; \
      $psr0 = array_fill_keys(["Baikal", "Flake", "Formal"], "Core/Frameworks/"); \
      file_put_contents("composer.lock", json_encode(["packages" => $packages, "packages-dev" => []])); \
      file_put_contents("composer.json", json_encode(["require" => $require, "autoload" => ["psr-0" => $psr0]])); \
    ' && \
    COMPOSER_ALLOW_SUPERUSER=1 composer update twig/twig \
      --no-dev --no-scripts --no-interaction --no-progress && \
    # upstream ships these two as copies under html/, not in vendor/
    rm -rf composer.json composer.lock vendor/twbs/bootstrap vendor/fortawesome/font-awesome

FROM docker.io/library/alpine:3.25

ARG VERSION=0.13.1
LABEL org.opencontainers.image.title="baikal" \
      org.opencontainers.image.description="Baikal with the Home Assistant calendar-timezone fix" \
      org.opencontainers.image.version="${VERSION}" \
      org.opencontainers.image.source="https://github.com/visibilityspots/dockerfile-baikal"

# The base image lags behind the Alpine repo (php84, musl, zlib fixes), so apk upgrade runs
# first. sqlite is the CLI, for backups from inside the container.
# nginx group and baikal (uid 101, the owner of existing data) come before apk upgrade: the
# busybox upgrade script adds klogd (uid 100, gid 101) and the nginx package then takes the
# next free numbers, so created later, baikal would not get 101:101 on every build.
RUN addgroup -S nginx && \
    adduser -S -D -H -u 101 -G nginx -h /var/www/baikal baikal && \
    apk upgrade --no-cache && \
    apk add --no-cache \
      nginx \
      php84 \
      php84-ctype \
      php84-curl \
      php84-dom \
      php84-fpm \
      php84-iconv \
      php84-mbstring \
      php84-openssl \
      php84-pdo \
      php84-pdo_mysql \
      php84-pdo_pgsql \
      php84-pdo_sqlite \
      php84-session \
      php84-simplexml \
      php84-xml \
      php84-xmlreader \
      php84-xmlwriter \
      sqlite && \
    ln -s php84 /usr/bin/php && \
    rm -f /etc/nginx/http.d/default.conf /etc/php84/php-fpm.d/www.conf && \
    ln -sf /dev/stdout /var/log/nginx/access.log && \
    ln -sf /dev/stderr /var/log/nginx/error.log

COPY files/nginx.conf /etc/nginx/http.d/baikal.conf
COPY files/php-fpm.conf /etc/php84/php-fpm.d/baikal.conf
COPY files/entrypoint.sh /usr/local/bin/entrypoint.sh
COPY --from=builder --chown=baikal:nginx /baikal /var/www/baikal

VOLUME /var/www/baikal/config
VOLUME /var/www/baikal/Specific
EXPOSE 80

ENTRYPOINT ["/usr/local/bin/entrypoint.sh"]
