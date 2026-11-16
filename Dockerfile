# Usa una imagen liviana de Python
FROM python:3.11-slim

# Instala dependencias del sistema necesarias (si aplica)
RUN apt-get update && apt-get install -y --no-install-recommends \
    build-essential \
    && rm -rf /var/lib/apt/lists/*

# Configura el directorio de trabajo
WORKDIR /app

# Copia e instala las dependencias de Python
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copia el resto del código del proyecto
COPY . .

# Expone el puerto en el que corre tu app Flask
EXPOSE 5005

# Comando para ejecutar la aplicación
CMD ["python", "app.py"]
