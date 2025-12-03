-- 테스트용 테이블 생성
USE testdb;

-- 사용자 테이블
CREATE TABLE IF NOT EXISTS users (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- 주문 테이블
CREATE TABLE IF NOT EXISTS orders (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    user_id BIGINT NOT NULL,
    product_name VARCHAR(255) NOT NULL,
    quantity INT NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    status VARCHAR(50) DEFAULT 'PENDING',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id)
);

-- 초기 데이터 삽입
INSERT INTO users (username, email) VALUES 
    ('홍길동', 'hong@example.com'),
    ('김철수', 'kim@example.com'),
    ('이영희', 'lee@example.com');

INSERT INTO orders (user_id, product_name, quantity, price, status) VALUES 
    (1, '노트북', 1, 1500000.00, 'COMPLETED'),
    (2, '마우스', 2, 35000.00, 'PENDING'),
    (3, '키보드', 1, 89000.00, 'SHIPPED');

-- Debezium 유저에게 필요한 모든 권한 부여
-- RELOAD: 스냅샷 수행 시 테이블 잠금에 필요
-- REPLICATION SLAVE/CLIENT: binlog 읽기에 필요
-- SELECT: 테이블 데이터 읽기에 필요
GRANT SELECT, RELOAD, SHOW DATABASES, REPLICATION SLAVE, REPLICATION CLIENT ON *.* TO 'debezium'@'%';
FLUSH PRIVILEGES;

