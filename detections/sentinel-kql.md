# Microsoft Sentinel Detections (KQL)

Analytics-rule queries for the lab environment, mapped to MITRE ATT&CK. Paste into
**Sentinel -> Analytics -> Create -> Scheduled query rule**.

## T1110 - Azure AD brute force
10+ failed sign-ins for one account in 10 minutes.
```kql
SigninLogs
| where ResultType != "0"
| summarize failures = count(), apps = make_set(AppDisplayName)
    by UserPrincipalName, IPAddress, bin(TimeGenerated, 10m)
| where failures >= 10
| order by failures desc
```

## T1110 / T1078 - Successful sign-in after repeated failures
A possible cracked credential.
```kql
let failed =
    SigninLogs | where ResultType != "0"
    | summarize fails = count() by UserPrincipalName, bin(TimeGenerated, 15m);
SigninLogs
| where ResultType == "0"
| join kind=inner failed on UserPrincipalName
| where fails >= 5
| project TimeGenerated, UserPrincipalName, IPAddress, fails
```

## T1098 / T1078 - Privileged role assigned
Someone added to a directory role (e.g. Global Admin).
```kql
AuditLogs
| where OperationName == "Add member to role"
| extend role = tostring(TargetResources[0].displayName)
| extend actor = tostring(InitiatedBy.user.userPrincipalName)
| project TimeGenerated, actor, role, TargetResources
```

## T1562 - Network Security Group rule changed
Defense-evasion / exposure: a firewall rule was modified.
```kql
AzureActivity
| where OperationNameValue has "networkSecurityGroups/securityRules/write"
   or OperationNameValue has "networkSecurityGroups/write"
| where ActivityStatusValue == "Success"
| project TimeGenerated, Caller, OperationNameValue, ResourceGroup, _ResourceId
```

## T1530 - Mass Key Vault secret access
Bulk secret reads can indicate credential theft.
```kql
AzureDiagnostics
| where ResourceType == "VAULTS" and OperationName == "SecretGet"
| summarize reads = count() by CallerIPAddress, identity_claim_upn_s, bin(TimeGenerated, 5m)
| where reads >= 20
| order by reads desc
```

## T1078 - Risky / impossible-travel sign-in
Surface Entra ID Protection risk signals.
```kql
SigninLogs
| where RiskLevelDuringSignIn in ("high", "medium")
| project TimeGenerated, UserPrincipalName, IPAddress, Location, RiskLevelDuringSignIn, RiskState
```
