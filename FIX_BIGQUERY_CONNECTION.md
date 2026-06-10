# BigQuery Connection Fix

## Problem
The BigQuery connector's `jwt-connection` requires the private key as a single-line string, but we have it in multi-line PEM format.

## Solutions

### Option 1: Convert Private Key to Single Line (Recommended)

The private key needs to be on a single line with `\n` literals instead of actual newlines.

```properties
bigquery.privateKey=-----BEGIN PRIVATE KEY-----\nMIIEvAIBADANBgkqhkiG9w0BAQEFAASCBKYwggSiAgEAAoIBAQD1uugK9rqfQGgu\neaW7JRA80yeVL0eeK8e8PUkNRubGBG5Apxq4ZAqAio2gLm+0q5NTiBuFSPxktNBW\n7TnXaTVSXIMmIjN5kXyF22qB1xg6RGZ16l7I2WlpGv7vT1Y75Zqlaa/LKm3sZKt/\n9jyolaMEFUqZgOBUyy2qn+l25g81Zp9mlsF4/UARg12Y5UUVE6tZpTvY7LeHDkWL\n22JlicgiDwK6UjXuRP4wy9lZ17TAbFemoNqgRj0brnAL3zqdVTBWlE5oIW+sO6M9\nFlgagpW4DoTg3Q/vCRhEf9KAjsqp8gJEha7FI2Iqp1XC1U3hwdZgzlIXV3sw+SPN\nUEiH/2XhAgMBAAECggEAKXcvvuHhngvtSKJocAsSEWGEVW1UBYHXw5EH6cCkIpgO\nzsQkAyeGiihXO8d6PB+Tzc2y7yvgw1Grsm93ij0LrWlFDENLMmF1hNUAxQY55WMz\ncwRomDXvzreqe1GE+LiG/xC1hHAVeoWGVyKDG+OcTY0WOI8By+05OIihidnKiTUC\nWntz99jarvqPkd2Fn0fUfhcqHoWscHmjORO0hmXQ84IQBtodFJU1gZ9G4EfIVyXl\n1cRUkmWxVfMW+0rn3xhV8YnutWKTs/HJ7ZeBuklLjTqfDNOkRxNHKpyNFmeUqt9t\nFWl5SqMUTU19+5G2WV3VhDVhfqIEbbF57FYVtvvr/QKBgQD+y2f/5wHWDpws8ArL\nZjbgx06qh1XqOKYvHPh9mCknaPUMjdkFSLufQbp6TeA7pWfqpl8E4pBEgrfEkeM6\nKGsi90dgCQVjC5iMCFpPStgckcTUF7J71ZJxtc6bu5wuC6EeTp3qADCUjMS1TQnb\nZELTna29HbpTHyMe6roCLTaZGwKBgQD25IWTc4u7rvAFJ0/ZtTfFOeU6N8iAujUq\n8wsK5wSmhp0znKvXNSTD3ZKTNfFkzkwj868E1OBcvxpAMnsnLymvzwSzrrvpSmuh\nL4/zwDO/fGWCOUJB0BfCUKkecPMA7w5W37FmRjmAFVYthq1VNJjY6JtwMRDl3xi4\nDzGxcDSIswKBgGxNZ6J1vekQAsBzNBNrGi6HaV/A8PsDI1hpVxKDqBKRYX/5l2LQ\nnLfAB5TPH14bG8W4/DCmYS5N5fEPFef1oDyXoWYnz3tfRXNYZZLIvH3AVErW284Z\nZQsifXTi1SsZVF3+is8ZT40FHOP3oBX6UxGCN4Roa3fDh3kvyur77vY7AoGAIRwy\ngbzML4ZdcAN+pO61pQCHqlAS1piiSrk/cN3cdMy2xlYrgXgCDzZm0tE4J1G3SlcC\n0L4PvMBwL83VUEL17zrvIX28e6PcXUh4oLLU/cgcAOPW6+aRWSDiHU/+dtCYdrQX\nIWUnjvLNlNtr4XJlUSmYtuoNnxZVRVHcUzR+BxsCgYAqGtobyGal78i9FP07XWXT\nkd5l6xaPXPgqM0tQaPn5MkRAb7nUNwIMo1XJO5pc1dtOjusMc8XCn/Xgf9Bkyvcv\ndMXHWLZQpCO3lDegThSEEL/CTKQMDWpmj+Cvg2Gc6tNXSz18uywZmRwwiCn5fidP\nkpGj9UigtV75/3Mu9pf0hg==\n-----END PRIVATE KEY-----
```

### Option 2: Use Google Application Default Credentials (Simplest)

If you set the GOOGLE_APPLICATION_CREDENTIALS environment variable, BigQuery can use default credentials:

```bash
export GOOGLE_APPLICATION_CREDENTIALS=/Users/anarumanchi/Downloads/gcp-bigquery-1781109507.json
```

Then use:
```xml
<bigquery:config name="BigQuery_Config">
    <bigquery:default-connection projectId="${bigquery.projectId}"/>
</bigquery:config>
```

### Option 3: OAuth2 Connection (Production Use)

For production, consider using OAuth2 instead of JWT.

## Recommended Fix

Use Option 1 with the single-line private key in config.properties file.
