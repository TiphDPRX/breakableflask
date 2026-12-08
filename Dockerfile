FROM python:3.12-slim

# Mise à jour des paquets système pour corriger les CVE connues de l'image de base
RUN apt-get update \
    && apt-get upgrade -y \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Installation des dépendances Python
COPY requirements.txt .
RUN pip install --no-cache-dir --upgrade pip \
    && pip install --no-cache-dir -r requirements.txt

COPY main.py .

# Ne pas exécuter l'application en root
RUN useradd --create-home --shell /usr/sbin/nologin appuser
USER appuser

EXPOSE 4000

HEALTHCHECK --interval=30s --timeout=5s --retries=3 \
    CMD python -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:4000/')" || exit 1

CMD ["python", "main.py", "--address", "0.0.0.0", "--port", "4000"]
