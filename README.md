# Azure SOC Honeypot | Terraform & Microsoft Sentinel

## Project Overview

After completing my first Azure SOC honeypot through the Azure Portal, I wanted to revisit the project and challenge myself by automating the infrastructure using Terraform.

My main goal with this project was to gain hands-on experience with Terraform and develop a better understanding of Infrastructure as Code (IaC). Rather than simply recreating the honeypot, I wanted to learn how to organize Terraform configurations, manage resource dependencies, automate deployments and troubleshoot infrastructure issues.

I automated the deployment of Azure networking, a Windows virtual machine, guest OS configuration, centralized log collection, Microsoft Sentinel and an interactive attack map.

The environment recorded over **22,000 failed authentication events** during the deployment, which I analyzed using Kusto Query Language (KQL).

### Project Results

- 19 resources automatically provisioned using Terraform.
- 22,017 recorded failed authentication events.
- 41 estimated unique source IP addresses observed during monitoring.
- Automated Windows configuration and security log collection.
- Geographic visualization through Microsoft Sentinel.

## Architecture

![Azure SOC Honeypot Architecture](screenshots/Azure-SOC-Honeypot-Architecture.png)

The architecture illustrates how the Azure resources work together, from incoming network traffic and Windows event generation to centralized log collection, security analysis and geographic visualization.

## Technologies Used

- Microsoft Azure
- Terraform (AzureRM and AzAPI providers)
- Windows 11
- PowerShell
- Microsoft Sentinel (SIEM)
- Azure Monitor Agent (AMA)
- Data Collection Rules (DCR)
- Log Analytics Workspace
- Kusto Query Language (KQL)
- Azure Workbooks
- Git and GitHub

## Terraform Project Structure

I separated the Terraform configuration into individual files based on their functionality to make the infrastructure easier to understand, maintain and troubleshoot.

| File | Purpose |
|---|---|
| `providers.tf` | Configures Terraform and the required providers. |
| `main.tf` | Defines the resource group and foundational configuration. |
| `variables.tf` | Defines configurable infrastructure inputs. |
| `locals.tf` | Manages consistent resource naming. |
| `network.tf` | Deploys the VNet, subnet, NSG, public IP and NIC. |
| `compute.tf` | Configures the Windows virtual machine and managed identity. |
| `extensions.tf` | Automates guest OS configuration through VM extensions. |
| `monitoring.tf` | Deploys Log Analytics, AMA and Data Collection Rules. |
| `sentinel.tf` | Deploys Sentinel, the GeoIP watchlist and workbook. |
| `outputs.tf` | Displays relevant infrastructure information after deployment. |
| `attack-map.json.tftpl` | Reusable JSON template for the attack map workbook. |
| `scripts/setup.ps1` | Automates Windows configuration and authentication auditing. |
| `data/geoip-summarized.csv` | Dataset used for IP geolocation. |
| `environments/prod.example.tfvars` | Example environment configuration without private values. |
| `.gitignore` | Excludes sensitive and locally generated files. |
| `.terraform.lock.hcl` | Locks provider versions for consistent deployments. |

## Implementation Walkthrough

### Phase 1: Infrastructure Planning and Deployment

Rather than creating each resource manually through the Azure Portal, I used Terraform to manage the infrastructure lifecycle.

I also implemented variables, locals, workspaces and resource dependencies to make deployments more consistent and repeatable.

#### Environment Configuration

Before deploying, an Azure subscription, appropriate RBAC permissions, Azure CLI and Terraform are required.

Copy the example configuration file if you do not already have a local `prod.tfvars` file:

```bash
cp environments/prod.example.tfvars environments/prod.tfvars
```

Update the subscription ID, administrator username and network settings as needed.

The administrator password is entered during deployment, and the actual `prod.tfvars` file is excluded from version control.

#### Terraform Deployment

```bash
az login
terraform init
terraform workspace select prod
```

If the prod workspace does not already exist, create it using `terraform workspace new prod`.

```bash
terraform validate
terraform plan -var-file="environments/prod.tfvars"
terraform apply -var-file="environments/prod.tfvars"
```

![Terraform Apply](screenshots/TfApply.png)

### Phase 2: Azure Networking and Compute

Terraform provisions the networking and compute resources required for the honeypot.

- Resource Group
- Virtual Network and Subnet
- Network Security Group
- Public IP Address
- Network Interface
- Windows Virtual Machine
- Managed Identity and VM Extensions

![Deployed Azure Resources](screenshots/RgResources.png)

The Windows VM is intentionally exposed to incoming internet traffic, including RDP on TCP port 3389, to collect authentication activity within a dedicated lab environment.

### Phase 3: Automated Configuration and Log Collection

I used PowerShell and Azure VM extensions to automate Windows configuration rather than performing the same configurations manually after every deployment.

Azure Monitor Agent collects Windows event logs based on the configured Data Collection Rules and forwards them to the Log Analytics Workspace.

Microsoft Sentinel is then used to analyze the collected security telemetry, primarily focusing on Windows Event ID 4625, which represents a failed account logon.

### Phase 4: Security Telemetry and KQL Analysis

After deploying the environment, I used KQL to analyze authentication activity, identify frequently targeted usernames and examine the geographic distribution of source IP addresses.

#### Total Failed Authentication Events

![Total Authentication Attempts](screenshots/TotalAttempts.png)

```kql
SecurityEvent
| where TimeGenerated > ago(120h)
| where EventID == 4625
| summarize
    TotalAttempts = count(),
    UniqueIPs = dcountif(IpAddress, isnotempty(IpAddress) and IpAddress != "-")
```

Over 22,000 failed authentication events were recorded during monitoring. These events represent recorded authentication failures, not individual attackers.

#### Most Targeted Usernames

![Username Attempts](screenshots/UsernameAttempts.png)

Common account names such as Administrator and Admin were repeatedly targeted, showing patterns consistent with automated credential guessing.

#### Geographic Source Analysis

![Top Source Countries](screenshots/TopCountries.png)

The GeoIP dataset was automatically imported into Microsoft Sentinel using the AzAPI provider, allowing source IP addresses to be associated with estimated geographic locations.

This provides additional context when analyzing authentication activity originating from different regions.

### Phase 5: Microsoft Sentinel Attack Map

![Microsoft Sentinel Attack Map](screenshots/AttackMap.png)

The attack map is automatically deployed through Terraform using a reusable JSON template.

It combines Windows authentication events with the GeoIP watchlist to visualize the estimated geographic distribution of activity targeting the honeypot.

Geographic visualizations are approximate and may contain overlapping IP matches. Raw Windows security event counts are used as the authoritative source for reporting total authentication events.

### Phase 6: Infrastructure Cleanup

One of the main benefits of using Terraform for this project is the ability to deploy and remove the environment without manually managing each resource.

```bash
terraform destroy -var-file="environments/prod.tfvars"
```

Terraform state files, private environment configurations and saved plans are excluded from version control through `.gitignore`.

The administrator password is defined as a sensitive Terraform variable and is not intended to be stored in the public repository.

## Security and Cost Considerations

The honeypot is intentionally exposed for security monitoring and educational purposes. Its network security configuration is specific to this lab and is not recommended for production environments.

The infrastructure is designed for temporary deployment to help manage cloud expenses. Costs depend on VM runtime, log ingestion, storage and Microsoft Sentinel usage.

## What I Learned

This project gave me the opportunity to apply what I have been learning about Terraform and Azure in a hands-on environment. Although I was already familiar with deploying resources through the Azure Portal, managing the same infrastructure through code introduced new challenges and helped me better understand how everything works together.

- Managing Azure infrastructure through Terraform instead of manual deployments.
- Understanding resource dependencies and deployment order.
- Working with Terraform variables, locals, providers, state and workspaces.
- Organizing Terraform configurations for readability and maintainability.
- Automating Windows configuration using PowerShell.
- Collecting and analyzing security telemetry using Microsoft Sentinel and KQL.
- Troubleshooting infrastructure deployments, API configurations and query results.
- Managing the full infrastructure lifecycle while considering security and cloud costs.

One of my biggest takeaways was that writing Terraform code is only one part of infrastructure automation. Understanding the resources being deployed, how they communicate and how to troubleshoot them when something goes wrong is just as important.

This project helped me become more comfortable working with Terraform and gave me a stronger foundation for building more complex infrastructure in the future.

## Moving Forward

My next project will focus on building a hybrid cloud environment that connects Azure infrastructure with an on-premises Linux server. I want to build on what I learned from this project while gaining more experience with infrastructure automation, networking, security and DevSecOps.

While this project primarily focused on learning Terraform, automating infrastructure and collecting security telemetry, my next project will also incorporate automated security detection, alerting and incident investigation.

Some of the technologies and practices I plan to incorporate include:

- Reusable Terraform modules
- Remote state management using Azure Storage
- GitHub Actions CI/CD pipelines
- OIDC authentication
- Ansible configuration management
- Linux server administration
- Containerized applications
- Secure hybrid cloud networking
- Automated infrastructure and application security scanning
- Centralized security monitoring
- Automated threat detection and alerting

My goal is to gradually build more complex projects that reflect how cloud infrastructure is deployed, secured, monitored and maintained in enterprise environments while continuing to develop my cloud infrastructure and security engineering skills.

## Previous Implementation

[Azure SOC Honeypot | Manual Deployment](https://github.com/Jeremyrosa/Azure-HoneyPot-SIEM)

This project builds upon my original manually deployed honeypot and demonstrates my progression toward Infrastructure as Code and cloud automation.

---

**Disclaimer:** This project was developed for educational purposes in a dedicated lab environment. The intentionally exposed infrastructure is not intended for production use.