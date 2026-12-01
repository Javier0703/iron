# syntax=docker/dockerfile:1
FROM golang:1.23-alpine AS builder

WORKDIR /src

RUN apk add --no-cache ca-certificates tzdata

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/iron-api ./cmd/api && \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/iron-migrate ./cmd/migrate && \
    CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o /out/iron-seeder ./cmd/seeder

FROM alpine:3.21

RUN apk add --no-cache ca-certificates tzdata wget && \
    addgroup -S iron && adduser -S -G iron iron

WORKDIR /app

COPY --from=builder /out/iron-api /app/iron-api
COPY --from=builder /out/iron-migrate /app/iron-migrate
COPY --from=builder /out/iron-seeder /app/iron-seeder

USER iron:iron

EXPOSE 8080

HEALTHCHECK --interval=15s --timeout=3s --start-period=5s --retries=3 \
  CMD wget -qO- http://127.0.0.1:8080/api/v1/health >/dev/null || exit 1

ENTRYPOINT ["/app/iron-api"]
