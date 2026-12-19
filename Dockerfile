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

# apk upgrade first: the base image lags behind the Alpine repo (php84, musl, zlib fixes).
# sqlite is the CLI, for backups from inside the container
# baikal is created before nginx is installed: the nginx package creates its own
# user at the next free system uid, which is now 101. php-fpm runs as baikal with
# uid 101, the owner of the data in existing volumes, so it must claim that uid
# first. The nginx group has to exist for that; its gid is not pinned (gid 101 is
# already taken in the base image) because access to existing data goes through
# the owner uid. The package then adds its user at another uid.
RUN apk upgrade --no-cache && \
    addgroup -S nginx && \
    adduser -S -D -H -u 101 -G nginx -h /var/www/baikal baikal && \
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
