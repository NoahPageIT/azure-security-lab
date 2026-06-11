# Azure Security Hardening Checklist

A practical baseline aligned to the Microsoft Cloud Security Benchmark and CIS Azure.
The Bicep in this repo enforces the items marked **[IaC]**.

## Identity & Access
- [ ] Enforce **MFA** for all users (Conditional Access)
- [ ] Block legacy authentication protocols
- [ ] Use **RBAC** with least privilege; avoid subscription-Owner sprawl
- [ ] Enable **Privileged Identity Management (PIM)** for just-in-time admin
- [ ] Review Global Administrators (keep <= 5, break-glass account excluded)

## Network
- [ ] **[IaC]** Deny RDP (3389) and SSH (22) from the internet via NSG
- [ ] Default-deny inbound; allow only required ports from known ranges
- [ ] Use Private Endpoints for PaaS (Storage, Key Vault) - no public exposure
- [ ] Enable Azure DDoS protection on production VNets

## Data Protection
- [ ] **[IaC]** Storage: HTTPS-only, TLS 1.2 min, no public blob access
- [ ] **[IaC]** Storage: disable shared-key auth (force Entra ID)
- [ ] **[IaC]** Key Vault: RBAC, soft-delete, purge protection
- [ ] Encrypt with customer-managed keys where required

## Logging & Monitoring
- [ ] **[IaC]** Central **Log Analytics** workspace (90-day retention)
- [ ] **[IaC]** Diagnostic settings shipping resource logs to the workspace
- [ ] Send Entra ID sign-in/audit logs to Sentinel
- [ ] Deploy the [Sentinel detections](detections/sentinel-kql.md)

## Threat Protection
- [ ] **[IaC]** Enable **Microsoft Defender for Cloud** plans (Servers, Storage, Key Vault, ARM, Containers)
- [ ] Turn on Defender for Cloud auto-provisioning of the monitoring agent
- [ ] Triage Secure Score recommendations weekly

## Governance
- [ ] Apply **Azure Policy** to deny non-compliant resources (e.g. public storage)
- [ ] Tag resources (owner, environment, data classification)
- [ ] Enable resource locks on critical resources
