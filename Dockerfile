FROM composer:2 AS composer
FROM php:8.3-cli
COPY --from=composer /usr/bin/composer /usr/bin/composer
RUN apt-get update && apt-get install -y --no-install-recommends git ruby unzip && rm -rf /var/lib/apt/lists/*

# Head of master on 2026-12-22.
ENV UPSTREAM=716862a80612715b677810e5f7161a84b6098ab1
RUN git clone -q https://github.com/SallaApp/ZATCA.git /src/before \
  && git -C /src/before checkout -q "$UPSTREAM" \
  && cp -r /src/before /src/after
COPY fix.diff /fix.diff
RUN git -C /src/after -c core.whitespace=cr-at-eol apply /fix.diff

# Only the certificate request code runs here, so only its one dependency is installed.
COPY demo/composer.json demo/composer.lock /src/before/
COPY demo/composer.json demo/composer.lock /src/after/
RUN composer install -q --working-dir=/src/before && composer install -q --working-dir=/src/after

COPY demo/ /demo/
COPY expected/ /expected/
CMD ["/demo/check.sh"]
