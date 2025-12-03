#!/bin/bash

# 커넥터 상태 확인 스크립트

CONNECT_HOST=${CONNECT_HOST:-localhost}
CONNECT_PORT=${CONNECT_PORT:-8083}

echo "======================================"
echo "🔍 Kafka Connect 상태 확인"
echo "======================================"
echo ""

echo "📋 등록된 커넥터 목록:"
curl -s http://${CONNECT_HOST}:${CONNECT_PORT}/connectors | jq '.'
echo ""

echo "📊 MySQL 커넥터 상태:"
curl -s http://${CONNECT_HOST}:${CONNECT_PORT}/connectors/mysql-connector/status | jq '.'
echo ""

echo "🔌 설치된 커넥터 플러그인:"
curl -s http://${CONNECT_HOST}:${CONNECT_PORT}/connector-plugins | jq '.[].class'

