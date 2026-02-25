# Build stage
FROM golang:1.23-alpine AS builder
WORKDIR /app
RUN apk add --no-cache ca-certificates
COPY go.mod main.go ./
ENV CGO_ENABLED=0
RUN go build -ldflags="-s -w" -o /redirect .

# Minimal runtime (scratch = no OS, ~0 overhead)
FROM scratch
COPY --from=builder /etc/ssl/certs/ca-certificates.crt /etc/ssl/certs/
COPY --from=builder /redirect /redirect
EXPOSE 8080
ENTRYPOINT ["/redirect"]
