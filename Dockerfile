# syntax=docker/dockerfile:1

FROM node:20-alpine AS builder
WORKDIR /app

COPY package.json package-lock.json ./
RUN npm ci

COPY . .

ARG WEBSITE
ARG WEB_3_FORMS_API_KEY
ARG NEXT_PUBLIC_WEB_3_FORMS_API_KEY
ENV WEBSITE=$WEBSITE
ENV WEB_3_FORMS_API_KEY=$WEB_3_FORMS_API_KEY
ENV NEXT_PUBLIC_WEB_3_FORMS_API_KEY=$NEXT_PUBLIC_WEB_3_FORMS_API_KEY
ENV NEXT_TELEMETRY_DISABLED=1

RUN npm run build

FROM nginx:alpine AS runner

COPY --from=builder /app/out /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf

EXPOSE 80

CMD ["/bin/sh", "-c", "printf 'window.__ENV__ = { WEB_3_FORMS_API_KEY: \"%s\" };\\n' \"${WEB_3_FORMS_API_KEY:-$NEXT_PUBLIC_WEB_3_FORMS_API_KEY}\" > /usr/share/nginx/html/env.js && sed -i \"s|__WEBSITE_URL__|${WEBSITE%/}|g\" /usr/share/nginx/html/*.html && exec nginx -g 'daemon off;'"]
