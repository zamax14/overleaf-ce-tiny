<div align="center">

# 📝 Overleaf CE Tiny

[![Docker](https://img.shields.io/badge/Docker-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://www.docker.com/)
[![Compose](https://img.shields.io/badge/Docker_Compose-2496ED?style=for-the-badge&logo=docker&logoColor=white)](https://docs.docker.com/compose/)
[![LaTeX](https://img.shields.io/badge/LaTeX-008080?style=for-the-badge&logo=latex&logoColor=white)](https://www.latex-project.org/)


**Overleaf Community Edition en un solo `docker compose up -d`**

*Sin scripts intermedios, sin fragmentos de compose repartidos, sin magia.*  
*Solo lo necesario para levantar un editor LaTeX colaborativo en local o en una VM.*

[Inicio rápido](#-inicio-rápido) •
[Configuración](#-configuración) •
[Paquetes LaTeX](#-paquetes-latex) •
[Desplegar en VM](#-desplegar-en-una-vm)

</div>

---

## 💡 Qué es esto

Una versión **simplificada** del [Overleaf Toolkit](https://github.com/overleaf/toolkit) oficial. El toolkit original reparte la configuración en múltiples archivos `.yml`, scripts bash y variables de entorno en distintos lugares. Este proyecto consolida todo en una carpeta autocontenida.

### ✨ Características

- 🚀 **Setup en 3 comandos**: `git clone`, `./setup.sh`, `docker compose up -d`
- 📦 **Todo en un lugar**: Un solo `.env`, un solo `docker-compose.yml`
- 🔒 **Permisos correctos**: Los archivos en `./data/` son tuyos, no de root
- 📚 **Paquetes LaTeX persistentes**: Define tus paquetes en `texlive-requirements.txt`
- 🐳 **Sin dependencias locales**: Solo necesitás Docker y Docker Compose

## 📁 Estructura

```
overleaf-ce-tiny/
├── 🐳 docker-compose.yml        # Servicios: sharelatex, mongo, redis
├── ⚙️  .env.example              # Plantilla de configuración
├── 🐋 Dockerfile                # Imagen personalizada con paquetes LaTeX
├── 🔧 fix-perms.sh              # Entrypoint que fija permisos de archivos
├── 📦 texlive-requirements.txt  # Paquetes LaTeX (como un requirements.txt)
├── 🚀 setup.sh                  # Configura .env con tu UID/GID automáticamente
└── 💾 data/                     # Volúmenes persistentes (se crea solo)
    ├── sharelatex/
    ├── mongo/
    └── redis/
```

## 📋 Requisitos

- Docker Engine ≥ 20
- Docker Compose v2 (`docker compose`, no `docker-compose`)

## 🚀 Inicio rápido

```bash
# 1️⃣ Clonar el repositorio
git clone git@github.com:zamax14/overleaf-ce-tiny.git
cd overleaf-ce-tiny

# 2️⃣ Configurar (crea .env y ajusta UID/GID)
chmod +x setup.sh && ./setup.sh

# 3️⃣ Levantar (~2 GB la primera descarga + build de paquetes LaTeX)
docker compose up -d

# 4️⃣ Verificar que todo esté corriendo
docker compose ps
```

### 🎉 ¡Listo!

Abrí **http://localhost/launchpad** en tu navegador para crear la cuenta de administrador.

---

## ⚙️ Configuración

Todo se configura desde un solo archivo: **`.env`** (se crea desde `.env.example`)

<details>
<summary>📝 Variables disponibles (click para expandir)</summary>

| Variable | Default | Descripción |
|---|---|---|
| `OVERLEAF_VERSION` | `6.1.1` | Versión de la imagen de Overleaf CE |
| `MONGO_VERSION` | `8.0` | Versión de MongoDB |
| `REDIS_VERSION` | `7.4` | Versión de Redis |
| `OVERLEAF_LISTEN_IP` | `0.0.0.0` | IP de escucha (`127.0.0.1` para solo local) |
| `OVERLEAF_PORT` | `80` | Puerto expuesto en el host |
| `PUID` | `1000` | UID del usuario host (evita archivos owned by root) |
| `PGID` | `1000` | GID del usuario host |
| `OVERLEAF_DATA_PATH` | `./data/sharelatex` | Ruta de datos de Overleaf |
| `MONGO_DATA_PATH` | `./data/mongo` | Ruta de datos de MongoDB |
| `REDIS_DATA_PATH` | `./data/redis` | Ruta de datos de Redis |
| `OVERLEAF_APP_NAME` | `My Overleaf` | Nombre que aparece en la interfaz |
| `OVERLEAF_SITE_URL` | `http://localhost` | URL pública del sitio |

Variables opcionales para correo y personalización están comentadas en `.env`.

</details>

## 🔒 Permisos de archivos

Docker crea los volúmenes como `root`, lo que impide acceder a los datos desde el host sin `sudo`. Para evitarlo:

```bash
# ✅ Automático: lee tu UID/GID y actualiza .env
./setup.sh

# 🔧 O manual: ajusta estas variables en .env
PUID=1000  # resultado de: id -u
PGID=1000  # resultado de: id -g
```

El contenedor aplica `chown` al iniciar para que `./data/` pertenezca a tu usuario.

---

## 📦 Paquetes LaTeX

Los paquetes en `texlive-requirements.txt` se instalan durante el **build** de la imagen, así que persisten entre reinicios.

### ➕ Agregar paquetes

```bash
# 1. Agregar al archivo
echo "tikz" >> texlive-requirements.txt

# 2. Reconstruir
docker compose down
docker compose build --no-cache
docker compose up -d
```

### ⚡ Instalar un paquete rápido

*(Se pierde al recrear el contenedor)*

```bash
docker exec -it sharelatex tlmgr install nombre-del-paquete
```

### 📋 Paquetes incluidos por defecto

- `algorithms`, `float`, `subfig`, `caption`
- `placeins`, `dblfloatfix`, `sttools`
- `cite`, `makecell`, `booktabs`, `multirow`
- `siunitx`, `xcolor`, `times`

---

## 🌐 Desplegar en una VM

```bash
# 1️⃣ Clonar en la VM
git clone git@github.com:zamax14/overleaf-ce-tiny.git
cd overleaf-ce-tiny

# 2️⃣ Configurar
./setup.sh

# 3️⃣ Editar .env
nano .env
# Cambiar: OVERLEAF_SITE_URL=http://<IP-DE-LA-VM>

# 4️⃣ Levantar
docker compose up -d
```

Acceder desde el navegador a `http://<IP-DE-LA-VM>`.

---

## 🛠️ Comandos útiles

```bash
# 📊 Ver logs en tiempo real
docker compose logs -f sharelatex

# 🔄 Reiniciar solo sharelatex
docker compose restart sharelatex

# ⏸️ Parar sin perder datos
docker compose down

# 🗑️ Parar y borrar todo (se pierden los proyectos)
docker compose down -v && rm -rf data/

# 💻 Entrar al contenedor
docker exec -it sharelatex bash
```

## 🔄 Actualizar versión

```bash
# 1. Editar .env
nano .env
# Cambiar: OVERLEAF_VERSION=6.2.0

# 2. Reconstruir y levantar
docker compose down
docker compose build --no-cache
docker compose up -d
```

---

## 📚 Notas técnicas

- **MongoDB replica set**: Mongo 5.0+ requiere replica set para transacciones. El healthcheck inicializa automáticamente un replica set de un nodo llamado `overleaf`.
- **Sin nginx/TLS**: Para uso local o detrás de un reverse proxy existente. Si necesitás HTTPS, ponelo detrás de Caddy, Traefik o nginx.
- **Sin git-bridge**: Feature exclusiva de Server Pro.
- Basado en [overleaf/toolkit](https://github.com/overleaf/toolkit) v6.1.1.

## ⚖️ Sobre licencias

Este repositorio **solo contiene archivos de configuración** (docker-compose, scripts, Dockerfile) que podés usar y modificar libremente.

**Importante:** La imagen de [Overleaf CE](https://github.com/overleaf/overleaf) que se descarga al ejecutar `docker compose up` está bajo licencia [AGPL v3](https://github.com/overleaf/overleaf/blob/main/LICENSE). Los archivos de configuración en este repo no modifican el código de Overleaf, solo facilitan su deployment.

---

<div align="center">

**[⬆ Volver arriba](#-overleaf-ce-tiny)**

Made with ❤️ for the LaTeX community
Atte. Zamax

</div>
