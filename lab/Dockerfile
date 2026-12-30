# XE image for local reproduction. The XE source is not kept in this repository; it is fetched from a pinned commit of the official repository at build time.
FROM php:5.6-apache
RUN printf 'deb http://archive.debian.org/debian stretch main\n' > /etc/apt/sources.list \
 && apt-get -o Acquire::Check-Valid-Until=false update \
 && apt-get install -y --no-install-recommends --allow-unauthenticated libpng-dev libjpeg-dev \
 && docker-php-ext-install mysql mysqli gd && a2enmod rewrite && rm -rf /var/lib/apt/lists/*
RUN printf 'display_errors=Off\nerror_reporting=E_ERROR\ndate.timezone=Asia/Seoul\n' > /usr/local/etc/php/conf.d/lab.ini
ARG XE_REF
RUN curl -fsSL "https://codeload.github.com/xpressengine/xe-core/tar.gz/$XE_REF" | tar xz --strip-components=1 -C /var/www/html
COPY php56-compat.sh /opt/php56-compat.sh
# Only fixes the old syntax (call-time pass-by-reference) that stopped compiling in PHP 5.4.
RUN cd /var/www/html && sh /opt/php56-compat.sh; mkdir -p files && chown -R www-data:www-data /var/www/html
COPY entrypoint.sh /usr/local/bin/lab-entrypoint.sh
RUN chmod 0755 /usr/local/bin/lab-entrypoint.sh
ENTRYPOINT ["lab-entrypoint.sh"]
