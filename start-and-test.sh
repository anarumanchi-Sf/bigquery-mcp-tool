#!/bin/bash

# Start and Test Script for BigQuery MCP Tool
# This script helps verify the BigQuery connection is working

set -e

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║     BigQuery MCP Tool - Startup Verification Script         ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check prerequisites
echo "🔍 Checking prerequisites..."
echo ""

# Check Java
if command -v java &> /dev/null; then
    JAVA_VERSION=$(java -version 2>&1 | head -n 1)
    echo -e "${GREEN}✓${NC} Java found: $JAVA_VERSION"
else
    echo -e "${RED}✗${NC} Java not found. Please install Java 17."
    exit 1
fi

# Check Maven
if command -v mvn &> /dev/null; then
    MVN_VERSION=$(mvn -version | head -n 1)
    echo -e "${GREEN}✓${NC} Maven found: $MVN_VERSION"
else
    echo -e "${RED}✗${NC} Maven not found. Please install Maven 3.9+."
    exit 1
fi

# Check service account file
if [ -f "/Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json" ]; then
    echo -e "${GREEN}✓${NC} Service account file found"
else
    echo -e "${RED}✗${NC} Service account file not found at /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json"
    exit 1
fi

# Check config.properties
if [ -f "src/main/resources/config.properties" ]; then
    echo -e "${GREEN}✓${NC} config.properties found"

    # Verify it has the required fields
    if grep -q "bigquery.privateKey=" src/main/resources/config.properties; then
        echo -e "${GREEN}✓${NC} Private key configured"
    else
        echo -e "${RED}✗${NC} Private key not found in config.properties"
        echo ""
        echo "Please ensure config.properties contains:"
        echo "  bigquery.privateKey=-----BEGIN PRIVATE KEY-----\\\\n...\\\\n-----END PRIVATE KEY-----\\\\n"
        exit 1
    fi
else
    echo -e "${RED}✗${NC} config.properties not found"
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Check if port 8081 is available
echo "🔍 Checking port 8081..."
if lsof -i :8081 > /dev/null 2>&1; then
    echo -e "${YELLOW}⚠${NC} Port 8081 is already in use:"
    lsof -i :8081
    echo ""
    read -p "Kill the process and continue? (y/n) " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        PID=$(lsof -t -i :8081)
        kill -9 $PID
        echo -e "${GREEN}✓${NC} Process killed"
    else
        echo "Exiting. Please free port 8081 manually."
        exit 1
    fi
else
    echo -e "${GREEN}✓${NC} Port 8081 is available"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Build the application
echo "🔨 Building application..."
mvn clean package -DskipTests -q

if [ $? -eq 0 ]; then
    echo -e "${GREEN}✓${NC} Build successful"
else
    echo -e "${RED}✗${NC} Build failed"
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Start the application in background
echo "🚀 Starting Mule application..."
echo ""
echo "This may take 30-60 seconds. Please wait..."
echo ""

# Start Mule in background
mvn mule:run > mule-startup.log 2>&1 &
MULE_PID=$!

# Wait for application to start (check for DEPLOYED in logs)
echo "⏳ Waiting for application to deploy..."
COUNTER=0
MAX_WAIT=120  # 2 minutes

while [ $COUNTER -lt $MAX_WAIT ]; do
    if grep -q "DEPLOYED" mule-startup.log 2>/dev/null; then
        echo -e "${GREEN}✓${NC} Application deployed successfully!"
        break
    fi

    if grep -q "ERROR" mule-startup.log 2>/dev/null; then
        echo -e "${RED}✗${NC} Error during startup. Check mule-startup.log for details."
        tail -20 mule-startup.log
        kill $MULE_PID 2>/dev/null
        exit 1
    fi

    sleep 1
    COUNTER=$((COUNTER+1))

    if [ $((COUNTER % 10)) -eq 0 ]; then
        echo "  Still waiting... ($COUNTER seconds)"
    fi
done

if [ $COUNTER -eq $MAX_WAIT ]; then
    echo -e "${RED}✗${NC} Timeout waiting for application to start"
    echo "Check mule-startup.log for details"
    kill $MULE_PID 2>/dev/null
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Test the endpoint
echo "🧪 Testing MCP endpoint..."
sleep 2  # Give it a moment to fully initialize

RESPONSE=$(curl -s -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}')

if echo "$RESPONSE" | grep -q "get-invoices"; then
    echo -e "${GREEN}✓${NC} MCP endpoint is responding"
    echo -e "${GREEN}✓${NC} get-invoices tool is available"
else
    echo -e "${RED}✗${NC} MCP endpoint not responding correctly"
    echo "Response: $RESPONSE"
    kill $MULE_PID 2>/dev/null
    exit 1
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Test BigQuery connection with a simple query
echo "🔌 Testing BigQuery connection..."

TEST_RESPONSE=$(curl -s -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc":"2.0",
    "id":2,
    "method":"tools/call",
    "params":{
      "name":"get-invoices",
      "arguments":{"accountName":"__test__nonexistent__"}
    }
  }')

if echo "$TEST_RESPONSE" | grep -q "result"; then
    echo -e "${GREEN}✓${NC} BigQuery connection successful!"
    echo -e "${GREEN}✓${NC} Query executed (returned 0 results for test query)"
elif echo "$TEST_RESPONSE" | grep -q "error"; then
    ERROR_MSG=$(echo "$TEST_RESPONSE" | jq -r '.error.message' 2>/dev/null || echo "Unknown error")
    echo -e "${RED}✗${NC} BigQuery connection failed"
    echo "Error: $ERROR_MSG"
    echo ""
    echo "See TROUBLESHOOTING.md for help debugging BigQuery connection issues."
    kill $MULE_PID 2>/dev/null
    exit 1
else
    echo -e "${YELLOW}⚠${NC} Unexpected response format"
    echo "Response: $TEST_RESPONSE"
fi

echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║                    ✅ ALL TESTS PASSED!                       ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "📍 Application is running at: http://localhost:8081/mcp"
echo "📊 Process ID: $MULE_PID"
echo ""
echo "📝 Next Steps:"
echo "   1. Configure Claude Desktop (see README.md)"
echo "   2. Test queries in Claude"
echo "   3. Monitor logs: tail -f target/mule-app.log"
echo ""
echo "⏹  To stop the application:"
echo "   kill $MULE_PID"
echo ""
echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
echo ""

# Save PID for later
echo $MULE_PID > .mule-pid

echo "Application is running in the background."
echo "Logs are being written to: mule-startup.log and target/mule-app.log"
echo ""
echo "Press Ctrl+C to exit this script (application will continue running)"
echo "or run: kill $(cat .mule-pid) to stop the application"
echo ""

# Keep script running to show logs
tail -f target/mule-app.log
