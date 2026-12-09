# syntax=docker/dockerfile:1

FROM hugomods/hugo:exts AS builder
WORKDIR /src

# 若使用 Hugo Modules，可先拷贝 go.mod / go.sum 拉取模块缓存
# COPY go.mod go.sum ./
# RUN hugo mod get ./...

COPY . .
RUN hugo -s site --config site/config/hugo.toml --minify

FROM nginx:1.27-alpine
COPY --from=builder /src/public /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]