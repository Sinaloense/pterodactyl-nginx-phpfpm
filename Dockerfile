ARG PHP_VERSION=8.6

FROM php:${PHP_VERSION}-fpm-trixie

LABEL maintainer="Manuel Martinez <sina@serverscstrike.com>"

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install --no-install-recommends -y \
    tini nginx wget zip unzip git jpegoptim optipng pngquant gifsicle libavif-bin ghostscript \
    && curl -fsSL -o /usr/local/bin/install-php-extensions https://github.com/mlocati/docker-php-extension-installer/releases/latest/download/install-php-extensions \
    && chmod +x /usr/local/bin/install-php-extensions \
    && OPCACHE_EXT=$(php -r 'echo version_compare(PHP_VERSION, "8.5.0", "<") ? "opcache" : "";') \
    && install-php-extensions bcmath bz2 exif gd gmp intl mysqli $OPCACHE_EXT pcntl pdo_mysql pdo_pgsql pgsql soap sockets zip \
    imagick maxminddb memcached mongodb redis \
    && curl -fsSL https://deb.nodesource.com/setup_24.x | bash - \
    && apt-get install -y nodejs && npm install -g svgo \
    && wget -q -O /tmp/composer.phar https://getcomposer.org/download/latest-stable/composer.phar \
    && SHA256=$(wget -q -O - https://getcomposer.org/download/latest-stable/composer.phar.sha256) \
    && echo "$SHA256 /tmp/composer.phar" | sha256sum -c - \
    && mv /tmp/composer.phar /usr/local/bin/composer \
    && chmod +x /usr/local/bin/composer \
    && rm -rf /var/lib/apt/lists/* \
    && adduser --disabled-password --home /home/container container

ENV PHP_INI_SCAN_DIR=/usr/local/etc/php/conf.d:/home/container/fpm/conf.d

COPY ./entrypoint.sh /entrypoint.sh
RUN chmod +x /entrypoint.sh

USER container
ENV USER=container HOME=/home/container

WORKDIR /home/container

ENTRYPOINT ["/usr/bin/tini", "--", "/entrypoint.sh"]
