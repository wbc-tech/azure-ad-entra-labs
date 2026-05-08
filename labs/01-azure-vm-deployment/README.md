# Lab 1: Azure VM Deployment for Active Directory Lab

## Objective

Deploy a Windows Server 2022 virtual machine in Azure that will be used as a Domain Controller in later labs. Configure it with a static private IP, secure remote access via Azure Bastion, and install the server roles needed for Active Directory, DNS, DHCP, and related services.

## Why this lab

Most production environments today are hybrid on-prem servers connected to cloud identity. Building this lab in Azure rather than on local hardware mirrors that real world setup

## Prerequisites

- Azure account with an active subscription
- Local terminal with the GitHub CLI for repo work (not required for the lab itself)

## Resources created

| Resource | Name | Notes |
|---|---|---|
| Resource Group | rg-adlab-01 | Holds all lab resources |
| Virtual Machine | DC01 | Windows Server 2022 Datacenter, Standard E2s v3 |
| Virtual Network | Auto created with VM | 10.0.0.0/16 address space |
| Network Security Group | Auto created with VM | No public inbound ports |
| Public IP | Auto created with VM | Used by Bastion only |
| Azure Bastion | Auto named | Browser based RDP, no public ports needed |

## Steps

### 1. Create the resource group

Created `rg-adlab-01` in East US to hold every resource in this lab. Deleting this resource group at the end of the session removes everything in one shot.

![Resource group creation](screenshots/01-resource-group-creation.png)

### 2. Create the VM

Used the following settings on the Basics tab:

- VM name: `DC01` (Windows naming convention for a domain controller)
- Region: East US
- Availability zone: Zone 3
- Image: Windows Server 2022 Datacenter Azure Edition Hotpatch
- Size: Standard E2s v3 (2 vCPU, 16 GB RAM)
- Admin username: `labadmin`

The E2s v3 size is the smallest size that runs Windows Server at a usable speed. The cheaper sizes are technically functional but painfully slow.

![VM Basics tab](screenshots/02a-vm-basics-tab.png)
![VM Basics tab continued](screenshots/02b-vm-basics-tab.png)

On the Networking tab, set **Public inbound ports** to **None**. The VM will be reached via Bastion, not RDP over the public internet.

![VM Networking tab](screenshots/03-vm-networking-tab.png)

### 3. Review and deploy

The estimated cost showed roughly $0.22/hr for the VM. As long as the resource group is deleted at the end of the session, total cost per lab session stays under a dollar.

![Review and Create](screenshots/04-review-and-create.png)
![Deployment in progress](screenshots/05-deployment-in-progress.png)
![Deployment complete](screenshots/06-deployment-complete.png)

### 4. Set a static private IP

Navigated to the VM's Networking blade, opened the IP configuration, and switched the private IP from Dynamic to Static. This matters because the VM will become a Domain Controller in Lab 2, and a DC's IP cannot change without breaking DNS resolution for every client on the domain.

![VM Overview](screenshots/07-vm-overview.png)
![Static private IP](screenshots/08-static-private-ip.png)

### 5. Deploy Azure Bastion

Bastion provides browser-based access to the VM without opening RDP (port 3389) to the internet. This is the right call for a domain controller - exposing RDP to the public internet on a DC is a serious security risk.

![Bastion deployment](screenshots/09-bastion-deployment.png)
![Bastion connection screen](screenshots/10-bastion-connection-screen.png)

### 6. Install server roles

Connected via Bastion and used Server Manager → Add Roles and Features to install:

- Active Directory Domain Services
- DHCP Server
- DNS Server
- Print and Document Services
- Web Server (IIS)

Group Policy Management was also confirmed as part of the AD DS feature set.

![Windows Server desktop](screenshots/11-windows-server-desktop.png)
![Add Roles - Server Roles](screenshots/12-add-roles-server-roles.png)
![Add Roles - Confirmation](screenshots/13-add-roles-confirmation.png)

### 7. Verify installation

After install completed, Server Manager's left sidebar shows all installed roles. AD DS and DHCP show yellow configuration warnings - this is expected. The roles are installed but not yet configured. AD DS configuration happens in Lab 2 when this server is promoted to a Domain Controller.

![Server Manager - top](screenshots/14a-server-manager-dashboard-top.png)
![Server Manager - bottom](screenshots/14b-server-manager-dashboard-bottom.png)

## Reproducing this with Azure CLI

The deployment above was done through the Azure portal to walk through it visually. The same VM can be deployed in about 30 seconds with Azure CLI - see [`scripts/deploy-dc-vm.sh`](scripts/deploy-dc-vm.sh).

## Cleanup

To stop billing at the end of a session:

```bash
az group delete --name rg-adlab-01 --yes --no-wait
```

This deletes the VM, NIC, NSG, virtual network, public IP, Bastion, and disk in one shot. Rebuilding the lab next session takes 5-10 minutes.

## What's next

Lab 2: promote `DC01` to a Domain Controller and create the `adlab.internal` forest.