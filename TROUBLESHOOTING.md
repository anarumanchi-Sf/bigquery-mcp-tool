# Troubleshooting Guide

## BigQuery Connection Issues

### Issue: "BigQuery authentication failed" or "Invalid JWT"

**Cause:** The private key format is incorrect or has line breaks.

**Solution:** The private key in `config.properties` must be on a single line with `\\n` escape sequences (double backslash).

**Verify your config.properties:**
```bash
grep "privateKey" src/main/resources/config.properties
```

Should look like:
```
bigquery.privateKey=-----BEGIN PRIVATE KEY-----\\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSi...\\n-----END PRIVATE KEY-----\\n
```

**Fix if needed:**
```bash
# Extract and format the private key from service account JSON
cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | \
  jq -r '.private_key' | \
  awk 'NF {sub(/\r/, ""); printf "%s\\\\n",$0;}'
```

Copy the output and update `bigquery.privateKey=` in config.properties.

### Issue: "Project not found" or "Access Denied"

**Causes:**
1. Wrong project ID
2. Service account doesn't have BigQuery access
3. Dataset/table doesn't exist

**Solutions:**

1. **Verify Project ID:**
   ```bash
   cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | jq -r '.project_id'
   ```
   Should match: `mulesoft-pre-sales-tools`

2. **Check Service Account Permissions:**
   The service account needs:
   - BigQuery Data Viewer
   - BigQuery Job User
   
   Verify in GCP Console:
   - Go to IAM & Admin → IAM
   - Find: `gcp-bigquery-1781109507@mulesoft-pre-sales-tools.iam.gserviceaccount.com`
   - Ensure roles are assigned

3. **Verify Dataset and Table:**
   ```bash
   # Use gcloud or BigQuery Console to check:
   # Project: mulesoft-pre-sales-tools
   # Dataset: gcp_bigquery_1781109507
   # Table: invoices
   ```

### Issue: "Connection timeout" or "Network error"

**Causes:**
- No internet connection
- Firewall blocking googleapis.com
- Proxy configuration needed

**Solutions:**

1. **Test Network Access:**
   ```bash
   curl -I https://bigquery.googleapis.com
   ```
   Should return HTTP 200 or 30x

2. **Check Proxy (if behind corporate firewall):**
   Add to `pom.xml` or Maven settings:
   ```xml
   <proxy>
     <id>corporate-proxy</id>
     <active>true</active>
     <protocol>http</protocol>
     <host>proxy.company.com</host>
     <port>8080</port>
   </proxy>
   ```

### Issue: "Invalid privateKeyId"

**Cause:** Wrong key ID or doesn't match the private key.

**Solution:**
```bash
# Extract correct privateKeyId from service account JSON
cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | jq -r '.private_key_id'
```

Update `config.properties`:
```
bigquery.privateKeyId=<value from above>
```

### Issue: "Issuer mismatch" or "Invalid service account"

**Cause:** Wrong service account email.

**Solution:**
```bash
# Extract correct email
cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | jq -r '.client_email'
```

Update `config.properties`:
```
bigquery.serviceAccountEmail=<value from above>
```

## Application Issues

### Issue: Port 8081 already in use

**Solution:**
```bash
# Find what's using port 8081
lsof -i :8081

# Kill the process
kill -9 <PID>

# Or change the port in config.properties
http.port=8082
```

### Issue: "Class not found" or "Connector not found"

**Cause:** Maven dependencies not downloaded.

**Solution:**
```bash
# Force update all dependencies
mvn clean install -U

# Clear local Maven cache if needed
rm -rf ~/.m2/repository/com/mulesoft
mvn clean package
```

### Issue: Application starts but queries fail

**Symptoms:** HTTP endpoint works, but BigQuery queries return errors.

**Debug Steps:**

1. **Check Logs:**
   ```bash
   tail -f target/mule-app.log
   ```

2. **Test BigQuery Connection Directly:**
   Use `gcloud` CLI:
   ```bash
   export GOOGLE_APPLICATION_CREDENTIALS=/Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json
   
   bq query --use_legacy_sql=false \
     'SELECT COUNT(*) FROM `mulesoft-pre-sales-tools.gcp_bigquery_1781109507.invoices`'
   ```

3. **Enable Debug Logging:**
   Edit `src/main/resources/log4j2.xml`:
   ```xml
   <AsyncLogger name="com.mulesoft.connectors.google.bigquery" level="DEBUG"/>
   <AsyncLogger name="org.mule.extension.bigquery" level="DEBUG"/>
   ```

## Testing Issues

### Issue: test-mcp.sh returns empty or error

**Debug:**
```bash
# Check if application is running
curl -I http://localhost:8081/mcp

# Test with verbose output
curl -v -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'
```

**Expected Response:**
```json
{
  "jsonrpc": "2.0",
  "id": 1,
  "result": {
    "tools": [...]
  }
}
```

### Issue: Claude Desktop not detecting MCP server

**Solutions:**

1. **Check Claude config syntax:**
   ```bash
   cat ~/Library/Application\ Support/Claude/claude_desktop_config.json | jq '.'
   ```
   Should parse without errors.

2. **Check Claude logs:**
   ```bash
   tail -f ~/Library/Logs/Claude/mcp*.log
   ```

3. **Restart both:**
   ```bash
   # Stop Mule app (Ctrl+C)
   # Quit Claude (Cmd+Q)
   
   # Start Mule first
   mvn mule:run
   
   # Wait for "DEPLOYED", then start Claude
   ```

## Data Issues

### Issue: Query returns no results but should have data

**Debug:**

1. **Check table has data:**
   ```bash
   # Using gcloud
   bq query --use_legacy_sql=false \
     'SELECT COUNT(*) FROM `mulesoft-pre-sales-tools.gcp_bigquery_1781109507.invoices`'
   ```

2. **Test query directly:**
   Go to BigQuery Console and run:
   ```sql
   SELECT * FROM `mulesoft-pre-sales-tools.gcp_bigquery_1781109507.invoices` LIMIT 10
   ```

3. **Check query logic:**
   The app uses case-insensitive LIKE for accountName:
   ```sql
   WHERE LOWER(account_name) LIKE '%searchterm%'
   ```

### Issue: Date fields return strange format

**Cause:** BigQuery DATE type needs conversion.

**Current handling:**
```dataweave
issuedDate: row.issued_date as String
```

If you see errors, the XML already converts dates to strings. Check the actual data type in BigQuery.

## Performance Issues

### Issue: Queries are very slow

**Causes:**
- Large dataset
- No indexes (BigQuery doesn't use traditional indexes)
- Complex WHERE clauses

**Solutions:**

1. **Add LIMIT to queries:**
   Edit `build-and-execute-query-flow` in XML:
   ```dataweave
   baseQuery ++ whereClause ++ " ORDER BY issued_date DESC LIMIT 100"
   ```

2. **Partition tables** (in BigQuery Console)

3. **Use caching:**
   BigQuery automatically caches results for 24 hours.

## Getting More Help

**Enable Full Debug Mode:**

1. Edit `src/main/resources/log4j2.xml`:
   ```xml
   <AsyncRoot level="DEBUG">
   ```

2. Rebuild and run:
   ```bash
   mvn clean package && mvn mule:run
   ```

3. Check full logs:
   ```bash
   tail -f target/mule-app.log
   ```

**Collect diagnostic info:**
```bash
#!/bin/bash
echo "=== Environment ==="
java -version
mvn -version
echo ""

echo "=== Config Check ==="
grep -v "privateKey" src/main/resources/config.properties
echo ""

echo "=== Service Account ==="
cat /Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json | jq '{project_id, client_email, private_key_id}'
echo ""

echo "=== Port Check ==="
lsof -i :8081
echo ""

echo "=== Recent Logs ==="
tail -50 target/mule-app.log
```

Save this as `diagnose.sh`, make executable, and run:
```bash
chmod +x diagnose.sh
./diagnose.sh > diagnostic-output.txt
```
