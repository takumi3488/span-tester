FROM oven/bun:1.5.0@sha256:01967713f1169462f5d7a800801b3371a1061262bb44b9425a9049cee5d8eed8 AS build

WORKDIR /app

# Cache packages installation
COPY package.json package.json
COPY bun.lock tsconfig.json ./

RUN bun install --frozen-lockfile

COPY ./src ./src

ENV NODE_ENV=production

# Compile ahead of time to machine code. Type errors fail the build.
RUN bun compile --outfile server ./src/index.ts

FROM gcr.io/distroless/base@sha256:923cd61432dc06a56a66d41059814c462411d341c2e5aec92f3f281667a6dd69

WORKDIR /app

COPY --from=build /app/server server

ENV NODE_ENV=production

CMD ["./server"]

EXPOSE 3000
