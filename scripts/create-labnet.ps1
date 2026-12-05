# Creates the isolated VirtualBox NAT Network used by all lab VMs.
# Run on the host from the repository folder:
#   powershell -ExecutionPolicy Bypass -File .\scripts\create-labnet.ps1
$ErrorActionPreference = "Stop"

$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"
$NetName    = "LabNet"
$Network    = "10.0.10.0/24"

# Skip creation if the network already exists, so the script can be run again safely
$existing = & $VBoxManage natnetwork list | Select-String "Name:\s+$NetName$"

if ($existing) {
    Write-Host "NAT Network '$NetName' already exists."
} else {
    # DHCP is off because every VM gets a static IP address
    & $VBoxManage natnetwork add --netname $NetName --network $Network --enable --dhcp off
    if ($LASTEXITCODE -ne 0) { throw "VBoxManage failed with exit code $LASTEXITCODE" }
    Write-Host "NAT Network '$NetName' created ($Network)."
}

# Show the result
& $VBoxManage natnetwork list
