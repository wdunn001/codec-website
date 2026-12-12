# Multi-stage build for the Codec marketing site (Astro -> static -> nginx)

# ---- build ----
FROM node:22-alpine AS build
WORKDIR /src

# Install deps with cache-friendly layering
COPY package.json package-lock.json* ./
RUN npm ci --no-audit --no-fund

# Build the static site. PUBLIC_OPENPANEL_CLIENT_ID is baked in at build time
# (Astro inlines import.meta.env.PUBLIC_* into the static output); it is not
# a runtime container env var.
ARG PUBLIC_OPENPANEL_CLIENT_ID=""
ENV PUBLIC_OPENPANEL_CLIENT_ID=$PUBLIC_OPENPANEL_CLIENT_ID
COPY . .
RUN npm run build

# ---- serve ----
FROM nginx:1.27-alpine
COPY deploy/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /src/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
