# Database Stack dengan Docker Compose

Setup lengkap database stack yang berisi MariaDB, PostgreSQL, Redis, dan Qdrant dengan persistent storage.

## 📋 Database yang Tersedia

- **MariaDB**: Database relasional (MySQL-compatible)
- **PostgreSQL**: Database relasional advanced
- **Redis**: In-memory cache/database
- **Qdrant**: Vector database untuk AI/ML
- **Adminer**: Web interface untuk manajemen database

## 🚀 Quick Start

### 1. Persiapan
```bash
# Clone atau download file-file ini ke direktori yang diinginkan
cd /path/to/database-setup

# Pastikan struktur direktori sudah ada
mkdir -p data/{mariadb,postgresql,redis,qdrant}
mkdir -p config
mkdir -p init-scripts/{mariadb,postgresql}
```

### 2. Konfigurasi Environment
```bash
# Copy dan edit file environment
cp .env.example .env
nano .env  # Edit password dan konfigurasi lainnya
```

### 3. Menjalankan Database Stack
```bash
# Start semua database
docker-compose up -d

# Melihat status
docker-compose ps

# Melihat logs
docker-compose logs -f
```

### 4. Akses Database

#### MariaDB
```bash
# Via Docker
docker exec -it mariadb-db mysql -u mariadb_user -p

# Via host (port 3306)
mysql -h localhost -P 3306 -u mariadb_user -p
```

#### PostgreSQL
```bash
# Via Docker
docker exec -it postgresql-db psql -U postgres_user -d main_db

# Via host (port 5432)
psql -h localhost -p 5432 -U postgres_user -d main_db
```

#### Redis
```bash
# Via Docker
docker exec -it redis-db redis-cli -a redis-password

# Via host (port 6379)
redis-cli -h localhost -p 6379 -a redis-password
```

#### Qdrant
```bash
# Web UI
http://localhost:6333/dashboard

# API Health Check
curl http://localhost:6333/health

# Create collection example
curl -X PUT http://localhost:6333/collections/test_collection \
  -H "Content-Type: application/json" \
  -d '{"vectors": {"size": 128, "distance": "Cosine"}}'
```

#### Adminer (Database Management)
```bash
# Web interface
http://localhost:8080

# Login credentials ada di .env file
```

## 📁 Struktur Direktori

```
database/
├── docker-compose.yml          # Konfigurasi utama
├── .env                       # Environment variables
├── .env.example              # Template environment
├── README.md                 # Dokumentasi ini
├── data/                     # Persistent data storage
│   ├── mariadb/             # MariaDB data
│   ├── postgresql/          # PostgreSQL data
│   ├── redis/               # Redis data
│   └── qdrant/              # Qdrant data
├── config/                   # Configuration files
│   ├── redis.conf           # Redis configuration
│   └── qdrant.yaml          # Qdrant configuration
└── init-scripts/            # Database initialization
    ├── mariadb/
    │   └── 01-init.sql      # MariaDB init script
    └── postgresql/
        └── 01-init.sql      # PostgreSQL init script
```

## ⚙️ Konfigurasi Lanjutan

### Environment Variables (.env)
Semua konfigurasi database dapat diatur melalui file `.env`:

```env
# MariaDB
MARIADB_ROOT_PASSWORD=secure-password
MARIADB_DATABASE=main_db
MARIADB_USER=mariadb_user
MARIADB_PASSWORD=secure-password
MARIADB_PORT=3306

# PostgreSQL
POSTGRES_DB=main_db
POSTGRES_USER=postgres_user
POSTGRES_PASSWORD=secure-password
POSTGRES_PORT=5432

# Redis
REDIS_PASSWORD=secure-password
REDIS_PORT=6379

# Qdrant
QDRANT_HTTP_PORT=6333
QDRANT_GRPC_PORT=6334

# Adminer
ADMINER_PORT=8080
```

### Custom Initialization Scripts
Letakkan file SQL atau script khusus di:
- `init-scripts/mariadb/` untuk MariaDB
- `init-scripts/postgresql/` untuk PostgreSQL

Script akan dijalankan sekali saat database pertama kali dibuat.

## 🔧 Management Commands

### Start/Stop Services
```bash
# Start semua services
docker-compose up -d

# Start service tertentu
docker-compose up -d mariadb postgresql

# Stop semua services
docker-compose down

# Stop dengan menghapus volumes (HATI-HATI!)
docker-compose down -v
```

### Monitoring & Logs
```bash
# Melihat status
docker-compose ps

# Melihat logs semua services
docker-compose logs

# Melihat logs service tertentu
docker-compose logs mariadb
docker-compose logs -f postgresql  # Follow logs

# Melihat resource usage
docker stats
```

### Backup & Restore

#### MariaDB Backup
```bash
# Backup
docker exec mariadb-db mysqldump -u root -p main_db > backup_mariadb.sql

# Restore
docker exec -i mariadb-db mysql -u root -p main_db < backup_mariadb.sql
```

#### PostgreSQL Backup
```bash
# Backup
docker exec postgresql-db pg_dump -U postgres_user main_db > backup_postgresql.sql

# Restore
docker exec -i postgresql-db psql -U postgres_user main_db < backup_postgresql.sql
```

#### Redis Backup
```bash
# Redis otomatis menyimpan ke RDB file di ./data/redis/
# Untuk manual backup:
docker exec redis-db redis-cli -a redis-password BGSAVE
```

## 🔒 Security Notes

1. **Ganti Default Passwords**: Selalu ganti password default di file `.env`
2. **Network Security**: Setup menggunakan internal network untuk komunikasi antar container
3. **File Permissions**: Pastikan direktori `data/` memiliki permission yang tepat
4. **Production Use**: Untuk production, pertimbangkan:
   - Menggunakan Docker secrets
   - SSL/TLS encryption
   - Regular backup strategy
   - Monitoring dan alerting

## 🐛 Troubleshooting

### Container tidak bisa start
```bash
# Cek logs error
docker-compose logs [service-name]

# Cek port conflicts
netstat -tulpn | grep [port]

# Reset containers
docker-compose down
docker-compose up -d
```

### Permission errors di Linux
```bash
# Fix data directory permissions
sudo chown -R $USER:$USER ./data/
chmod -R 755 ./data/
```

### Database connection issues
1. Pastikan environment variables benar di `.env`
2. Cek apakah containers sudah running: `docker-compose ps`
3. Test koneksi: `docker-compose exec [service] [connection-command]`

## 📈 Performance Tuning

### MariaDB
Edit `my.cnf` atau gunakan environment variables untuk tuning:
- `innodb_buffer_pool_size`
- `max_connections`
- `query_cache_size`

### PostgreSQL
Tuning dapat dilakukan via environment variables:
- `POSTGRES_SHARED_BUFFERS`
- `POSTGRES_MAX_CONNECTIONS`
- `POSTGRES_WORK_MEM`

### Redis
Edit `config/redis.conf` untuk:
- Memory policies
- Persistence settings
- Connection limits

### Qdrant
Edit `config/qdrant.yaml` untuk:
- Memory settings
- Storage optimization
- Cluster configuration

## 📚 Resources

- [MariaDB Documentation](https://mariadb.org/documentation/)
- [PostgreSQL Documentation](https://www.postgresql.org/docs/)
- [Redis Documentation](https://redis.io/docs/)
- [Qdrant Documentation](https://qdrant.tech/documentation/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)