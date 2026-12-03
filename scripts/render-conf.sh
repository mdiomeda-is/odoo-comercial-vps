#!/bin/bash
# ============================================================================
#  Genera /etc/odoo/odoo.conf a partir de la plantilla y las variables de
#  entorno del ambiente, y después arranca Odoo con el entrypoint oficial.
#  Si falta una variable obligatoria, el contenedor NO arranca (a propósito:
#  nunca levantar con contraseña maestra vacía o apuntando a otra base).
# ============================================================================
set -euo pipefail

: "${ODOO_MASTER_PASSWD:?Falta ODOO_MASTER_PASSWD (contraseña maestra de Odoo)}"
: "${ODOO_DB_NAME:?Falta ODOO_DB_NAME (nombre de la base de este ambiente)}"
export ODOO_WORKERS="${ODOO_WORKERS:-0}"

python3 - <<'EOF'
import os
with open("/etc/odoo/odoo.conf.tpl") as f:
    conf = os.path.expandvars(f.read())
with open("/etc/odoo/odoo.conf", "w") as f:
    f.write(conf)
EOF

echo "render-conf: odoo.conf generado para la base '${ODOO_DB_NAME}' (workers=${ODOO_WORKERS})"
exec /entrypoint.sh "$@"
