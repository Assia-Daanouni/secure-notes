FROM python:3.11-slim

ARG BUILD_NUMBER=dev
ENV APP_VERSION=${BUILD_NUMBER} PYTHONUNBUFFERED=1 DB_PATH=/app/data/notes.db

# Correctifs de sécurité du système (openssl, zstd...)
RUN apt-get update && apt-get -y upgrade && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY requirements.txt .
# setuptools et wheel sont inutiles à l'exécution : on les retire (surface d'attaque réduite)
# setuptools, wheel et pip sont inutiles à l'exécution : on les retire (surface d'attaque réduite)
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt \
    && pip uninstall -y setuptools wheel \
    && pip uninstall -y pip

COPY . .
RUN useradd -m app && mkdir -p /app/data && chown -R app /app
USER app

EXPOSE 5000
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s \
  CMD python -c "import urllib.request; urllib.request.urlopen('http://localhost:5000/health')" || exit 1
CMD ["python", "app.py"]