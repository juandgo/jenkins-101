# 1. Usamos una versión LTS reciente con JDK 17
FROM jenkins/jenkins:2.479.1-lts-jdk17

USER root

# 2. Instalación de dependencias necesarias
RUN apt-get update && apt-get install -y \
    lsb-release \
    python3-pip \
    curl \
    ca-certificates \
    gnupg

# 3. Configuración del repositorio oficial de Docker
RUN install -m 0755 -d /etc/apt/keyrings && \
    curl -fsSL https://download.docker.com/linux/debian/gpg | gpg --dearmor -o /etc/apt/keyrings/docker.gpg && \
    chmod a+r /etc/apt/keyrings/docker.gpg

RUN echo \
  "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.gpg] \
  https://download.docker.com/linux/debian \
  $(. /etc/os-release && echo "$VERSION_CODENAME") stable" > /etc/apt/sources.list.d/docker.list

# 4. Instalación del CLI de Docker y limpieza de cache para reducir el tamaño
RUN apt-get update && apt-get install -y docker-ce-cli && \
    apt-get clean && rm -rf /var/lib/apt/lists/*

USER jenkins

# 5. Instalamos los plugins sin fijar versiones viejas para evitar conflictos
RUN jenkins-plugin-cli --plugins "blueocean docker-workflow"