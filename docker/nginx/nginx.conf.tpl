worker_processes @@WORKERS@@;
daemon off;
pid @@TMP@@/nginx.pid;
error_log stderr warn;

events {
    worker_connections 1024;
}

http {
    include /etc/nginx/mime.types;
    default_type application/octet-stream;

    server_tokens off;
    sendfile on;
    tcp_nopush on;
    keepalive_timeout 30;
    types_hash_max_size 2048;

    client_max_body_size @@UPLOAD@@;
    client_body_timeout 60s;

    client_body_temp_path @@TMP@@/nginx/body;
    proxy_temp_path       @@TMP@@/nginx/proxy;
    fastcgi_temp_path     @@TMP@@/nginx/fastcgi;
    uwsgi_temp_path       @@TMP@@/nginx/uwsgi;
    scgi_temp_path        @@TMP@@/nginx/scgi;

    access_log @@ACCESS_LOG@@;
    @@REAL_IP@@

    gzip on;
    gzip_comp_level 5;
    gzip_min_length 256;
    gzip_vary on;
    gzip_proxied any;
    gzip_types text/plain text/css text/xml text/javascript application/javascript
               application/json application/xml application/rss+xml image/svg+xml
               font/ttf font/otf application/vnd.ms-fontobject;

    map $http_x_forwarded_proto $webhost_https {
        default off;
        https   on;
    }

    server {
        listen @@PORT@@ default_server;
        server_name _;

        root @@DOCROOT@@;
        index index.php index.html index.htm;
        charset utf-8;
        autoindex off;
        add_header X-Content-Type-Options nosniff always;

        include @@HOME@@/config/nginx.d/*.conf;

        location = /favicon.ico { log_not_found off; access_log off; }
        location = /robots.txt  { log_not_found off; access_log off; }

        location ~ /\.(?!well-known/) { return 404; }

        location ~* ^/(vendor|node_modules)/ { return 404; }
        location ~* ^/(composer\.(json|lock)|package(-lock)?\.json)$ { return 404; }
        location ~* \.(sql|bak|swp|log|sh|ini)$ { return 404; }
        location ~* ^/wp-content/uploads/.*\.php$ { return 404; }

        location ~* \.(?:css|js|mjs|jpe?g|png|gif|webp|avif|svg|ico|woff2?|ttf|eot|map)$ {
            expires 7d;
            try_files $uri =404;
        }

        location / {
            try_files $uri $uri/ /index.php?$query_string;
        }

        location ~ \.php$ {
            fastcgi_split_path_info ^(.+\.php)(/.*)$;
            try_files $fastcgi_script_name =404;

            fastcgi_pass unix:@@TMP@@/php-fpm.sock;
            fastcgi_index index.php;
            include @@LIB@@/nginx/fastcgi.conf;
            fastcgi_param SCRIPT_FILENAME $document_root$fastcgi_script_name;
            fastcgi_param PATH_INFO $fastcgi_path_info;
            fastcgi_param HTTPS $webhost_https;
            fastcgi_param HTTP_PROXY "";

            fastcgi_buffer_size 32k;
            fastcgi_buffers 16 16k;
            fastcgi_read_timeout @@TERMINATE@@s;
            fastcgi_send_timeout 60s;
        }
    }
}
