# Stage 1: build zsign
FROM debian:bookworm-slim AS zsign
RUN apt-get update && apt-get install -y --no-install-recommends git ca-certificates g++ make libssl-dev zlib1g-dev
RUN git clone --depth 1 https://github.com/zhlynn/zsign /zsign \
 && cd /zsign/build/linux && make clean && make \
 && cp /zsign/bin/zsign /usr/local/bin/zsign

# Stage 2: app
FROM node:20-bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends libssl3 zlib1g && rm -rf /var/lib/apt/lists/*
COPY --from=zsign /usr/local/bin/zsign /usr/local/bin/zsign
WORKDIR /app
COPY package.json ./
RUN npm install --omit=dev
COPY . .
ENV PORT=3000
EXPOSE 3000
CMD ["node", "server.js"]
