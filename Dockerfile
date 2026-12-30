# syntax=docker/dockerfile:1
# Zope 5 / Python 3 Reportek BDR image overlay.
# Official Zope5/Python3 base image for migrated Reportek BDR.

ARG TARGETPLATFORM=linux/amd64

FROM --platform=$TARGETPLATFORM dhi.io/uv:0 AS uv

FROM eeacms/reportek-base-dr:6.4-7

USER root

COPY requirements.txt /opt/zope/requirements-bdr.txt
COPY src/site.zcml /opt/zope/etc/site.zcml

ENV DATADICTIONARY_SCHEMAS_URL=http://dd.eionet.europa.eu/api/schemas/forObligation \
    REPORTEK_DEPLOYMENT=BDR \
    zope_i18n_compile_mo_files=true

# uv is only mounted for this step, so it does not stay in the image
RUN --mount=from=uv,source=/uv,target=/usr/local/bin/uv \
    uv pip install --python=/opt/zope/bin/python \
    --index-url https://pypi.org/simple \
    --find-links https://eggrepo.eea.europa.eu/simple/ \
    -r /opt/zope/requirements-bdr.txt && \
    # the .mo files and caches of the packages just installed (read-only root
    # filesystem); the script comes with the base image, after 6.3-15 (skipped
    # on an older base)
    if [ -f /opt/zope/bin/precompile-caches.py ]; then \
        /opt/zope/bin/python /opt/zope/bin/precompile-caches.py; \
    fi && \
    chown ${ZOPE_UID}:${ZOPE_GID} /opt/zope/etc/site.zcml

USER zope-www
