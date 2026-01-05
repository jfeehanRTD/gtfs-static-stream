#!/usr/bin/env bash

# PostgreSQL Database Management Script
# Manage all three PostgreSQL databases: GTFS, TIES, and Trapeze
#
# Usage:
#   ./db-manage.sh start [gtfs|ties|trapeze|all]    # Start databases
#   ./db-manage.sh stop [gtfs|ties|trapeze|all]     # Stop databases
#   ./db-manage.sh status                            # Show status
#   ./db-manage.sh connect [gtfs|ties|trapeze]      # Connect to database
#   ./db-manage.sh logs [gtfs|ties|trapeze]         # Show logs
#   ./db-manage.sh reset [gtfs|ties|trapeze]        # Reset database (delete data)

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Commands
CMD=${1:-help}
TARGET=${2:-all}

# Helper functions to get database info
get_container() {
    case $1 in
        gtfs) echo "gtfs-postgres" ;;
        ties) echo "ties-postgres" ;;
        trapeze) echo "trapeze-postgres" ;;
        *) echo "" ;;
    esac
}

get_port() {
    case $1 in
        gtfs) echo "5432" ;;
        ties) echo "5433" ;;
        trapeze) echo "5434" ;;
        *) echo "" ;;
    esac
}

get_user() {
    case $1 in
        gtfs) echo "gtfs" ;;
        ties) echo "ties" ;;
        trapeze) echo "trapeze" ;;
        *) echo "" ;;
    esac
}

get_service() {
    case $1 in
        gtfs) echo "postgres" ;;
        ties) echo "ties-postgres" ;;
        trapeze) echo "trapeze-postgres" ;;
        *) echo "" ;;
    esac
}

# Functions
show_status() {
    echo "========================================"
    echo "PostgreSQL Database Status"
    echo "========================================"
    echo ""

    for db in gtfs ties trapeze; do
        container=$(get_container $db)
        port=$(get_port $db)

        db_upper=$(echo "$db" | tr '[:lower:]' '[:upper:]')

        if docker ps --format '{{.Names}}' | grep -q "^${container}$"; then
            status="✓ Running"
            printf "\033[0;32m%-12s\033[0m  %s Database (%s:%s)\n" "$status" "$db_upper" "$container" "$port"
        elif docker ps -a --format '{{.Names}}' | grep -q "^${container}$"; then
            status="○ Stopped"
            printf "\033[0;33m%-12s\033[0m  %s Database (%s:%s)\n" "$status" "$db_upper" "$container" "$port"
        else
            status="✗ Not Created"
            printf "\033[0;31m%-12s\033[0m  %s Database (%s:%s)\n" "$status" "$db_upper" "$container" "$port"
        fi
    done

    echo ""
}

start_databases() {
    local target=$1

    if [[ "$target" == "all" ]]; then
        echo "Starting all databases..."
        docker-compose up -d
    else
        local service=$(get_service $target)
        echo "Starting ${target} database..."
        docker-compose up -d $service
    fi

    echo ""
    echo "✓ Database(s) started"
    echo ""
    show_status
}

stop_databases() {
    local target=$1

    if [[ "$target" == "all" ]]; then
        echo "Stopping all databases..."
        docker-compose down
    else
        local service=$(get_service $target)
        echo "Stopping ${target} database..."
        docker-compose stop $service
    fi

    echo ""
    echo "✓ Database(s) stopped"
}

connect_database() {
    local target=$1

    if [[ -z "$target" ]] || [[ "$target" == "all" ]]; then
        echo "Error: Specify which database to connect to: gtfs, ties, or trapeze"
        exit 1
    fi

    local container=$(get_container $target)
    local user=$(get_user $target)
    local target_upper=$(echo "$target" | tr '[:lower:]' '[:upper:]')

    echo "Connecting to ${target_upper} database..."
    echo "Type \q to exit"
    echo ""

    docker exec -it $container psql -U $user -d $target
}

show_logs() {
    local target=$1

    if [[ -z "$target" ]] || [[ "$target" == "all" ]]; then
        echo "Error: Specify which database logs to show: gtfs, ties, or trapeze"
        exit 1
    fi

    local container=$(get_container $target)
    local target_upper=$(echo "$target" | tr '[:lower:]' '[:upper:]')

    echo "Showing logs for ${target_upper} database..."
    echo "Press Ctrl+C to stop"
    echo ""

    docker logs -f $container
}

reset_database() {
    local target=$1

    if [[ -z "$target" ]] || [[ "$target" == "all" ]]; then
        echo "Error: Specify which database to reset: gtfs, ties, or trapeze"
        echo "Warning: This will DELETE ALL DATA!"
        exit 1
    fi

    local container=$(get_container $target)
    local service=$(get_service $target)
    local user=$(get_user $target)
    local target_upper=$(echo "$target" | tr '[:lower:]' '[:upper:]')

    echo "⚠️  WARNING: This will DELETE ALL DATA in ${target_upper} database!"
    read -p "Are you sure? Type 'yes' to confirm: " confirm

    if [[ "$confirm" != "yes" ]]; then
        echo "Cancelled"
        exit 0
    fi

    echo "Stopping container..."
    docker-compose stop $service

    echo "Removing volume..."
    docker volume rm gtfs-static-stream_${target}-postgres-data || true

    echo "Starting container..."
    docker-compose up -d $service

    # Wait for database to be ready
    echo "Waiting for database to initialize..."
    sleep 5

    # Reload schema if Trapeze
    if [[ "$target" == "trapeze" ]]; then
        echo "Loading trapeze schema..."
        docker exec -i $container psql -U $user -d $target < database/trapeze-schema.sql > /dev/null
    fi

    echo ""
    echo "✓ ${target_upper} database reset complete"
}

show_help() {
    cat << EOF
PostgreSQL Database Management

Usage:
  ./db-manage.sh start [gtfs|ties|trapeze|all]    Start database(s)
  ./db-manage.sh stop [gtfs|ties|trapeze|all]     Stop database(s)
  ./db-manage.sh status                            Show status of all databases
  ./db-manage.sh connect [gtfs|ties|trapeze]      Connect to database
  ./db-manage.sh logs [gtfs|ties|trapeze]         Show database logs
  ./db-manage.sh reset [gtfs|ties|trapeze]        Reset database (DELETE ALL DATA)

Database Ports:
  GTFS:    localhost:5432
  TIES:    localhost:5433
  Trapeze: localhost:5434

Examples:
  ./db-manage.sh start all              # Start all databases
  ./db-manage.sh start trapeze          # Start only Trapeze database
  ./db-manage.sh connect trapeze        # Connect to Trapeze database
  ./db-manage.sh status                 # Show status

EOF
}

# Main
case "$CMD" in
    start)
        start_databases "$TARGET"
        ;;
    stop)
        stop_databases "$TARGET"
        ;;
    status)
        show_status
        ;;
    connect)
        connect_database "$TARGET"
        ;;
    logs)
        show_logs "$TARGET"
        ;;
    reset)
        reset_database "$TARGET"
        ;;
    help|--help|-h)
        show_help
        ;;
    *)
        echo "Unknown command: $CMD"
        echo ""
        show_help
        exit 1
        ;;
esac
