# syntax=docker/dockerfile:1

FROM node:22-alpine AS builder

WORKDIR /app

# Install dependencies first for better layer caching
COPY package.json package-lock.json ./
RUN npm ci

# Copy application source (filtered by .dockerignore)
COPY . .

# Build-time configuration (all PHANPY_* values are baked into the static bundle by Vite)
ARG PHANPY_CLIENT_NAME=Phanpy
ARG PHANPY_WEBSITE=
ARG PHANPY_PRIVACY_POLICY_URL=https://github.com/cheeaun/phanpy/blob/main/PRIVACY.MD
ARG PHANPY_TRANSLANG_INSTANCES=translang.phanpy.social
ARG PHANPY_DEFAULT_LANG=
ARG PHANPY_DEFAULT_INSTANCE=
ARG PHANPY_DEFAULT_INSTANCE_REGISTRATION_URL=
ARG PHANPY_REFERRER_POLICY=origin
ARG PHANPY_IMG_ALT_API_URL=
ARG PHANPY_GIPHY_API_KEY=
ARG PHANPY_DISALLOW_ROBOTS=
ARG PHANPY_DEV=
ARG PHANPY_SHOW_DEV_LOCALES=
ARG PHANPY_APP_ERROR_LOGGING=
ARG PHANPY_COMMIT_HASH=
ARG PHANPY_COMMIT_TIME=
ARG PHANPY_BUILD_TIME=

# Set CI=true to skip generating the Sonda bundle analysis report during Docker builds
ENV CI=true \
    NODE_ENV=production \
    PHANPY_CLIENT_NAME=${PHANPY_CLIENT_NAME} \
    PHANPY_WEBSITE=${PHANPY_WEBSITE} \
    PHANPY_PRIVACY_POLICY_URL=${PHANPY_PRIVACY_POLICY_URL} \
    PHANPY_TRANSLANG_INSTANCES=${PHANPY_TRANSLANG_INSTANCES} \
    PHANPY_DEFAULT_LANG=${PHANPY_DEFAULT_LANG} \
    PHANPY_DEFAULT_INSTANCE=${PHANPY_DEFAULT_INSTANCE} \
    PHANPY_DEFAULT_INSTANCE_REGISTRATION_URL=${PHANPY_DEFAULT_INSTANCE_REGISTRATION_URL} \
    PHANPY_REFERRER_POLICY=${PHANPY_REFERRER_POLICY} \
    PHANPY_IMG_ALT_API_URL=${PHANPY_IMG_ALT_API_URL} \
    PHANPY_GIPHY_API_KEY=${PHANPY_GIPHY_API_KEY} \
    PHANPY_DISALLOW_ROBOTS=${PHANPY_DISALLOW_ROBOTS} \
    PHANPY_DEV=${PHANPY_DEV} \
    PHANPY_SHOW_DEV_LOCALES=${PHANPY_SHOW_DEV_LOCALES} \
    PHANPY_APP_ERROR_LOGGING=${PHANPY_APP_ERROR_LOGGING} \
    PHANPY_COMMIT_HASH=${PHANPY_COMMIT_HASH} \
    PHANPY_COMMIT_TIME=${PHANPY_COMMIT_TIME} \
    PHANPY_BUILD_TIME=${PHANPY_BUILD_TIME}

RUN npm run build && rm -f dist/_headers

FROM nginxinc/nginx-unprivileged:stable-alpine AS runner

COPY docker/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /app/dist /usr/share/nginx/html

EXPOSE 8080

HEALTHCHECK --interval=30s --timeout=5s --start-period=5s --retries=3 \
    CMD wget -q -O /dev/null http://127.0.0.1:8080/healthz || exit 1
