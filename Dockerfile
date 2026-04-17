FROM ubuntu:24.04

ARG TIMEZONE=UTC
ARG PHP_VERSION=8.3
ARG NODE_VERSION=20

ENV DEBIAN_FRONTEND=noninteractive
ENV TZ=${TIMEZONE}
ENV PHP_VERSION=${PHP_VERSION}
ENV USER_GROUP=devgroup
ENV USER_NAME=devuser
ENV SUPERVISOR_PHP_USER=devuser
ENV APP_DIR=/var/www

# Timezone
RUN ln -snf /usr/share/zoneinfo/${TZ} /etc/localtime \
    && echo ${TZ} > /etc/timezone

# Update package list and make keyrings directory
RUN apt-get update && mkdir -p /etc/apt/keyrings

# Base packages
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    wget \
    gnupg \
    gosu \
    zip \
    unzip \
    git \
    supervisor \
    cron \
    sqlite3 \
    libcap2-bin \
    dnsutils \
    nano \
    ffmpeg \
    libpq-dev \
    libldap2-dev \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    libzip-dev \
    libcurl4-openssl-dev 

# Add Repositories
RUN apt-get update && apt-get install -y --no-install-recommends software-properties-common \
    && add-apt-repository universe \
    && apt-get update

# Install PHP extensions
RUN apt-get update && apt-get install -y --no-install-recommends \
    php${PHP_VERSION} \
    php${PHP_VERSION}-cli \
    php${PHP_VERSION}-common \
    php${PHP_VERSION}-pgsql \
    php${PHP_VERSION}-sqlite3 \
    php${PHP_VERSION}-gd \
    php${PHP_VERSION}-curl \
    php${PHP_VERSION}-mbstring \
    php${PHP_VERSION}-xml \
    php${PHP_VERSION}-zip \
    php${PHP_VERSION}-bcmath \
    php${PHP_VERSION}-intl \
    php${PHP_VERSION}-readline \
    php${PHP_VERSION}-ldap \
    php${PHP_VERSION}-redis \
    php${PHP_VERSION}-mysql \
    php${PHP_VERSION}-xdebug \
    php${PHP_VERSION}-imagick \
    php${PHP_VERSION}-exif \
    && rm -rf /var/lib/apt/lists/*

# Install Apache
RUN apt-get update && apt-get install -y --no-install-recommends \
    apache2 \
    apache2-utils \
    libapache2-mod-php${PHP_VERSION} \
    && rm -rf /var/lib/apt/lists/*

# Enable Apache modules
RUN a2enmod rewrite headers expires

# Install database clients
RUN apt-get update && apt-get install -y --no-install-recommends \
    postgresql-client \
    default-mysql-client \
    && rm -rf /var/lib/apt/lists/*

# Composer
RUN curl -fsSL https://getcomposer.org/installer \
    | php -- --install-dir=/usr/local/bin --filename=composer

# Node.js
RUN mkdir -p /etc/apt/keyrings \
    && curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key \
    | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg \
    && echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_${NODE_VERSION}.x nodistro main" \
    > /etc/apt/sources.list.d/nodesource.list \
    && apt-get update \
    && apt-get install -y --no-install-recommends nodejs \
    && npm install -g npm \
    && rm -rf /var/lib/apt/lists/*

# Non-root user
RUN if ! getent group ${USER_GROUP} >/dev/null; then \
    groupadd -g 1337 ${USER_GROUP}; \
    fi \
    && if ! id -u ${USER_NAME} >/dev/null 2>&1; then \
    useradd -ms /bin/bash --no-user-group -g ${USER_GROUP} -u 1337 ${USER_NAME}; \
    fi

# Workdir
WORKDIR ${APP_DIR}

# Default configs
COPY apache.conf /etc/apache2/sites-available/000-default.conf
COPY php.ini /etc/php/${PHP_VERSION}/apache2/conf.d/99-custom.ini
COPY php.ini /etc/php/${PHP_VERSION}/cli/conf.d/99-custom.ini
COPY supervisord.conf /etc/supervisor/conf.d/supervisord.conf
COPY xdebug.ini /etc/php/${PHP_VERSION}/mods-available/xdebug.ini
COPY cronfile /etc/cron.d/laravel-cron
COPY entrypoint.sh /usr/local/bin/entrypoint.sh

# Permissions and enablement
RUN chmod +x /usr/local/bin/entrypoint.sh \
    && chmod 0644 /etc/cron.d/laravel-cron \
    && crontab /etc/cron.d/laravel-cron \
    && phpenmod xdebug

EXPOSE 80 389

ENTRYPOINT ["entrypoint.sh"]
CMD ["/usr/bin/supervisord", "-c", "/etc/supervisor/conf.d/supervisord.conf"]