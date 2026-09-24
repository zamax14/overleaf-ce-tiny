FROM sharelatex/sharelatex:${OVERLEAF_VERSION:-6.1.1}

ARG PUID=1000
ARG PGID=1000

# Install TexLive packages
COPY texlive-requirements.txt /tmp/texlive-requirements.txt
# ponytail: tlnet ya va por TeX Live 2026 y la imagen trae 2025 -> checksums no
# coinciden. Apuntar al repo congelado. Subir el año al actualizar OVERLEAF_VERSION.
RUN tlmgr option repository https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/2025/tlnet-final/ && \
  if [ -s /tmp/texlive-requirements.txt ]; then \
    packages=$(grep -v '^#' /tmp/texlive-requirements.txt | grep -v '^$' | tr '\n' ' ') && \
    if [ ! -z "$packages" ]; then \
      tlmgr install $packages; \
    fi; \
  fi && \
  tlmgr path add && \
  rm /tmp/texlive-requirements.txt

# Copy and configure entrypoint script to fix permissions
COPY fix-perms.sh /app/fix-perms.sh
RUN chmod +x /app/fix-perms.sh

ENTRYPOINT ["/app/fix-perms.sh"]
CMD ["/sbin/my_init"]


