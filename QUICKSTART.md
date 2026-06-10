# Quick Start Guide

## Prerequisites Check

```bash
# Verify Java 17
java -version
# Expected: openjdk version "17.x.x"

# Verify Maven 3.9+
mvn -version
# Expected: Apache Maven 3.9.x or higher

# Verify service account file exists
ls -la /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json
```

## Step 1: Build the Project

```bash
cd /Users/anarumanchi/Documents/projects/Salute-big-query-mcp-tool
mvn clean package
```

Expected output:
```
[INFO] BUILD SUCCESS
[INFO] Building zip: .../target/bigquery-mcp-tool-1.0.0-mule-application.jar
```

## Step 2: Start the Application

```bash
mvn mule:run
```

Wait for:
```
**********************************************************************
*              - - + APPLICATION + - -            *  - - + STATUS + - - *
**********************************************************************
* bigquery-mcp-tool                               * DEPLOYED           *
**********************************************************************
```

## Step 3: Test the MCP Server

In a new terminal:

```bash
./test-mcp.sh
```

Or manually:

```bash
# List tools
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/list"
  }' | jq '.'

# Query invoices
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {
        "accountName": "Acme"
      }
    }
  }' | jq '.'
```

## Step 4: Configure Claude Desktop

### Edit Claude Config

```bash
nano ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

### Add Configuration

```json
{
  "mcpServers": {
    "bigquery-invoices": {
      "command": "curl",
      "args": [
        "-X", "POST",
        "http://localhost:8081/mcp",
        "-H", "Content-Type: application/json",
        "-d", "@-"
      ],
      "env": {}
    }
  }
}
```

### Restart Claude Desktop

1. Quit Claude Desktop (Cmd+Q)
2. Reopen Claude Desktop
3. Look for the 🔌 icon in the bottom toolbar

## Step 5: Use in Claude

Try these prompts:

```
Show me invoices for "Global Corp"
```

```
Find invoice with contract ID "CONTRACT-123"
```

```
Get all invoices for account "Tech Solutions"
```

## Troubleshooting

### Application won't start

```bash
# Check if port 8081 is already in use
lsof -i :8081

# Kill process if needed
kill -9 <PID>
```

### BigQuery connection fails

```bash
# Verify service account file
cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | jq '.'

# Check config.yaml has correct credentials
cat src/main/resources/config.yaml | grep privateKeyId
```

### Claude Desktop not showing tool

```bash
# Check Claude logs
tail -f ~/Library/Logs/Claude/mcp*.log

# Verify MCP endpoint is responding
curl http://localhost:8081/mcp -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

## Stopping the Application

In the terminal running `mvn mule:run`:
- Press `Ctrl+C`

Or:
```bash
# Find and kill the process
ps aux | grep mule
kill <PID>
```

## Next Steps

- See [README.md](README.md) for detailed documentation
- Modify [config.yaml](src/main/resources/config.yaml) to change settings
- Check [bigquery-mcp-tool.xml](src/main/mule/bigquery-mcp-tool.xml) for flow logic
- Review [test-mcp.sh](test-mcp.sh) for more test examples
