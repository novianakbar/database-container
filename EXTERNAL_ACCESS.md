# 🌐 External Access Setup Guide

## Current Status
✅ **Your databases CAN be accessed from outside localhost!**

The default `docker-compose.yml` already binds all services to `0.0.0.0`, making them accessible from any IP address.

## 🚀 Quick External Access

### From Another Machine:
Replace `<YOUR_SERVER_IP>` with your server's IP address:

```bash
# MariaDB
mysql -h <YOUR_SERVER_IP> -P 3306 -u mariadb_user -p

# PostgreSQL
psql -h <YOUR_SERVER_IP> -p 5432 -U postgres_user -d main_db

# Redis
redis-cli -h <YOUR_SERVER_IP> -p 6379 -a redis-password

# Qdrant API
curl http://<YOUR_SERVER_IP>:6333/health

# Adminer Web Interface
http://<YOUR_SERVER_IP>:8080
```

## 🔒 Enhanced Security Setup

For production use with external access, use the enhanced configuration:

### 1. Use Production Configuration
```bash
# Use production docker-compose file
docker-compose -f docker-compose.production.yml up -d

# Or copy production environment
cp .env.production .env
nano .env  # Edit passwords and settings
```

### 2. Configure Firewall (Linux)
```bash
# Allow specific ports
sudo ufw allow 3306/tcp    # MariaDB
sudo ufw allow 5432/tcp    # PostgreSQL
sudo ufw allow 6379/tcp    # Redis
sudo ufw allow 6333/tcp    # Qdrant HTTP
sudo ufw allow 6334/tcp    # Qdrant GRPC
sudo ufw allow 8080/tcp    # Adminer

# Or allow from specific IP range only
sudo ufw allow from 192.168.1.0/24 to any port 3306
```

### 3. Network Restrictions
Edit the configuration files to restrict access to specific networks:

**PostgreSQL** (`config/pg_hba.conf`):
```
# Replace this line:
host    all             all             0.0.0.0/0               md5

# With your network range:
host    all             all             192.168.1.0/24          md5
```

## 🔧 Connection Examples from External Clients

### Python Applications
```python
import mysql.connector
import psycopg2
import redis
from qdrant_client import QdrantClient

# MariaDB
db = mysql.connector.connect(
    host="YOUR_SERVER_IP",
    port=3306,
    user="mariadb_user",
    password="your_password",
    database="main_db"
)

# PostgreSQL
conn = psycopg2.connect(
    host="YOUR_SERVER_IP",
    port=5432,
    user="postgres_user",
    password="your_password",
    database="main_db"
)

# Redis
r = redis.Redis(
    host="YOUR_SERVER_IP",
    port=6379,
    password="your_password"
)

# Qdrant
client = QdrantClient(
    host="YOUR_SERVER_IP",
    port=6333
)
```

### Node.js Applications
```javascript
const mysql = require('mysql2');
const { Client } = require('pg');
const redis = require('redis');

// MariaDB
const db = mysql.createConnection({
    host: 'YOUR_SERVER_IP',
    port: 3306,
    user: 'mariadb_user',
    password: 'your_password',
    database: 'main_db'
});

// PostgreSQL
const pgClient = new Client({
    host: 'YOUR_SERVER_IP',
    port: 5432,
    user: 'postgres_user',
    password: 'your_password',
    database: 'main_db'
});

// Redis
const redisClient = redis.createClient({
    host: 'YOUR_SERVER_IP',
    port: 6379,
    password: 'your_password'
});
```

## 🛡️ Security Best Practices

### 1. Change Default Passwords
```bash
# Edit .env file with strong passwords
MARIADB_ROOT_PASSWORD=SuperSecureRootPass123!@#
MARIADB_PASSWORD=SecureUserPass456$%^
POSTGRES_PASSWORD=SecurePGPass789&*(
REDIS_PASSWORD=SecureRedisPass012)!@
```

### 2. Use SSL/TLS (Production)
For production, consider setting up SSL certificates and enabling encryption.

### 3. Monitor Access
```bash
# Check connection logs
docker-compose logs mariadb | grep -i connection
docker-compose logs postgresql | grep -i connection
docker-compose logs redis | grep -i connection
```

### 4. Regular Backups
```bash
# Setup automated backups
./manage.sh backup
```

## ⚠️ Important Notes

1. **Default Configuration**: Current setup allows access from ANY IP address
2. **Production Use**: Always use strong passwords and consider network restrictions
3. **Firewall**: Configure your server firewall to control access
4. **Monitoring**: Monitor database logs for suspicious activity
5. **Updates**: Keep database images updated for security patches

## 🔍 Testing External Access

### Test from Another Machine:
```bash
# Test connectivity
telnet YOUR_SERVER_IP 3306  # MariaDB
telnet YOUR_SERVER_IP 5432  # PostgreSQL
telnet YOUR_SERVER_IP 6379  # Redis
telnet YOUR_SERVER_IP 6333  # Qdrant

# Test HTTP endpoints
curl http://YOUR_SERVER_IP:6333/health  # Qdrant health
curl http://YOUR_SERVER_IP:8080         # Adminer
```

Your database stack is ready for external access! 🚀