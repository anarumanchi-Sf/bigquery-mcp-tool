# Deployment Checklist

## ✅ Pre-Deployment Verification

### 1. Environment Setup
- [ ] Java 17 installed: `java -version`
- [ ] Maven 3.9+ installed: `mvn -version`
- [ ] Service account JSON file exists at: `/Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json`

### 2. Build Verification
- [x] Project builds successfully: `mvn clean package`
- [x] JAR created: `target/bigquery-mcp-tool-1.0.0-mule-application.jar` (19 MB)
- [x] No compilation errors
- [x] All dependencies resolved

### 3. Configuration Review
- [x] BigQuery credentials configured in `config.yaml`
- [x] HTTP listener port: 8081
- [x] Project ID: mulesoft-pre-sales-tools
- [x] Dataset: gcp_bigquery_1781109507
- [x] Table: invoices

### 4. Code Quality
- [x] XML flows validated
- [x] DataWeave scripts syntactically correct
- [x] Error handlers implemented
- [x] Logging configured

## 🚀 Deployment Steps

### Step 1: Start Application
```bash
cd /Users/anarumanchi/Documents/projects/Salute-big-query-mcp-tool
mvn mule:run
```

Wait for:
```
* bigquery-mcp-tool                               * DEPLOYED           *
```

### Step 2: Verify Endpoints
```bash
# Test tools/list
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/list"}'

# Expected: JSON response with get-invoices tool definition
```

### Step 3: Test Query
```bash
# Run test script
./test-mcp.sh

# Or manual test
curl -X POST http://localhost:8081/mcp \
  -H "Content-Type: application/json" \
  -d '{
    "jsonrpc": "2.0",
    "id": 2,
    "method": "tools/call",
    "params": {
      "name": "get-invoices",
      "arguments": {"accountName": "test"}
    }
  }'
```

### Step 4: Claude Desktop Integration

1. **Edit config:**
   ```bash
   nano ~/Library/Application\ Support/Claude/claude_desktop_config.json
   ```

2. **Add entry:**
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
         ]
       }
     }
   }
   ```

3. **Restart Claude Desktop** (Cmd+Q, then reopen)

4. **Verify:** Look for 🔌 icon in Claude Desktop

### Step 5: Functional Testing

Test in Claude Desktop:
```
Query: "Show me all invoices for account 'Acme Corp'"
Expected: Returns invoice data or empty array

Query: "Find invoice with contract ID 'CONTRACT-123'"
Expected: Returns matching invoice or empty array

Query: "Get invoices for Tech Solutions"
Expected: Case-insensitive search results
```

## 🔍 Post-Deployment Validation

### Health Checks
- [ ] HTTP endpoint responds: `curl http://localhost:8081/mcp`
- [ ] BigQuery connection successful (check logs)
- [ ] No error messages in console
- [ ] Memory usage normal (< 1GB)

### Monitoring
```bash
# Watch application logs
tail -f target/mule-app.log

# Monitor memory
ps aux | grep mule

# Check port
lsof -i :8081
```

## 🐛 Troubleshooting

### Issue: Port 8081 in use
```bash
lsof -i :8081
kill -9 <PID>
```

### Issue: BigQuery authentication fails
- Verify privateKeyId in config.yaml
- Check service account has BigQuery Data Viewer role
- Ensure project ID is correct

### Issue: Claude Desktop doesn't show tool
- Check Claude logs: `~/Library/Logs/Claude/mcp*.log`
- Verify JSON syntax in config
- Ensure Mule app is running
- Restart Claude Desktop

### Issue: Build fails
```bash
# Clear cache and rebuild
mvn clean install -U
rm -rf ~/.m2/repository/com/mulesoft/mcp
mvn clean package
```

## 📊 Success Criteria

- [x] Application builds without errors
- [ ] Application starts successfully
- [ ] MCP endpoints respond correctly
- [ ] BigQuery queries execute successfully
- [ ] Claude Desktop integration works
- [ ] Test queries return expected results

## 🔐 Security Checklist

- [x] Service account credentials not in Git
- [ ] config.yaml excluded from public repos (add to .gitignore)
- [x] Private key stored securely
- [ ] Network access restricted to necessary IPs
- [ ] HTTPS enabled for production (HTTP ok for local dev)

## 📝 Documentation

- [x] README.md - Complete setup guide
- [x] QUICKSTART.md - Quick start instructions
- [x] PROJECT_STRUCTURE.md - Architecture overview
- [x] DEPLOYMENT_CHECKLIST.md - This file
- [x] test-mcp.sh - Automated tests

## 🎯 Production Readiness

For production deployment, consider:
- [ ] Use Mule Secure Configuration Properties
- [ ] Enable HTTPS/TLS
- [ ] Set up monitoring and alerting
- [ ] Configure log aggregation
- [ ] Implement rate limiting
- [ ] Set up CI/CD pipeline
- [ ] Document disaster recovery procedures
- [ ] Perform load testing

---

**Project:** BigQuery MCP Tool for MuleSoft  
**Version:** 1.0.0  
**Runtime:** Mule 4.11.5  
**Java:** 17  
**Status:** ✅ Ready for Testing
