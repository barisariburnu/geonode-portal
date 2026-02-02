# GeoNode Portal

A specialized geospatial data portal based on **GeoNode 5.0**, **GeoServer 2.27**, and **PostGIS**, designed for managing and publishing geospatial data. This project runs entirely on **Docker** using Docker Compose and provides separate configurations for development and production environments.

## Feature Highlights

-   **GeoNode 5.0.x Integration:** Latest stable release for robust data management.
-   **GeoServer 2.27.x:** Powerful map rendering and OGC service delivery.
-   **Dual Environment Support:** Dedicated configurations for Local Development (hot-reload) and Production.
-   **Dockerized Architecture:** Scalable and isolated containerized services.
-   **Multilingual Support:** Pre-configured support for English, Italian, and **Turkish**.

---

## 📋 Requirements

Before starting, ensure your system meets the following requirements:

-   **Docker Engine:** v20.10+
-   **Docker Compose:** v2.0+
-   **Hardware:**
    -   RAM: Minimum 8GB (Recommended: 16GB)
    -   CPU: 4 Cores recommended for smooth GeoServer performance.

---

## 🚀 Quick Start

### 1. Clone & Configuration
First, clone the repository and set up your environment variables.

```bash
git clone https://github.com/barisariburnu/geonode-portal.git
cd geonode-portal

# Copy the sample configuration file
cp .env.sample .env
```

### 2. **CRITICAL: Configure .env File**
Before starting any services, you **MUST** edit the `.env` file. The security of your application depends on this.

**Mandatory Fields to Change:**

| Variable | Description | Importance |
| :--- | :--- | :--- |
| `ADMIN_PASSWORD` | Password for the `admin` user | **Critical** - Change immediately! |
| `GEOSERVER_ADMIN_PASSWORD` | Password for GeoServer `admin` | **Critical** - Protects your map services. |
| `SECRET_KEY` | Django cryptographic signing key | **Critical** - Use a long, random string. |
| `POSTGRES_PASSWORD` | Database administrative password | **High** |
| `GEONODE_DATABASE_PASSWORD` | GeoNode app database password | **High** |
| `GEONODE_GEODATABASE_PASSWORD` | Spatial data database password | **High** |
| `SITEURL` | Public URL of your site (e.g., `https://myportal.com/`) | **High** - Affects links and OGC services. |

**Optional / Recommended:**
-   `ALLOWED_HOSTS`: Add your domain name here (e.g., `['django', 'localhost', 'barisariburnu.com.tr']`).
-   `LETSENCRYPT_MODE`: Set to `production` if you want automatic SSL certificates (requires a valid public domain).
-   `DJANGO_EXTERNAL_PORT`, `GEOSERVER_EXTERNAL_PORT`, `POSTGRES_EXTERNAL_PORT`: Ports exposed on the host for development/debugging.
-   `HTTP_PORT`, `HTTPS_PORT`: Main Nginx entry ports (Default: 8088, 8443).

---

## 🛠️ Running the Application

This project uses overriding compose files to manage environments. Always use the `-f` flags as shown below.

### 💻 Development Environment
Useful for coding and testing locally.
-   **Hot-Reloading:** The `src/` folder is mounted into the container. Changes in code reflect immediately.
-   **Debug Mode:** Enabled (`DEBUG=True`).
-   **Direct Access:** Ports for Backend (8000), GeoServer (8080), and DB (5432) are exposed to the host.

```bash
# Start in Development Mode
docker compose -f docker-compose.yml -f docker-compose.dev.yml up -d --build

# View Logs
docker compose -f docker-compose.yml -f docker-compose.dev.yml logs -f django
```

**Access Points (Dev):**
-   **Portal (Nginx):** [http://localhost:8088](http://localhost:8088)
-   **GeoServer:** [http://localhost:8088/geoserver/](http://localhost:8088/geoserver/)
-   **Django Admin:** [http://localhost:8000/admin/](http://localhost:8000/admin/) (via `DJANGO_EXTERNAL_PORT`)

---

### 🌐 Production Environment
Optimized for performance and security.
-   **Code:** Code is baked into the image (no volume mounting).
-   **Security:** `DEBUG=False`. Only Nginx ports (80/443) are exposed. Use this for deployment.

```bash
# Start in Production Mode
docker compose -f docker-compose.yml -f docker-compose.prod.yml up -d --build
```

**Access Points (Prod):**
**Access Points (Prod):**
-   **Portal:** `SITEURL` defined in `.env` (e.g., `https://barisariburnu.com.tr/`)
-   **GeoServer:** Accessible internally via Nginx proxy at `/geoserver/`.
-   **Cloudflare Tunnel:** Configure your tunnel to point to `http://localhost:8088` (or the value of `HTTP_PORT`).

---

## 🧰 Management & Maintenance

Common tasks you might need to perform.

### Database Backup
Create a full backup of the GeoNode database (metadata and configuration).
**Note:** This does not backup the spatial data files (Shapefiles, TIFFs) stored on disk, only the database records.

```bash
docker compose exec db pg_dump -U postgres portal > backup_$(date +%F).sql
```

### Django Management Commands
You can run any `manage.py` command inside the container.

```bash
# Example: Creating a superuser manually
docker compose exec django python manage.py createsuperuser

# Example: Opening a python shell
docker compose exec django python manage.py shell
```

### Troubleshooting
If services fail to start or connect:

1.  **Check Logs:** `docker compose logs -f [service_name]` (e.g., `django`, `geoserver`, `db`).
2.  **Restart a Service:** `docker compose restart django`.
3.  **Database Connection:** Ensure `wait-for-databases` script in entrypoint passed successfully.

---

## 🏗️ Project Structure

-   **`src/portal/`**: Main Django application code (settings, urls, wsgi).
-   **`src/`**: Helper scripts (`entrypoint.sh`, `celery.sh`) and config files.
-   **`docker/`**: Dockerfiles for auxiliary services (Nginx, GeoServer, etc.).
-   **`docker-compose.yml`**: Base Docker service definitions.
-   **`docker-compose.dev.yml`**: Development overrides (mounts, ports).
-   **`docker-compose.prod.yml`**: Production overrides (security, no mounts).

---

## 📜 License

This project is licensed under the **GPL-3.0 License**, inherited from the core GeoNode project.

## 🔗 References

-   [GeoNode Official Documentation](https://docs.geonode.org/)
-   [GeoServer Documentation](https://docs.geoserver.org/)
