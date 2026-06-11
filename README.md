# ☁️ Azure Cloud Security Lab

A **security-as-code** lab for Microsoft Azure: deploy a secure-by-default environment with **Bicep (Infrastructure-as-Code)**, turn on **Microsoft Defender for Cloud**, ship logs to **Sentinel**, and detect attacks with **KQL analytics rules** mapped to MITRE ATT&CK.

Aligned to the **AZ-500** (Azure Security Engineer) and **SC-200** (Security Operations Analyst) skill sets - the cloud half of a modern SOC.

> No click-ops. The environment, its security controls, and its detections are all defined as code, reviewable in Git, and deployable with one command.

## What's here
| Path | What it is |
|------|------------|
| `bicep/main.bicep` | Secure baseline: Log Analytics, hardened Storage + Key Vault, deny-by-default NSG, diagnostics |
| `bicep/defender.bicep` | Enables Microsoft Defender for Cloud plans (subscription scope) |
| `detections/sentinel-kql.md` | Sentinel analytics-rule queries (KQL) mapped to ATT&CK |
| `hardening-checklist.md` | Azure security baseline (CSB / CIS aligned) |

## Secure-by-default, enforced in IaC
The Bicep doesn't just create resources - it bakes in controls:
- **Storage**: HTTPS-only, TLS 1.2 minimum, no public blob access, **shared-key auth disabled** (Entra ID only), public network access denied
- **Key Vault**: RBAC authorization, soft-delete + **purge protection**, private
- **NSG**: explicit deny for RDP/SSH from the internet
- **Logging**: central Log Analytics workspace with diagnostics wired in

## Detections (KQL -> Sentinel)
Brute force, cracked-credential, privileged role assignment, NSG tampering, mass Key Vault access, and risky sign-ins - each query mapped to a MITRE technique. See [detections/sentinel-kql.md](detections/sentinel-kql.md).

## Deploy
```bash
# Resource-group baseline
az group create -n soc-lab-rg -l eastus
az deployment group create -g soc-lab-rg -f bicep/main.bicep -p adminObjectId=$(az ad signed-in-user show --query id -o tsv)

# Subscription-level Defender plans
az deployment sub create -l eastus -f bicep/defender.bicep
```
Lint the templates with `az bicep build -f bicep/main.bicep`.

> A free Azure account covers the lab; Defender for Cloud and some services bill beyond free limits, so tear down with `az group delete -n soc-lab-rg` when done.

## Companion projects
The on-prem half of this SOC: [Argus SIEM](https://github.com/NoahPageIT/argus-siem) - [Splunk SOC Lab](https://github.com/NoahPageIT/splunk-soc-lab) - [Sigma Detections](https://github.com/NoahPageIT/sigma-detections) - [Purple Team Lab](https://github.com/NoahPageIT/purple-team-lab).

*Security engineering for Azure. Deploy only to subscriptions you own.*
