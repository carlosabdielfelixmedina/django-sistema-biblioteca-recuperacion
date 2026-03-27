# Dockerfile para Sistema de Biblioteca
# Basado en Python 3.11 (compatible con Spyne)

FROM python:3.11-slim

# Variables de entorno
ENV PYTHONUNBUFFERED=1 \
    PYTHONDONTWRITEBYTECODE=1 \
    PIP_NO_CACHE_DIR=1 \
    PIP_DISABLE_PIP_VERSION_CHECK=1

# Información del mantenedor
LABEL maintainer="Sistema de Biblioteca U3"
LABEL description="Sistema de gestión de biblioteca con SOAP y REST API"

# Crear directorio de trabajo
WORKDIR /app

# Instalar dependencias del sistema necesarias para lxml y otras bibliotecas
RUN apt-get update && apt-get install -y --no-install-recommends \
    gcc \
    libxml2-dev \
    libxslt-dev \
    python3-dev \
    default-libmysqlclient-dev \
    pkg-config \
    netcat-openbsd \
    mariadb-client \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Copiar requirements primero (para aprovechar cache de Docker)
COPY requirements.txt .

# Copiar script de espera para MySQL
COPY wait_for_db.py /usr/local/bin/
RUN chmod +x /usr/local/bin/wait_for_db.py

# Instalar dependencias Python
RUN pip install --upgrade pip && \
    pip install -r requirements.txt

# Copiar el resto del código
COPY . .

# Crear directorio para archivos estáticos
RUN mkdir -p /app/staticfiles

# Recolectar archivos estáticos
RUN python manage.py collectstatic --noinput || true

# Exponer puerto
EXPOSE 8000

# Script de inicio que espera a MySQL y luego ejecuta migraciones e inicia Gunicorn
CMD ["sh", "-c", "python /usr/local/bin/wait_for_db.py db 3306 30 && python manage.py migrate && gunicorn --bind 0.0.0.0:8000 --workers 4 --timeout 120 biblioteca_project.wsgi:application"]