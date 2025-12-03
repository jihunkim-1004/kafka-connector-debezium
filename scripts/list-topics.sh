#!/bin/bash

# Kafka 토픽 목록 조회 스크립트

echo "======================================"
echo "📋 Kafka 토픽 목록"
echo "======================================"
echo ""

docker exec kafka kafka-topics --list --bootstrap-server kafka:29092

