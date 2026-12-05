# syntax=docker/dockerfile:1

# ---- build stage ----
FROM golang:1.26 AS builder

WORKDIR /src

# Cache dependencies separately from source.
COPY go.mod go.sum ./
RUN go mod download

COPY . .

# Static binary: no libc, runs on distroless/static or scratch.
RUN CGO_ENABLED=0 GOOS=linux go build \
    -trimpath \
    -ldflags="-s -w" \
    -o /out/manager .

# ---- runtime stage ----
FROM gcr.io/distroless/static:nonroot

COPY --from=builder /out/manager /manager

USER 65532:65532
ENTRYPOINT ["/manager"]
