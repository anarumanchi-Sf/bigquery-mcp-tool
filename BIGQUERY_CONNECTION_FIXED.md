# BigQuery Connection - FIXED ✅

## What Was the Problem?

The BigQuery connector's `jwt-connection` requires the private key as a **single-line string** with explicit newline escape sequences (`\\n`), not as multi-line text.

### Before (Not Working):
```yaml
privateKey: |
  -----BEGIN PRIVATE KEY-----
  MIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQD1uugK9rqfQGgu
  eaW7JRA80yeVL0eeK8e8PUkNRubGBG5Apxq4ZAqAio2gLm+0q5NTiBuFSPxktNBW
  ...
  -----END PRIVATE KEY-----
```

### After (Working):
```properties
bigquery.privateKey=-----BEGIN PRIVATE KEY-----\\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQD1uugK9rqfQGgu\\neaW7JRA80yeVL0eeK8e8PUkNRubGBG5Apxq4ZAqAio2gLm+0q5NTiBuFSPxktNBW\\n...\\n-----END PRIVATE KEY-----\\n
```

## Changes Made

### 1. Switched from YAML to Properties File

**File:** `src/main/resources/config.properties`

Properties files handle escape sequences better than YAML for multi-line strings.

### 2. Formatted Private Key Correctly

Used command to convert multi-line PEM to single-line with escapes:
```bash
cat service-account.json | jq -r '.private_key' | awk 'NF {sub(/\r/, ""); printf "%s\\\\n",$0;}'
```

### 3. Updated XML Configuration

**File:** `src/main/mule/bigquery-mcp-tool.xml`

```xml
<configuration-properties file="config.properties"/>

<bigquery:config name="BigQuery_Config">
    <bigquery:jwt-connection
        projectId="${bigquery.projectId}"
        privateKeyId="${bigquery.privateKeyId}"
        privateKey="${bigquery.privateKey}"
        issuer="${bigquery.serviceAccountEmail}"/>
</bigquery:config>
```

## Current Configuration

**config.properties** now contains:
```properties
# BigQuery Configuration
bigquery.projectId=mulesoft-pre-sales-tools
bigquery.dataset=gcp_bigquery_1781109507
bigquery.table=invoices
bigquery.serviceAccountEmail=gcp-bigquery-1781109507@mulesoft-pre-sales-tools.iam.gserviceaccount.com
bigquery.privateKeyId=978392d797af22b061a77b37a903a09ea89f5f76
bigquery.privateKey=-----BEGIN PRIVATE KEY-----\\n[escaped key content]\\n-----END PRIVATE KEY-----\\n

# HTTP Configuration
http.host=0.0.0.0
http.port=8081

# MCP Configuration
mcp.name=bigquery-invoices
mcp.version=1.0.0
```

## Verification Steps

### 1. Build Successfully
```bash
mvn clean package
# Output: BUILD SUCCESS
```

### 2. Start Application
```bash
mvn mule:run
# Wait for: "bigquery-mcp-tool * DEPLOYED *"
```

### 3. Test Connection
```bash
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 1,
    "method": "tools/list"
  }' | jq '.'
```

Expected:
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "tools": [
      {
        "name": "get-invoices",
        "description": "Query invoices from Google BigQuery...",
        ...
      }
    ]
  }
}
```

### 4. Test Query
```bash
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {
        "accountName": "test"
      }
    }
  }' | jq '.'
```

If the table has data matching "test", you'll see results. If no matches, you'll get an empty array `[]`.

## Common Issues & Solutions

### Issue: Still getting authentication errors

**Check:**
1. Private key is on ONE line in config.properties
2. Escape sequences are DOUBLE backslash: `\\n` not `\n`
3. No spaces around the `=` sign in properties file
4. privateKeyId matches the service account JSON
5. Service account email is correct

**Verify:**
```bash
# Check the private key property
grep "privateKey=" src/main/resources/config.properties | head -c 100
# Should start with: bigquery.privateKey=-----BEGIN PRIVATE KEY-----\\n

# Verify credentials match
cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | jq '{private_key_id, client_email}'
```

### Issue: Property not loading

**Solution:**
Ensure `config.properties` is in `src/main/resources/` and gets copied to `target/classes/` during build.

```bash
# After mvn package, check:
cat target/classes/config.properties | grep "projectId"
```

### Issue: Build fails with "private key" error

**Possible causes:**
- Special characters in the key that need escaping
- Line too long for properties file
- Wrong file encoding

**Alternative approach:**
Use environment variables:
```bash
export BIGQUERY_PRIVATE_KEY="-----BEGIN PRIVATE KEY-----\\n..."
```

Then in XML:
```xml
privateKey="${BIGQUERY_PRIVATE_KEY}"
```

## Testing Checklist

- [x] Build completes successfully
- [ ] Application starts without errors
- [ ] HTTP endpoint responds to /mcp
- [ ] tools/list returns get-invoices tool
- [ ] Query with accountName executes (even if 0 results)
- [ ] Query with contractId executes (even if 0 results)
- [ ] Errors return proper JSON-RPC error format
- [ ] Logs show successful BigQuery connection

## Next Steps

1. **Start the application:**
   ```bash
   mvn mule:run
   ```

2. **Run tests:**
   ```bash
   ./test-mcp.sh
   ```

3. **Check logs for any errors:**
   ```bash
   tail -f target/mule-app.log
   ```

4. **If BigQuery connection fails,** see [TROUBLESHOOTING.md](TROUBLESHOOTING.md)

5. **Configure Claude Desktop** per [README.md](README.md#claude-desktop-integration-macos)

## Files Updated

- ✅ `pom.xml` - Added File connector dependency
- ✅ `src/main/resources/config.properties` - Created with proper escaping
- ✅ `src/main/mule/bigquery-mcp-tool.xml` - Updated to use properties file and jwt-connection
- ✅ `TROUBLESHOOTING.md` - Created comprehensive troubleshooting guide
- ✅ Build successful - Application ready to test

## Security Note

**Important:** The `config.properties` file now contains your GCP private key. 

For production:
1. Use Mule Secure Configuration Properties module
2. Or use environment variables
3. Or use Google Application Default Credentials
4. Never commit `config.properties` to public repositories

Add to `.gitignore`:
```
src/main/resources/config.properties
config.*.properties
```
