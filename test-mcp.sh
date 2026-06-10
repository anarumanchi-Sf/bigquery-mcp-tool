#!/bin/bash

# Test script for BigQuery MCP Tool
# Make sure the Mule application is running before executing this script

BASE_URL="http://localhost:8081/mcp"

echo "Testing BigQuery MCP Tool..."
echo "=============================="
echo ""

# Test 1: List Tools
echo "1. Testing tools/list..."
curl -s -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/list"
  }' | jq '.'

echo ""
echo "=============================="
echo ""

# Test 2: Query without parameters (should fail)
echo "2. Testing get-invoices without parameters (expected to fail)..."
curl -s -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {}
    }
  }' | jq '.'

echo ""
echo "=============================="
echo ""

# Test 3: Query by account name
echo "3. Testing get-invoices with accountName..."
curl -s -X POST $BASE_URL \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 3,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {
        "accountName": "test"
      }
    }
  }' | jq '.'

echo ""
echo "=============================="
echo "Tests completed!"
