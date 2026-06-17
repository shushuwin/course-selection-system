#!/usr/bin/env bash
set -Eeuo pipefail

# One-command Linux deployment for the RuoYi teaching affairs project.
# Run from the project root:
#   sudo bash scripts/deploy-linux.sh
#
# Common overrides:
#   APP_DOMAIN=example.com DB_PASSWORD='change-me' TOKEN_SECRET='change-me' sudo -E bash scripts/deploy-linux.sh
#   INSTALL_DEPS=0 INIT_DB=0 sudo -E bash scripts/deploy-linux.sh

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

APP_NAME="${APP_NAME:-ruoyi-edu}"
APP_USER="${APP_USER:-ruoyi}"
APP_HOME="${APP_HOME:-/opt/${APP_NAME}}"
BACKEND_DIR="${BACKEND_DIR:-${APP_HOME}/backend}"
FRONTEND_DIR="${FRONTEND_DIR:-${APP_HOME}/frontend}"
CONFIG_DIR="${CONFIG_DIR:-/etc/${APP_NAME}}"
LOG_DIR="${LOG_DIR:-/var/log/${APP_NAME}}"
UPLOAD_DIR="${UPLOAD_DIR:-/var/lib/${APP_NAME}/uploadPath}"

SERVER_PORT="${SERVER_PORT:-8080}"
NGINX_PORT="${NGINX_PORT:-80}"
APP_DOMAIN="${APP_DOMAIN:-_}"

DB_HOST="${DB_HOST:-127.0.0.1}"
DB_PORT="${DB_PORT:-3306}"
DB_NAME="${DB_NAME:-ry-vue}"
DB_USER="${DB_USER:-ruoyi}"
DB_PASSWORD="${DB_PASSWORD:-}"
MYSQL_ROOT_PASSWORD="${MYSQL_ROOT_PASSWORD:-}"

REDIS_HOST="${REDIS_HOST:-127.0.0.1}"
REDIS_PORT="${REDIS_PORT:-6379}"
REDIS_DATABASE="${REDIS_DATABASE:-0}"
REDIS_PASSWORD="${REDIS_PASSWORD:-}"

INSTALL_DEPS="${INSTALL_DEPS:-1}"
USE_LOCAL_DB="${USE_LOCAL_DB:-1}"
USE_LOCAL_REDIS="${USE_LOCAL_REDIS:-1}"
INIT_DB="${INIT_DB:-auto}"
REINIT_DB="${REINIT_DB:-0}"

SPRINGDOC_ENABLED="${SPRINGDOC_ENABLED:-false}"
SWAGGER_UI_ENABLED="${SWAGGER_UI_ENABLED:-false}"
JAVA_OPTS="${JAVA_OPTS:--Xms256m -Xmx1024m -XX:MetaspaceSize=128m -XX:MaxMetaspaceSize=512m}"

log() {
  printf '[deploy] %s\n' "$*"
}

die() {
  printf '[deploy][ERROR] %s\n' "$*" >&2
  exit 1
}

require_root() {
  [[ "${EUID}" -eq 0 ]] || die "Run as root: sudo bash scripts/deploy-linux.sh"
}

require_project_root() {
  [[ -f "${PROJECT_ROOT}/pom.xml" ]] || die "pom.xml not found. Run this script from the project repository."
  [[ -f "${PROJECT_ROOT}/ruoyi-ui/package.json" ]] || die "ruoyi-ui/package.json not found."
  [[ -f "${PROJECT_ROOT}/sql/ry_20260417.sql" ]] || die "SQL scripts are missing."
}

random_secret() {
  if command -v openssl >/dev/null 2>&1; then
    openssl rand -base64 36 | tr -d '\n' | tr '/+' 'Aa'
  else
    tr -dc 'A-Za-z0-9' </dev/urandom | head -c 48
  fi
}

sql_quote() {
  local value="${1//\\/\\\\}"
  value="${value//\'/\'\'}"
  printf "'%s'" "${value}"
}

sql_ident() {
  local value="${1//\`/\`\`}"
  printf '`%s`' "${value}"
}

env_kv() {
  printf '%s=%q\n' "$1" "$2"
}

install_packages() {
  [[ "${INSTALL_DEPS}" == "1" ]] || {
    log "Skipping dependency installation because INSTALL_DEPS=0."
    return
  }

  log "Installing system dependencies."
  if command -v apt-get >/dev/null 2>&1; then
    export DEBIAN_FRONTEND=noninteractive
    apt-get update
    apt-get install -y openjdk-17-jdk maven nginx redis-server mysql-server curl rsync nodejs npm
  elif command -v dnf >/dev/null 2>&1; then
    dnf install -y java-17-openjdk-devel maven nginx redis mysql-server curl rsync nodejs npm
  elif command -v yum >/dev/null 2>&1; then
    yum install -y java-17-openjdk-devel maven nginx redis mysql-server curl rsync nodejs npm
  else
    die "Unsupported Linux distribution. Install JDK 17, Maven, Node/npm, MySQL, Redis, Nginx manually, then rerun with INSTALL_DEPS=0."
  fi
}

enable_service_if_present() {
  local service_name="$1"
  if systemctl list-unit-files "${service_name}.service" >/dev/null 2>&1; then
    systemctl enable --now "${service_name}" >/dev/null 2>&1 || true
  fi
}

start_infra_services() {
  if [[ "${USE_LOCAL_DB}" == "1" ]]; then
    enable_service_if_present mysql
    enable_service_if_present mysqld
    enable_service_if_present mariadb
  fi

  if [[ "${USE_LOCAL_REDIS}" == "1" ]]; then
    enable_service_if_present redis-server
    enable_service_if_present redis
  fi

  enable_service_if_present nginx
}

check_commands() {
  command -v java >/dev/null 2>&1 || die "java not found."
  command -v mvn >/dev/null 2>&1 || die "mvn not found."
  command -v npm >/dev/null 2>&1 || die "npm not found."
  command -v nginx >/dev/null 2>&1 || die "nginx not found."

  if [[ "${INIT_DB}" != "0" || "${USE_LOCAL_DB}" == "1" ]]; then
    command -v mysql >/dev/null 2>&1 || die "mysql client not found."
  fi
}

create_app_user_and_dirs() {
  if ! id -u "${APP_USER}" >/dev/null 2>&1; then
    useradd --system --home-dir "${APP_HOME}" --shell /usr/sbin/nologin "${APP_USER}"
  fi

  install -d -m 0755 "${APP_HOME}" "${BACKEND_DIR}" "${FRONTEND_DIR}" "${CONFIG_DIR}" "${LOG_DIR}" "${UPLOAD_DIR}"
  chown -R "${APP_USER}:${APP_USER}" "${APP_HOME}" "${LOG_DIR}" "$(dirname "${UPLOAD_DIR}")"
  chmod 0700 "${CONFIG_DIR}"
}

write_env_file() {
  if [[ -z "${DB_PASSWORD}" ]]; then
    DB_PASSWORD="$(random_secret)"
  fi
  if [[ -z "${TOKEN_SECRET:-}" ]]; then
    TOKEN_SECRET="$(random_secret)"
  fi

  local db_url="jdbc:mysql://${DB_HOST}:${DB_PORT}/${DB_NAME}?useUnicode=true&characterEncoding=utf8&zeroDateTimeBehavior=convertToNull&useSSL=false&serverTimezone=GMT%2B8&allowMultiQueries=true&generateSimpleParameterMetadata=true"

  {
    env_kv APP_NAME "${APP_NAME}"
    env_kv APP_HOME "${APP_HOME}"
    env_kv APP_JAR "${BACKEND_DIR}/ruoyi-admin.jar"
    env_kv JAVA_BIN "$(command -v java)"
    env_kv JAVA_OPTS "${JAVA_OPTS}"
    env_kv SERVER_PORT "${SERVER_PORT}"
    env_kv UPLOAD_DIR "${UPLOAD_DIR}"
    env_kv TOKEN_SECRET "${TOKEN_SECRET}"
    env_kv DB_URL "${db_url}"
    env_kv DB_HOST "${DB_HOST}"
    env_kv DB_PORT "${DB_PORT}"
    env_kv DB_NAME "${DB_NAME}"
    env_kv DB_USER "${DB_USER}"
    env_kv DB_PASSWORD "${DB_PASSWORD}"
    env_kv REDIS_HOST "${REDIS_HOST}"
    env_kv REDIS_PORT "${REDIS_PORT}"
    env_kv REDIS_DATABASE "${REDIS_DATABASE}"
    env_kv REDIS_PASSWORD "${REDIS_PASSWORD}"
    env_kv SPRINGDOC_ENABLED "${SPRINGDOC_ENABLED}"
    env_kv SWAGGER_UI_ENABLED "${SWAGGER_UI_ENABLED}"
  } >"${CONFIG_DIR}/${APP_NAME}.env"
  chmod 0600 "${CONFIG_DIR}/${APP_NAME}.env"
}

mysql_admin() {
  local cmd=(mysql --default-character-set=utf8mb4)
  if [[ -n "${MYSQL_ROOT_PASSWORD}" ]]; then
    cmd+=(-uroot "-p${MYSQL_ROOT_PASSWORD}")
  else
    cmd+=(-uroot)
  fi
  "${cmd[@]}" "$@"
}

mysql_app() {
  mysql --default-character-set=utf8mb4 \
    --host="${DB_HOST}" --port="${DB_PORT}" \
    --user="${DB_USER}" --password="${DB_PASSWORD}" \
    --database="${DB_NAME}" "$@"
}

prepare_database() {
  [[ "${INIT_DB}" != "0" ]] || {
    log "Skipping database initialization because INIT_DB=0."
    return
  }

  local db_ident
  db_ident="$(sql_ident "${DB_NAME}")"
  local user_q pass_q localhost_q loopback_q
  user_q="$(sql_quote "${DB_USER}")"
  pass_q="$(sql_quote "${DB_PASSWORD}")"
  localhost_q="$(sql_quote "localhost")"
  loopback_q="$(sql_quote "127.0.0.1")"

  if [[ "${USE_LOCAL_DB}" == "1" && "${DB_HOST}" =~ ^(127\.0\.0\.1|localhost)$ ]]; then
    log "Creating database and local application user if needed."
    mysql_admin <<SQL
create database if not exists ${db_ident} default character set utf8mb4 collate utf8mb4_general_ci;
create user if not exists ${user_q}@${localhost_q} identified by ${pass_q};
create user if not exists ${user_q}@${loopback_q} identified by ${pass_q};
alter user ${user_q}@${localhost_q} identified by ${pass_q};
alter user ${user_q}@${loopback_q} identified by ${pass_q};
grant all privileges on ${db_ident}.* to ${user_q}@${localhost_q};
grant all privileges on ${db_ident}.* to ${user_q}@${loopback_q};
flush privileges;
SQL
  else
    log "Using external database ${DB_HOST}:${DB_PORT}/${DB_NAME}; create DB/user manually if this test fails."
  fi

  local table_count
  table_count="$(mysql_app --batch --skip-column-names --execute="select count(*) from information_schema.tables where table_schema = '${DB_NAME}' and table_name in ('sys_user', 'edu_term');" 2>/dev/null || printf '0')"

  if [[ "${REINIT_DB}" == "1" || "${INIT_DB}" == "1" || "${table_count}" -lt 2 ]]; then
    log "Importing base SQL data. This may reset existing project tables if REINIT_DB=1."
    mysql_app <"${PROJECT_ROOT}/sql/ry_20260417.sql"
    mysql_app <"${PROJECT_ROOT}/sql/quartz.sql"
    mysql_app <"${PROJECT_ROOT}/sql/edu_tables.sql"
    mysql_app <"${PROJECT_ROOT}/sql/menu_init.sql"
    mysql_app <"${PROJECT_ROOT}/sql/seed_data.sql"
  else
    log "Database already looks initialized; skipping full SQL import."
  fi

  log "Applying idempotent menu patch for credit-rule permissions."
  mysql_app <<'SQL'
insert into sys_menu(menu_id, menu_name, parent_id, order_num, path, component, query, is_frame, is_cache, menu_type, visible, status, perms, icon, create_by, create_time, update_by, update_time, remark) values
(3014, '学分规则', 3001, 5, 'creditRule', 'edu/creditRule/index', '', 1, 0, 'C', '0', '0', 'edu:credit:list', 'chart', 'admin', sysdate(), '', null, ''),
(3045, '学分规则新增', 3014, 1, '', '', '', 1, 0, 'F', '0', '0', 'edu:credit:add', '#', 'admin', sysdate(), '', null, ''),
(3046, '学分规则修改', 3014, 2, '', '', '', 1, 0, 'F', '0', '0', 'edu:credit:edit', '#', 'admin', sysdate(), '', null, ''),
(3047, '学分规则删除', 3014, 3, '', '', '', 1, 0, 'F', '0', '0', 'edu:credit:remove', '#', 'admin', sysdate(), '', null, '')
on duplicate key update menu_name = values(menu_name), parent_id = values(parent_id), order_num = values(order_num), path = values(path), component = values(component), perms = values(perms), icon = values(icon), status = values(status), visible = values(visible), update_by = 'admin', update_time = sysdate();
insert ignore into sys_role_menu(role_id, menu_id) values (1,3014),(1,3045),(1,3046),(1,3047);
SQL
}

build_backend() {
  log "Building backend jar."
  (cd "${PROJECT_ROOT}" && mvn -B clean package -DskipTests)
  install -m 0644 "${PROJECT_ROOT}/ruoyi-admin/target/ruoyi-admin.jar" "${BACKEND_DIR}/ruoyi-admin.jar"
  chown "${APP_USER}:${APP_USER}" "${BACKEND_DIR}/ruoyi-admin.jar"
}

build_frontend() {
  log "Building frontend dist."
  (cd "${PROJECT_ROOT}/ruoyi-ui" && npm install && NODE_OPTIONS=--openssl-legacy-provider npm run build:prod)
  rsync -a --delete "${PROJECT_ROOT}/ruoyi-ui/dist/" "${FRONTEND_DIR}/"
  chown -R "${APP_USER}:${APP_USER}" "${FRONTEND_DIR}"
}

write_backend_runner() {
  cat >"${BACKEND_DIR}/run-backend.sh" <<EOF
#!/usr/bin/env bash
set -Eeuo pipefail
set -a
source "${CONFIG_DIR}/${APP_NAME}.env"
set +a

args=(
  "--server.port=\${SERVER_PORT}"
  "--ruoyi.profile=\${UPLOAD_DIR}"
  "--token.secret=\${TOKEN_SECRET}"
  "--spring.datasource.druid.master.url=\${DB_URL}"
  "--spring.datasource.druid.master.username=\${DB_USER}"
  "--spring.datasource.druid.master.password=\${DB_PASSWORD}"
  "--spring.data.redis.host=\${REDIS_HOST}"
  "--spring.data.redis.port=\${REDIS_PORT}"
  "--spring.data.redis.database=\${REDIS_DATABASE}"
  "--spring.data.redis.password=\${REDIS_PASSWORD}"
  "--springdoc.api-docs.enabled=\${SPRINGDOC_ENABLED}"
  "--springdoc.swagger-ui.enabled=\${SWAGGER_UI_ENABLED}"
)

exec "\${JAVA_BIN}" \${JAVA_OPTS} -jar "\${APP_JAR}" "\${args[@]}"
EOF
  chmod 0755 "${BACKEND_DIR}/run-backend.sh"
  chown "${APP_USER}:${APP_USER}" "${BACKEND_DIR}/run-backend.sh"
}

write_systemd_service() {
  cat >"/etc/systemd/system/${APP_NAME}.service" <<EOF
[Unit]
Description=RuoYi Teaching Affairs Backend
After=network.target mysql.service mysqld.service mariadb.service redis-server.service redis.service

[Service]
Type=simple
User=${APP_USER}
Group=${APP_USER}
WorkingDirectory=${BACKEND_DIR}
ExecStart=${BACKEND_DIR}/run-backend.sh
Restart=always
RestartSec=5
SuccessExitStatus=143
StandardOutput=append:${LOG_DIR}/backend.out.log
StandardError=append:${LOG_DIR}/backend.err.log

[Install]
WantedBy=multi-user.target
EOF

  systemctl daemon-reload
  systemctl enable --now "${APP_NAME}.service"
}

write_nginx_config() {
  local nginx_conf="/etc/nginx/conf.d/${APP_NAME}.conf"
  if [[ -e /etc/nginx/sites-enabled/default ]]; then
    rm -f /etc/nginx/sites-enabled/default
  fi

  cat >"${nginx_conf}" <<EOF
server {
    listen ${NGINX_PORT};
    server_name ${APP_DOMAIN};

    root ${FRONTEND_DIR};
    index index.html;

    client_max_body_size 20m;
    gzip on;
    gzip_static on;
    gzip_types text/plain text/css application/json application/javascript application/xml image/svg+xml;

    location / {
        try_files \$uri \$uri/ /index.html;
    }

    location /prod-api/ {
        proxy_pass http://127.0.0.1:${SERVER_PORT}/;
        proxy_set_header Host \$host;
        proxy_set_header X-Real-IP \$remote_addr;
        proxy_set_header X-Forwarded-For \$proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto \$scheme;
        proxy_connect_timeout 60s;
        proxy_read_timeout 120s;
    }
}
EOF

  nginx -t
  systemctl enable --now nginx >/dev/null 2>&1 || true
  systemctl reload nginx || systemctl restart nginx
}

smoke_test() {
  log "Running smoke checks."
  sleep 3
  systemctl --no-pager --full status "${APP_NAME}.service" >/dev/null || {
    journalctl -u "${APP_NAME}.service" -n 80 --no-pager || true
    die "Backend service failed to start."
  }

  curl -fsS "http://127.0.0.1:${SERVER_PORT}/captchaImage" >/dev/null || die "Backend smoke check failed."
  curl -fsS "http://127.0.0.1:${NGINX_PORT}/" | grep -Eq 'static/|<div id="app">' || die "Frontend/Nginx smoke check failed."
}

print_summary() {
  local public_host="${APP_DOMAIN}"
  if [[ "${public_host}" == "_" ]]; then
    public_host="SERVER_IP"
  fi

  cat <<EOF

Deployment complete.

Frontend:  http://${public_host}:${NGINX_PORT}
Backend:   http://127.0.0.1:${SERVER_PORT}
Service:   systemctl status ${APP_NAME}
Logs:      journalctl -u ${APP_NAME} -f
Config:    ${CONFIG_DIR}/${APP_NAME}.env
Nginx:     /etc/nginx/conf.d/${APP_NAME}.conf

Default demo accounts after fresh DB import:
  admin / 123456
  teacher: 0101 / 123456
  student: 1101 / 123456

Important: ${CONFIG_DIR}/${APP_NAME}.env contains generated secrets. Back it up securely.
EOF
}

main() {
  require_root
  require_project_root
  install_packages
  start_infra_services
  check_commands
  create_app_user_and_dirs
  write_env_file
  prepare_database
  build_backend
  build_frontend
  write_backend_runner
  write_systemd_service
  write_nginx_config
  smoke_test
  print_summary
}

main "$@"
