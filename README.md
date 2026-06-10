# BigQuery MCP Tool for MuleSoft

A MuleSoft MCP (Model Context Protocol) tool that connects to Google BigQuery using the native MuleSoft BigQuery connector and exposes invoice querying capabilities.

## Prerequisites

- **Java 17** - Required for Mule Runtime 4.11.5
- **Maven 3.9+** - For building the project
- **Mule Runtime 4.11.5** - Latest stable version
- **GCP Service Account** - JSON file at `/Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json`

## Project Details

### Runtime & Dependencies

- **Mule Runtime:** 4.11.5 (latest stable)
- **Java Version:** 17
- **Maven Mule Plugin:** 4.3.0
- **Connectors:**
  - MCP Connector: 1.2.0
  - Google BigQuery Connector: 1.2.0
  - HTTP Connector: 1.11.3
  - Secure Configuration Properties: 1.2.7

### BigQuery Configuration

- **GCP Project:** mulesoft-pre-sales-tools
- **Dataset:** gcp_bigquery_1781109507
- **Table:** invoices
- **Service Account Email:** gcp-bigquery-1781109507@mulesoft-pre-sales-tools.iam.gserviceaccount.com
- **Authentication:** JWT-based authentication using private key from service account

### Table Schema

| Column | Type | Description |
|--------|------|-------------|
| invoice_number | STRING | Unique invoice identifier |
| account_name | STRING | Customer account name |
| contract_id | STRING | Associated contract ID |
| amount | NUMERIC | Invoice amount |
| issued_date | DATE | Date invoice was issued |
| due_date | DATE | Payment due date |
| payment_status | STRING | Payment status |
| region | STRING | Geographic region |
| owner_email | STRING | Account owner email |

## Building the Project

```bash
# Clean and package
mvn clean package

# The build creates: target/bigquery-mcp-tool-1.0.0-mule-application.jar
```

**Build Success Confirmation:**
```
[INFO] Building zip: .../target/bigquery-mcp-tool-1.0.0-mule-application.jar
[INFO] BUILD SUCCESS
```

## Running the Application

### Option 1: Maven (Recommended for Development)

```bash
mvn mule:run
```

The MCP server will start on `http://localhost:8081/mcp`

### Option 2: Anypoint Studio

1. Import project as existing Maven project
2. Right-click project → Run As → Mule Application

### Option 3: Standalone Mule Runtime

```bash
# Deploy to Mule Runtime
cp target/bigquery-mcp-tool-1.0.0.jar $MULE_HOME/apps/
```

## MCP Tool Usage

### Available Tool: get-invoices

Query invoices from BigQuery with optional filters.

**Parameters:**
- `accountName` (string, optional): Case-insensitive partial match on account name
- `contractId` (string, optional): Exact match on contract ID

**Note:** At least one parameter is required.

**Returns:**
JSON array of invoices with fields: `invoiceNumber`, `accountName`, `contractId`, `amount`, `issuedDate`, `dueDate`, `paymentStatus`, `region`, `ownerEmail`

### Quick Test Script

A test script is provided for easy testing:

```bash
./test-mcp.sh
```

This script tests:
1. List available tools
2. Invalid request (no parameters)
3. Query with accountName parameter

### Manual Testing with curl

```bash
# List available tools
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/list"
  }'

# Query by account name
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
  }'

# Query by contract ID
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 3,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {
        "contractId": "CONTRACT-123"
      }
    }
  }'

# Query by both (AND condition)
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 4,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {
        "accountName": "Acme",
        "contractId": "CONTRACT-123"
      }
    }
  }'
```

## Claude Desktop Integration (macOS)

### Step 1: Start the MuleSoft Application

```bash
cd /Users/anarumanchi/Documents/projects/Salute-big-query-mcp-tool
mvn mule:run
```

Keep this terminal window open. Wait for the message: "Application started successfully"

### Step 2: Configure Claude Desktop

Edit the Claude Desktop MCP configuration file:

```bash
nano ~/Library/Application\ Support/Claude/claude_desktop_config.json
```

Add the BigQuery MCP server configuration:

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

**Note:** If you already have other MCP servers configured, add the `bigquery-invoices` entry to the existing `mcpServers` object.

### Step 3: Restart Claude Desktop

1. Quit Claude Desktop completely (Cmd+Q)
2. Reopen Claude Desktop
3. Check the MCP icon (🔌) in the bottom toolbar to verify the connection

### Step 4: Use in Claude

You can now query invoices directly in Claude:

```
Show me all invoices for account "Global Corp"
```

```
Find invoices with contract ID "CONTRACT-ABC-123"
```

```
Get invoices for "Tech Solutions" with contract "CONTRACT-XYZ-456"
```

## Troubleshooting

### Connection Issues

1. **Verify Mule is running:**
   ```bash
   curl http://localhost:8081/mcp -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
   ```

2. **Check logs:**
   ```bash
   tail -f target/mule-app.log
   ```

3. **Verify service account file exists:**
   ```bash
   ls -la /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json
   ```

### BigQuery Errors

- **Authentication Failed:** Verify the service account JSON file path in [config.yaml](src/main/resources/config.yaml)
- **Permission Denied:** Ensure the service account has BigQuery Data Viewer role
- **Dataset Not Found:** Verify project ID and dataset name are correct

### Build Issues

```bash
# Clear Maven cache and rebuild
mvn clean install -U

# Check Java version
java -version  # Should show Java 17

# Verify Maven settings
mvn -version   # Should show Maven 3.9+
```

### Claude Desktop Not Showing Tool

1. Check Claude Desktop logs:
   ```bash
   tail -f ~/Library/Logs/Claude/mcp*.log
   ```

2. Verify JSON syntax in `claude_desktop_config.json`
3. Ensure Mule app is running before starting Claude Desktop
4. Try running the curl test commands above to verify the endpoint works

## Project Structure

```
bigquery-mcp-tool/
├── pom.xml                          # Maven configuration
├── mule-artifact.json               # Mule deployment descriptor
├── src/
│   └── main/
│       ├── mule/
│       │   └── bigquery-mcp-tool.xml   # Main Mule flow configuration
│       └── resources/
│           ├── config.yaml          # Application configuration
│           └── log4j2.xml          # Logging configuration
└── README.md                        # This file
```

## Configuration Files

### [config.yaml](src/main/resources/config.yaml)

Contains all configurable properties:
- BigQuery connection details (project ID, dataset, table, service account credentials)
- HTTP listener settings
- MCP server metadata

**Important:** The `privateKey` and `privateKeyId` are extracted from the GCP service account JSON file. These credentials are embedded in the config.yaml for simplicity. For production deployments, consider using Mule Secure Configuration Properties.

### [pom.xml](pom.xml)

Maven project configuration with all required dependencies and stable connector versions.

## Security Notes

- Service account JSON files are excluded from Git via `.gitignore`
- **Warning:** The `config.yaml` file contains the private key and should NOT be committed to public repositories
- Add `config.yaml` to `.gitignore` for production use
- Never commit GCP credentials to version control
- Use environment-specific configuration files for different environments
- For production deployments, use Mule Secure Configuration Properties module to encrypt sensitive data
- Consider using environment variables or external secret management systems

## Support & Documentation

- [MuleSoft BigQuery Connector Documentation](https://docs.mulesoft.com/bigquery-connector/latest/)
- [MCP Protocol Specification](https://spec.modelcontextprotocol.io/)
- [Mule Runtime 4.11 Documentation](https://docs.mulesoft.com/mule-runtime/4.11/)

## License

MIT License - See LICENSE file for details
