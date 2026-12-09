FROM hugomods/hugo:exts AS builder
WORKDIR /src
COPY . .
RUN hugo --config config/hugo.toml --minify

FROM nginx:1.27-alpine
COPY --from=builder /src/public /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]