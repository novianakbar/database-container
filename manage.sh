#!/bin/bash

# Database Stack Setup Script
# Script untuk mempermudah setup dan management database stack

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Functions
print_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

print_success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if Docker and Docker Compose are available
check_dependencies() {
    print_info "Checking dependencies..."
    
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install Docker first."
        exit 1
    fi
    
    if ! command -v docker-compose &> /dev/null; then
        print_error "Docker Compose is not installed. Please install Docker Compose first."
        exit 1
    fi
    
    print_success "Dependencies check passed"
}

# Setup directory structure
setup_directories() {
    print_info "Setting up directory structure..."
    
    mkdir -p data/{mariadb,postgresql,redis,qdrant}
    mkdir -p config
    mkdir -p init-scripts/{mariadb,postgresql}
    
    # Set permissions for data directories (Linux/macOS)
    if [[ "$OSTYPE" != "msys" && "$OSTYPE" != "cygwin" ]]; then
        chmod -R 755 data/
    fi
    
    print_success "Directory structure created"
}

# Setup environment file
setup_env() {
    if [[ ! -f .env ]]; then
        print_info "Creating .env file from template..."
        cp .env.example .env
        print_warning "Please edit .env file and change default passwords!"
    else
        print_info ".env file already exists"
    fi
}

# Start services
start_services() {
    print_info "Starting database services..."
    docker-compose up -d
    print_success "Services started"
    
    print_info "Waiting for services to be ready..."
    sleep 10
    
    print_info "Service status:"
    docker-compose ps
}

# Stop services
stop_services() {
    print_info "Stopping database services..."
    docker-compose down
    print_success "Services stopped"
}

# Show service status
show_status() {
    print_info "Service status:"
    docker-compose ps
    
    print_info "\nService logs (last 20 lines):"
    docker-compose logs --tail=20
}

# Show connection info
show_connections() {
    print_info "Database connection information:"
    
    echo -e "\n${GREEN}MariaDB:${NC}"
    echo "  Host: localhost"
    echo "  Port: $(grep MARIADB_PORT .env | cut -d'=' -f2 || echo '3306')"
    echo "  Database: $(grep MARIADB_DATABASE .env | cut -d'=' -f2 || echo 'main_db')"
    echo "  User: $(grep MARIADB_USER .env | cut -d'=' -f2 || echo 'mariadb_user')"
    echo "  Command: mysql -h localhost -P $(grep MARIADB_PORT .env | cut -d'=' -f2 || echo '3306') -u $(grep MARIADB_USER .env | cut -d'=' -f2 || echo 'mariadb_user') -p"
    
    echo -e "\n${GREEN}PostgreSQL:${NC}"
    echo "  Host: localhost"
    echo "  Port: $(grep POSTGRES_PORT .env | cut -d'=' -f2 || echo '5432')"
    echo "  Database: $(grep POSTGRES_DB .env | cut -d'=' -f2 || echo 'main_db')"
    echo "  User: $(grep POSTGRES_USER .env | cut -d'=' -f2 || echo 'postgres_user')"
    echo "  Command: psql -h localhost -p $(grep POSTGRES_PORT .env | cut -d'=' -f2 || echo '5432') -U $(grep POSTGRES_USER .env | cut -d'=' -f2 || echo 'postgres_user') -d $(grep POSTGRES_DB .env | cut -d'=' -f2 || echo 'main_db')"
    
    echo -e "\n${GREEN}Redis:${NC}"
    echo "  Host: localhost"
    echo "  Port: $(grep REDIS_PORT .env | cut -d'=' -f2 || echo '6379')"
    echo "  Command: redis-cli -h localhost -p $(grep REDIS_PORT .env | cut -d'=' -f2 || echo '6379') -a [password]"
    
    echo -e "\n${GREEN}Qdrant:${NC}"
    echo "  HTTP API: http://localhost:$(grep QDRANT_HTTP_PORT .env | cut -d'=' -f2 || echo '6333')"
    echo "  GRPC: localhost:$(grep QDRANT_GRPC_PORT .env | cut -d'=' -f2 || echo '6334')"
    echo "  Dashboard: http://localhost:$(grep QDRANT_HTTP_PORT .env | cut -d'=' -f2 || echo '6333')/dashboard"
    
    echo -e "\n${GREEN}Adminer (DB Management):${NC}"
    echo "  Web UI: http://localhost:$(grep ADMINER_PORT .env | cut -d'=' -f2 || echo '8080')"
}

# Backup databases
backup_databases() {
    print_info "Creating database backups..."
    
    # Create backup directory
    mkdir -p backups/$(date +%Y%m%d_%H%M%S)
    BACKUP_DIR="backups/$(date +%Y%m%d_%H%M%S)"
    
    # MariaDB backup
    print_info "Backing up MariaDB..."
    docker-compose exec -T mariadb mysqldump -u root -p$(grep MARIADB_ROOT_PASSWORD .env | cut -d'=' -f2) --all-databases > "$BACKUP_DIR/mariadb_backup.sql"
    
    # PostgreSQL backup
    print_info "Backing up PostgreSQL..."
    docker-compose exec -T postgresql pg_dumpall -U $(grep POSTGRES_USER .env | cut -d'=' -f2) > "$BACKUP_DIR/postgresql_backup.sql"
    
    print_success "Backups created in $BACKUP_DIR"
}

# Show help
show_help() {
    echo "Database Stack Management Script"
    echo ""
    echo "Usage: $0 [COMMAND]"
    echo ""
    echo "Commands:"
    echo "  setup       Setup directory structure and environment"
    echo "  start       Start all database services"
    echo "  stop        Stop all database services"
    echo "  restart     Restart all database services"
    echo "  status      Show service status and logs"
    echo "  connections Show database connection information"
    echo "  backup      Create database backups"
    echo "  logs        Show service logs"
    echo "  help        Show this help message"
    echo ""
}

# Main script logic
case "${1:-help}" in
    setup)
        check_dependencies
        setup_directories
        setup_env
        print_success "Setup completed. You can now run: $0 start"
        ;;
    start)
        check_dependencies
        start_services
        show_connections
        ;;
    stop)
        stop_services
        ;;
    restart)
        stop_services
        sleep 2
        start_services
        ;;
    status)
        show_status
        ;;
    connections)
        show_connections
        ;;
    backup)
        backup_databases
        ;;
    logs)
        docker-compose logs -f
        ;;
    help|*)
        show_help
        ;;
esac