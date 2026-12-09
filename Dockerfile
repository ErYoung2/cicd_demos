# syntax=docker/dockerfile:1

# ---------- 阶段 1：编译 Go 二进制 ----------
FROM golang:1.23-alpine AS builder

WORKDIR /app
COPY go.mod go.sum* ./
RUN go mod tidy

COPY main.go ./
ARG TARGETOS=linux
ARG TARGETARCH=amd64
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} \
    go build -trimpath -ldflags="-s -w" -o /out/web .

# ---------- 阶段 2：极简运行镜像 ----------
FROM alpine:3.20

RUN apk add --no-cache ca-certificates tzdata && \
    cp /usr/share/zoneinfo/Asia/Shanghai /etc/localtime && \
    echo "Asia/Shanghai" > /etc/timezone

RUN addgroup -S appgroup && adduser -S appuser -G appgroup
WORKDIR /app

COPY --from=builder /out/web /app/web
USER appuser

ENV PORT=8080
EXPOSE 8080
ENTRYPOINT ["/app/web"]