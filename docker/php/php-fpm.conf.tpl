[global]
pid = @@TMP@@/php-fpm.pid
error_log = /proc/self/fd/2
log_level = warning
daemonize = no

[www]
listen = @@TMP@@/php-fpm.sock
pm = ondemand
pm.max_children = @@MAX_CHILDREN@@
pm.process_idle_timeout = 20s
pm.max_requests = 500
request_terminate_timeout = @@TERMINATE@@
catch_workers_output = yes
decorate_workers_output = no
clear_env = yes
