ARG ODOO_IMAGE=odoo:20.0
FROM ${ODOO_IMAGE}

# Ajouter ici les dépendances système/Python des futurs modules.
# L'image officielle fournit déjà Odoo et son entrypoint PostgreSQL.
USER odoo
