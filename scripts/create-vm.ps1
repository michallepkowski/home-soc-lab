# Creates one lab VM in VirtualBox: hardware settings, virtual disk, installation ISO and LabNet network.
# Run on the host from the repository folder, for example:
#   .\scripts\create-vm.ps1 -Name DC01 -OsType Windows2025_64 -MemoryMB 4096 -DiskGB 60 -IsoPath "E:\ISO\server.iso"
param(
    [Parameter(Mandatory)] [string] $Name,
    [Parameter(Mandatory)] [string] $OsType,
    [Parameter(Mandatory)] [string] $IsoPath,
    [int] $MemoryMB = 4096,
    [int] $Cpus = 2,
    [int] $DiskGB = 60,
    [switch] $Windows11    # adds TPM 2.0 and Secure Boot, which Windows 11 requires
)
$ErrorActionPreference = "Stop"
$VBoxManage = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe"

# Runs VBoxManage with the given arguments and stops the script if it fails
function Invoke-VBox {
    & $VBoxManage @args
    if ($LASTEXITCODE -ne 0) { throw "VBoxManage $($args -join ' ') failed" }
}

# Safety checks before changing anything
if (-not (Test-Path $IsoPath)) { throw "ISO not found: $IsoPath" }
if (& $VBoxManage list vms | Select-String "^`"$Name`" ") { throw "VM '$Name' already exists." }

# 1. Create and register the VM in the default machine folder
Invoke-VBox createvm --name $Name --ostype $OsType --register

# 2. Hardware: memory, CPUs, UEFI firmware, graphics, network card connected to LabNet
$graphics = if ($OsType -like "Windows*") { "vboxsvga" } else { "vmsvga" }
Invoke-VBox modifyvm $Name --memory $MemoryMB --cpus $Cpus --ioapic on --firmware efi `
    --graphicscontroller $graphics --vram 128 --nic1 natnetwork --nat-network1 LabNet

# 3. Windows 11 only: virtual TPM 2.0 chip and Secure Boot
if ($Windows11) {
    Invoke-VBox modifyvm $Name --tpm-type 2.0
    Invoke-VBox modifynvram $Name inituefivarstore
    Invoke-VBox modifynvram $Name enrollmssignatures
    Invoke-VBox modifynvram $Name enrollorclpk
    Invoke-VBox modifynvram $Name secureboot --enable
}

# 4. Virtual disk (dynamic: the file grows only as data is written)
$machineFolder = ((& $VBoxManage list systemproperties) -match "^Default machine folder:") -replace "^Default machine folder:\s+", ""
$disk = Join-Path $machineFolder "$Name\$Name.vdi"
Invoke-VBox createmedium disk --filename $disk --size ($DiskGB * 1024) --format VDI

# 5. SATA controller with the disk on port 0 and the installation ISO on port 1
Invoke-VBox storagectl $Name --name SATA --add sata --controller IntelAhci --portcount 2 --bootable on
Invoke-VBox storageattach $Name --storagectl SATA --port 0 --device 0 --type hdd --medium $disk --nonrotational on
Invoke-VBox storageattach $Name --storagectl SATA --port 1 --device 0 --type dvddrive --medium $IsoPath

Write-Host "VM '$Name' created: $MemoryMB MB RAM, $Cpus CPUs, $DiskGB GB disk, network LabNet."
