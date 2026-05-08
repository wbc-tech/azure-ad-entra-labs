#!/bin/bash
# deploy-dc-vm.sh
# Deploys the Windows Server 2022 VM used in Lab 1.
# Reproduces the manual Azure portal deployment as Azure CLI commands.
#
# Prerequisites:
#   - Azure CLI installed and logged in (az login)
#   - Variables below reviewed and set as desired
#
# Run:
#   bash deploy-dc-vm.sh

set -e  # Stop the script if any command fails

# ---- Variables ----
RG_NAME="rg-adlab-01"
LOCATION="eastus"
VM_NAME="DC01"
VM_SIZE="Standard_E2s_v3"
VM_IMAGE="Win2022Datacenter"
ADMIN_USERNAME="labadmin"
VNET_NAME="vnet-adlab"
SUBNET_NAME="subnet-adlab"
VNET_PREFIX="10.0.0.0/16"
SUBNET_PREFIX="10.0.0.0/24"

# ---- Resource group ----
# Create the container that will hold every resource in this lab.
az group create \
  --name "$RG_NAME" \
  --location "$LOCATION"

# ---- Virtual network ----
# Create the private network and subnet that DC01 will sit on.
az network vnet create \
  --resource-group "$RG_NAME" \
  --name "$VNET_NAME" \
  --address-prefix "$VNET_PREFIX" \
  --subnet-name "$SUBNET_NAME" \
  --subnet-prefix "$SUBNET_PREFIX"

# ---- Virtual machine ----
# Create the Windows Server 2022 VM with no public inbound ports.
# --admin-password is prompted for at runtime instead of stored in the script.
az vm create \
  --resource-group "$RG_NAME" \
  --name "$VM_NAME" \
  --image "$VM_IMAGE" \
  --size "$VM_SIZE" \
  --admin-username "$ADMIN_USERNAME" \
  --vnet-name "$VNET_NAME" \
  --subnet "$SUBNET_NAME" \
  --public-ip-sku Standard \
  --nsg-rule NONE

# ---- Static private IP ----
# Convert the auto-assigned dynamic private IP to static.
# A domain controller's IP must not change.
NIC_NAME=$(az vm show --resource-group "$RG_NAME" --name "$VM_NAME" --query "networkProfile.networkInterfaces[0].id" -o tsv | awk -F'/' '{print $NF}')
IP_CONFIG_NAME=$(az network nic ip-config list --resource-group "$RG_NAME" --nic-name "$NIC_NAME" --query "[0].name" -o tsv)

az network nic ip-config update \
  --resource-group "$RG_NAME" \
  --nic-name "$NIC_NAME" \
  --name "$IP_CONFIG_NAME" \
  --set privateIPAllocationMethod=Static

echo ""
echo "Deployment complete."
echo "Resource group: $RG_NAME"
echo "VM name: $VM_NAME"
echo "Connect via Azure Bastion (deploy separately from the portal, or extend this script)."