#!/bin/bash

# Debezium MySQL 커넥터 등록 스크립트

CONNECT_HOST=${CONNECT_HOST:-localhost}
CONNECT_PORT=${CONNECT_PORT:-8083}

echo "⏳ Kafka Connect가 준비될 때까지 대기 중..."

# Kafka Connect가 준비될 때까지 대기
while true; do
    response=$(curl -s -o /dev/null -w "%{http_code}" http://${CONNECT_HOST}:${CONNECT_PORT}/connectors)
    if [ "$response" = "200" ]; then
        echo "✅ Kafka Connect가 준비되었습니다!"
        break
    fi
    echo "   대기 중... (응답 코드: $response)"
    sleep 5
done

echo ""
echo "📝 MySQL 커넥터 등록 중..."

# 커넥터 등록
curl -X POST \
    -H "Content-Type: application/json" \
    --data @connectors/register-mysql-connector.json \
    http://${CONNECT_HOST}:${CONNECT_PORT}/connectors

echo ""
echo ""
echo "✅ 커넥터 등록 완료!"
echo ""

# 등록된 커넥터 확인
echo "📋 등록된 커넥터 목록:"
curl -s http://${CONNECT_HOST}:${CONNECT_PORT}/connectors | jq '.'

echo ""
echo "📊 커넥터 상태 확인:"
sleep 3
curl -s http://${CONNECT_HOST}:${CONNECT_PORT}/connectors/mysql-connector/status | jq '.'

