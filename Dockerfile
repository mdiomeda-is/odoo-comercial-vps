# ============================================================================
#  Imagen Odoo 19 + módulos AFIP/ARCA de ADHOC (rama 19.0) + config por ambiente.
#  En 19 el módulo es 'l10n_ar_fiscal_ws' y su manifiesto NO declara librerías
#  Python externas (a diferencia de 18, que necesitaba pyafipws/pysimplesoap).
#  >> Si al instalar el módulo faltara alguna lib Python, se agrega un
#     'pip3 install --break-system-packages ...' en el RUN de abajo.
#
#  El odoo.conf NO se hornea: se genera al arrancar desde config/odoo.conf.tpl
#  con las variables del ambiente (scripts/render-conf.sh). Así la misma imagen
#  sirve para pruebas y producción.
# ============================================================================
ARG ODOO_VERSION=19.0
FROM odoo:${ODOO_VERSION}

USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends git \
 && rm -rf /var/lib/apt/lists/* \
 && git clone --depth 1 -b 19.0 https://github.com/ingadhoc/odoo-argentina-ce.git /mnt/adhoc \
 && chown -R odoo:odoo /mnt/adhoc

# Plantilla de configuración + script que la completa al arrancar.
COPY config/odoo.conf.tpl /etc/odoo/odoo.conf.tpl
COPY scripts/render-conf.sh /usr/local/bin/render-conf.sh
RUN chmod 755 /usr/local/bin/render-conf.sh \
 && touch /etc/odoo/odoo.conf \
 && chown odoo:odoo /etc/odoo/odoo.conf /etc/odoo/odoo.conf.tpl

# Script de preconfiguración, para correrlo desde la terminal de Coolify.
COPY scripts/preconfigure.py /preconfigure.py

USER odoo
ENTRYPOINT ["/usr/local/bin/render-conf.sh"]
CMD ["odoo"]
