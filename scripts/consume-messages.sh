#!/bin/bash

# Kafka 토픽 메시지 소비 스크립트

TOPIC=${1:-mysql.testdb.users}

echo "======================================"
echo "📨 토픽 메시지 소비: $TOPIC"
echo "======================================"
echo "(Ctrl+C로 종료)"
echo ""

docker exec -it kafka kafka-console-consumer \
    --bootstrap-server kafka:29092 \
    --topic $TOPIC \
    --from-beginning \
    --property print.key=true \
    --property key.separator=" | "

