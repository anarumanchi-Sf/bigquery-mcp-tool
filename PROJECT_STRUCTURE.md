# Project Structure

```
bigquery-mcp-tool/
├── .gitignore                          # Git ignore rules (excludes credentials)
├── .mule/                              # Mule runtime metadata (auto-generated)
├── mule-artifact.json                  # Mule deployment descriptor
├── pom.xml                             # Maven configuration & dependencies
├── QUICKSTART.md                       # Quick start guide
├── README.md                           # Comprehensive documentation
├── PROJECT_STRUCTURE.md                # This file
├── test-mcp.sh                         # Test script for MCP endpoints
│
├── src/
│   └── main/
│       ├── mule/
│       │   └── bigquery-mcp-tool.xml   # Main Mule flow configuration
│       │       ├── HTTP Listener config
│       │       ├── BigQuery config
│       │       ├── mcp-server-flow     # Main MCP request handler
│       │       ├── list-tools-flow     # Returns available tools
│       │       ├── get-invoices-flow   # Parameter validation
│       │       └── build-and-execute-query-flow  # BigQuery execution
│       │
│       └── resources/
│           ├── config.yaml             # Application configuration
│           │   ├── BigQuery credentials
│           │   ├── HTTP listener settings
│           │   └── MCP server metadata
│           └── log4j2.xml              # Logging configuration
│
└── target/                             # Build output (auto-generated)
    ├── bigquery-mcp-tool-1.0.0-mule-application.jar
    └── classes/
```

## Key Files Description

### Configuration Files

#### [pom.xml](pom.xml)
- Maven project configuration
- Mule Runtime version: 4.11.5
- Java version: 17
- Dependencies:
  - HTTP Connector 1.11.3
  - BigQuery Connector 1.2.0
  - MCP Connector 1.2.0 (if available)

#### [mule-artifact.json](mule-artifact.json)
- Declares minimum Mule version (4.11.5)
- Specifies required product (MULE_EE)
- ClassLoader configuration

#### [config.yaml](src/main/resources/config.yaml)
- BigQuery connection details
  - Project ID: mulesoft-pre-sales-tools
  - Dataset: gcp_bigquery_1781109507
  - Table: invoices
  - Service account credentials (private key, key ID, email)
- HTTP listener settings
  - Host: 0.0.0.0
  - Port: 8081
- MCP metadata
  - Name: bigquery-invoices
  - Version: 1.0.0

### Mule Application Files

#### [src/main/mule/bigquery-mcp-tool.xml](src/main/mule/bigquery-mcp-tool.xml)

Main application flow with 4 sub-flows:

1. **mcp-server-flow**
   - Listens on `/mcp` endpoint
   - Parses JSON-RPC 2.0 requests
   - Routes to appropriate handler
   - Returns JSON-RPC responses
   - Global error handling

2. **list-tools-flow**
   - Responds to `tools/list` method
   - Returns tool definitions
   - Includes `get-invoices` tool schema

3. **get-invoices-flow**
   - Validates parameters (accountName or contractId required)
   - Extracts request arguments
   - Delegates to query builder

4. **build-and-execute-query-flow**
   - Constructs dynamic SQL query
   - Applies filters (case-insensitive LIKE for accountName, exact match for contractId)
   - Executes BigQuery query
   - Transforms results to JSON-RPC format
   - Handles BigQuery errors

### Testing & Documentation

#### [test-mcp.sh](test-mcp.sh)
Automated test script that verifies:
- Tools list endpoint
- Parameter validation
- Query execution with sample data

#### [QUICKSTART.md](QUICKSTART.md)
Step-by-step guide covering:
- Prerequisites verification
- Build process
- Application startup
- Testing
- Claude Desktop integration
- Troubleshooting

#### [README.md](README.md)
Comprehensive documentation including:
- Full requirements
- Architecture overview
- Configuration details
- API reference
- Integration guides
- Security considerations

## Build Output

### target/bigquery-mcp-tool-1.0.0-mule-application.jar
Deployable Mule application archive containing:
- Compiled flows
- Configuration files
- All dependencies
- Ready for deployment to:
  - Local Mule Runtime
  - Anypoint Studio
  - CloudHub
  - Runtime Fabric

## Data Flow

```
Claude Desktop
    ↓
HTTP POST /mcp (JSON-RPC 2.0)
    ↓
mcp-server-flow
    ├─→ tools/list → list-tools-flow → Tool definitions
    └─→ tools/call → get-invoices-flow
            ↓
        Parameter validation
            ↓
        build-and-execute-query-flow
            ↓
        SQL Query construction
            ↓
        BigQuery connector (JWT auth)
            ↓
        Google BigQuery API
            ↓
        Result transformation
            ↓
    JSON-RPC response
        ↓
    Claude Desktop
```

## Environment Requirements

- **Java:** 17 (LTS)
- **Maven:** 3.9+
- **Mule Runtime:** 4.11.5
- **Memory:** Minimum 2GB heap
- **Network:** Access to:
  - BigQuery API (googleapis.com)
  - Maven repositories (anypoint.mulesoft.com, repository.mulesoft.org)

## Port Usage

- **8081:** HTTP listener for MCP protocol
- **5678:** Mule management port (default)

## Credentials & Security

**Sensitive Files (NOT in Git):**
- `config.yaml` - Contains private key
- `*.log` - May contain query data
- `target/` - Build artifacts

**Protected via .gitignore:**
- Service account JSON files
- Local config overrides
- Build output
- IDE metadata

## Integration Points

### Claude Desktop
- Protocol: JSON-RPC 2.0 over HTTP
- Endpoint: http://localhost:8081/mcp
- Methods: `tools/list`, `tools/call`

### Google BigQuery
- Authentication: JWT (Service Account)
- Project: mulesoft-pre-sales-tools
- Dataset: gcp_bigquery_1781109507
- Table: invoices

## Extensibility

To add new tools:
1. Add tool definition in `list-tools-flow`
2. Add route case in `mcp-server-flow`
3. Create new flow for tool logic
4. Update documentation

To modify query logic:
- Edit DataWeave in `build-and-execute-query-flow`
- Adjust SQL generation logic
- Update error handling as needed

To change BigQuery connection:
- Update credentials in `config.yaml`
- Modify `BigQuery_Config` in XML if needed
- Test connection with test script
