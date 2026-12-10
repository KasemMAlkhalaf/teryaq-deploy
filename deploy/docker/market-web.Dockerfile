# Teryaq Market web: the seller and admin dashboards (one npm workspace; the
# storefront, still a Phase 1 skeleton, is copied only because the workspace
# lock needs it). One image; compose starts each dashboard with its command.
# Build context: the teryaq-platform folder.
FROM node:22-bookworm-slim AS build
WORKDIR /repo

COPY teryaq-market/package.json teryaq-market/package-lock.json ./
COPY teryaq-market/apps/storefront/package.json apps/storefront/
COPY teryaq-market/apps/seller-dashboard/package.json apps/seller-dashboard/
COPY teryaq-market/apps/admin-dashboard/package.json apps/admin-dashboard/
COPY teryaq-market/packages/api-client/package.json packages/api-client/
COPY teryaq-market/packages/dashboard-kit/package.json packages/dashboard-kit/
COPY teryaq-market/packages/design-tokens/package.json packages/design-tokens/
COPY teryaq-market/packages/shared-types/package.json packages/shared-types/
RUN npm ci --no-audit --no-fund

COPY teryaq-market/apps/storefront apps/storefront
COPY teryaq-market/apps/seller-dashboard apps/seller-dashboard
COPY teryaq-market/apps/admin-dashboard apps/admin-dashboard
COPY teryaq-market/packages packages

# The browser calls the public API address; it is fixed at build time.
ARG NEXT_PUBLIC_API_URL
ENV NEXT_PUBLIC_API_URL=${NEXT_PUBLIC_API_URL} \
    NEXT_TELEMETRY_DISABLED=1
RUN npm run build -w @teryaq/seller-dashboard \
 && npm run build -w @teryaq/admin-dashboard

FROM node:22-bookworm-slim
WORKDIR /repo
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1
COPY --from=build /repo /repo
USER node
# compose sets the command for each dashboard.
CMD ["npm", "run", "start", "-w", "@teryaq/seller-dashboard"]
