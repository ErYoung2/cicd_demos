FROM hugomods/hugo:exts AS builder
WORKDIR /src
COPY . .
RUN git status || ls -la
RUN hugo mod get && hugo --minify

FROM nginx:1.27-alpine
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=builder /src/public /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]