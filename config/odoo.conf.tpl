[options]
; ============================================================================
;  PLANTILLA de odoo.conf. NO tiene secretos: scripts/render-conf.sh la completa
;  al arrancar el contenedor con las variables de entorno del recurso en Coolify
;  y escribe /etc/odoo/odoo.conf. Mismo archivo para pruebas y producción;
;  lo que cambia entre ambientes son las variables.
;  Datos de conexión a la base: HOST/USER/PASSWORD (los pasa /entrypoint.sh).
; ============================================================================
; /mnt/extra-addons se agrega cuando haya módulos propios montados.
addons_path = /mnt/adhoc
data_dir = /var/lib/odoo
; Explícito: en contenedor Odoo tiene que escuchar en todas las interfaces
; para que Traefik lo alcance (en Odoo 20 el default pasa a 127.0.0.1).
http_interface = 0.0.0.0

; --- Seguridad ---
admin_passwd = ${ODOO_MASTER_PASSWD}
list_db = False
dbfilter = ^${ODOO_DB_NAME}$

; --- Proxy inverso (Coolify/Traefik + Cloudflare delante) ---
proxy_mode = True

; --- Rendimiento ---
; workers = 0 (modo threaded): el websocket va por el mismo puerto 8069.
; Con workers > 0 hay que rutear /websocket al puerto 8072 en Coolify.
workers = ${ODOO_WORKERS}
max_cron_threads = 1
limit_time_cpu = 600
limit_time_real = 1200
limit_request = 8192

; --- Logs a stdout ---
log_level = info
