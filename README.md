# Kafka Connector + Debezium CDC 환경

MySQL 데이터베이스의 변경사항을 Debezium을 통해 Kafka로 스트리밍하는 Docker 환경입니다.

## 🏗️ 아키텍처

```
┌─────────────┐     ┌─────────────────┐     ┌─────────────┐
│   MySQL     │────▶│ Kafka Connect   │────▶│    Kafka    │
│  (Source)   │     │   (Debezium)    │     │  (Broker)   │
└─────────────┘     └─────────────────┘     └─────────────┘
                                                   │
                                                   ▼
                                           ┌─────────────┐
                                           │  Kafka UI   │
                                           │ (모니터링)   │
                                           └─────────────┘
```

## 📦 구성 요소

| 서비스 | 포트 | 설명 |
|--------|------|------|
| Zookeeper | 2181 | Kafka 클러스터 관리 |
| Kafka | 9092, 29092 | 메시지 브로커 |
| Kafka UI | 8080 | Kafka 모니터링 UI |
| MySQL | 3306 | 소스 데이터베이스 |
| Kafka Connect | 8083 | Debezium 커넥터 |

## 🚀 빠른 시작

### 1. 환경 시작

```bash
# Docker Compose 실행
docker-compose up -d

# 모든 서비스가 정상적으로 시작될 때까지 대기 (약 1-2분)
docker-compose ps
```

### 2. Debezium 커넥터 등록

```bash
# 스크립트 실행 권한 부여
chmod +x scripts/*.sh

# 커넥터 등록
./scripts/register-connector.sh
```

또는 직접 curl 명령어로 등록:

```bash
curl -X POST \
    -H "Content-Type: application/json" \
    --data @connectors/register-mysql-connector.json \
    http://localhost:8083/connectors
```

### 3. 토픽 확인

```bash
# Kafka 토픽 목록 확인
./scripts/list-topics.sh
```

생성되는 토픽:
- `mysql.testdb.users` - users 테이블 변경 이벤트
- `mysql.testdb.orders` - orders 테이블 변경 이벤트
- `schema-changes.testdb` - 스키마 변경 이벤트

### 4. 메시지 소비

```bash
# users 테이블 메시지 소비
./scripts/consume-messages.sh mysql.testdb.users

# orders 테이블 메시지 소비
./scripts/consume-messages.sh mysql.testdb.orders
```

### 5. CDC 테스트

새 터미널에서 MySQL에 접속하여 데이터를 변경해보세요:

```bash
# MySQL 접속
docker exec -it mysql mysql -udebezium -pdebezium testdb

# 데이터 추가
INSERT INTO users (username, email) VALUES ('박지성', 'park@example.com');

# 데이터 수정
UPDATE users SET email = 'hong_updated@example.com' WHERE username = '홍길동';

# 데이터 삭제
DELETE FROM users WHERE username = '박지성';
```

메시지 소비 터미널에서 변경 이벤트가 실시간으로 출력되는 것을 확인할 수 있습니다.

## 🌐 웹 UI 접근

- **Kafka UI**: http://localhost:8080
  - 토픽, 메시지, 커넥터 상태 확인 가능

## 📝 주요 명령어

### 환경 관리

```bash
# 시작
docker-compose up -d

# 중지
docker-compose down

# 중지 및 볼륨 삭제 (데이터 초기화)
docker-compose down -v

# 로그 확인
docker-compose logs -f kafka-connect
```

### 커넥터 관리

```bash
# 커넥터 상태 확인
./scripts/check-status.sh

# 커넥터 목록
curl http://localhost:8083/connectors

# 커넥터 상태
curl http://localhost:8083/connectors/mysql-connector/status

# 커넥터 삭제
curl -X DELETE http://localhost:8083/connectors/mysql-connector

# 커넥터 재시작
curl -X POST http://localhost:8083/connectors/mysql-connector/restart
```

## ⚙️ 커넥터 설정

`connectors/register-mysql-connector.json` 파일에서 설정을 수정할 수 있습니다.

### 주요 설정 항목

| 설정 | 설명 |
|------|------|
| `database.hostname` | MySQL 호스트 |
| `database.port` | MySQL 포트 |
| `database.user` | MySQL 사용자 |
| `database.password` | MySQL 비밀번호 |
| `topic.prefix` | Kafka 토픽 접두사 |
| `database.include.list` | 모니터링할 데이터베이스 |
| `table.include.list` | 모니터링할 테이블 |

### SMT (Single Message Transform)

현재 설정에서는 `ExtractNewRecordState` SMT를 사용하여 메시지를 간결하게 변환합니다:

- `before/after` 구조 대신 변경 후 상태만 전송
- 삭제 이벤트에 `__deleted` 필드 추가
- `__op`, `__table`, `__source_ts_ms` 필드 추가

## 📁 프로젝트 구조

```
.
├── docker-compose.yml          # Docker Compose 설정
├── connectors/
│   └── register-mysql-connector.json  # Debezium 커넥터 설정
├── init-db/
│   └── 01-init.sql             # MySQL 초기화 스크립트
├── scripts/
│   ├── register-connector.sh   # 커넥터 등록
│   ├── check-status.sh         # 상태 확인
│   ├── consume-messages.sh     # 메시지 소비
│   └── list-topics.sh          # 토픽 목록
└── README.md
```

## 🔧 문제 해결

### 커넥터가 등록되지 않는 경우

```bash
# Kafka Connect 로그 확인
docker-compose logs kafka-connect

# Kafka Connect 재시작
docker-compose restart kafka-connect
```

### MySQL 연결 오류

```bash
# MySQL 상태 확인
docker-compose logs mysql

# MySQL 접속 테스트
docker exec -it mysql mysql -udebezium -pdebezium -e "SHOW DATABASES;"
```

### 토픽이 생성되지 않는 경우

```bash
# 커넥터 상태 확인
curl http://localhost:8083/connectors/mysql-connector/status | jq '.'

# Kafka Connect 로그에서 오류 확인
docker-compose logs -f kafka-connect | grep -i error
```

## 📚 참고 자료

- [Debezium Documentation](https://debezium.io/documentation/)
- [Debezium MySQL Connector](https://debezium.io/documentation/reference/connectors/mysql.html)
- [Kafka Connect REST API](https://docs.confluent.io/platform/current/connect/references/restapi.html)

