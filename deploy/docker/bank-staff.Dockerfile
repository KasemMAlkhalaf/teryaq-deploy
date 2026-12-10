# Teryaq Bank staff dashboard (standalone npm app).
# Build context: the teryaq-platform folder.
FROM node:22-bookworm-slim AS build
WORKDIR /app
COPY teryaq-bank/apps/staff-dashboard/package.json teryaq-bank/apps/staff-dashboard/package-lock.json ./
RUN npm ci --no-audit --no-fund
COPY teryaq-bank/apps/staff-dashboard/ ./
# DEMO_NOTICE=1 shows the "not a real bank" strip on every page.
ARG DEMO_NOTICE=1
ENV DEMO_NOTICE=${DEMO_NOTICE} NEXT_TELEMETRY_DISABLED=1
RUN rm -rf .next tsconfig.tsbuildinfo && npm run build

FROM node:22-bookworm-slim
WORKDIR /app
ENV NODE_ENV=production NEXT_TELEMETRY_DISABLED=1
COPY --from=build /app /app
USER node
EXPOSE 3010
# API_URL (the bank API inside the Docker network) is set by compose.
CMD ["npm", "run", "start"]
