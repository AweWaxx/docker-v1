# syntax=docker/dockerfile:1

FROM golang:1.22-alpine AS builder

WORKDIR /src

COPY go.mod go.sum ./
RUN go mod download

COPY . .

RUN CGO_ENABLED=0 GOOS=linux go build -trimpath -ldflags="-s -w" -o /out/app .

FROM alpine:3.20

RUN apk add --no-cache ca-certificates \
  && addgroup -S app \
  && adduser -S -G app app \
  && mkdir -p /app

WORKDIR /app

COPY --from=builder /out/app /app/app
COPY tracker.db /app/tracker.db

RUN chown -R app:app /app
USER app

ENTRYPOINT ["./app"]
