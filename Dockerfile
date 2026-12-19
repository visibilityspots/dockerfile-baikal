# Baikal with the Home Assistant calendar-timezone fix (sabre-io/dav#1318).
#
# Baikal is downloaded from the upstream release and runs on Alpine with nginx
# and php-fpm 8.4. The fix is a patch instead of a whole copied Plugin.php, so
# a sabre/dav update cannot be silently reverted: when the patch no longer
# applies, the build fails. It accepts calendar-timezone both as a plain name
# ("Europe/Paris") and as a VCALENDAR.
FROM docker.io/library/alpine:3.25 AS builder

ARG VERSION=0.13.1
ARG SHA256=c24875733394dcf4f2f95bb18dac0e9eacc4392082e1960f08122c18304ccd56

ADD https://github.com/sabre-io/Baikal/releases/download/${VERSION}/baikal-${VERSION}.zip /tmp/baikal.zip
COPY home-assistant-timezone.patch /tmp/
RUN echo "${SHA256}  /tmp/baikal.zip" | sha256sum -c - && \
    apk add --no-cache unzip patch && \
    unzip -q /tmp/baikal.zip -d / && \
    patch -d /baikal -p1 --forward < /tmp/home-assistant-timezone.patch && \
    grep -q 'function readCalendarTimeZone' /baikal/vendor/sabre/dav/lib/CalDAV/Plugin.php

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
