<#
.SYNOPSIS
    Automatisation du déploiement des 3 Machines Virtuelles du Lab (Active Directory + GLPI + Poste Client) sous VirtualBox.
.DESCRIPTION
    Ce script utilise VBoxManage pour créer, configurer et attacher les disques VDI dynamiques,
    les 2 interfaces réseau (NAT pour Internet + Réseau Interne 'Lab-AD-GLPI') et les images ISO
    pour :
      1. SRV-AD-01    (Windows Server 2022 Standard Eval - 4 Go RAM, 2 vCPU, 35 Go VDI)
      2. SRV-GLPI-01  (Ubuntu Server 24.04 LTS - 2 Go RAM, 2 vCPU, 20 Go VDI)
      3. PC-CLIENT-01 (Windows 10 Enterprise LTSC Eval - 4 Go RAM, 2 vCPU, 30 Go VDI)
.AUTHOR
    Christian UNGARANI
#>

param(
    [string]$VBoxManagePath = "C:\Program Files\Oracle\VirtualBox\VBoxManage.exe",
    [string]$VMBaseFolder   = "C:\Users\ungar\VirtualBox VMs",
    [string]$ISOBaseFolder  = "C:\Users\ungar\Projects\Lab-ISOs"
)

$ErrorActionPreference = "Stop"

if (-not (Test-Path $VBoxManagePath)) {
    Write-Error "VBoxManage.exe introuvable à l'emplacement : $VBoxManagePath"
}

& $VBoxManagePath setproperty machinefolder $VMBaseFolder

$VMs = @(
    @{
        Name     = "SRV-AD-01"
        OSType   = "Windows2022_64"
        RAM      = 4096
        CPUs     = 2
        VRAM     = 128
        Graphics = "vboxsvga"
        DiskMB   = 35840
        ISO      = Join-Path $ISOBaseFolder "Windows_Server_2022_Eval_fr-fr.iso"
    },
    @{
        Name     = "SRV-GLPI-01"
        OSType   = "Ubuntu24_LTS_64"
        RAM      = 2048
        CPUs     = 2
        VRAM     = 32
        Graphics = "vmsvga"
        DiskMB   = 20480
        ISO      = Join-Path $ISOBaseFolder "ubuntu-24.04.3-live-server-amd64.iso"
    },
    @{
        Name     = "PC-CLIENT-01"
        OSType   = "Windows10_64"
        RAM      = 4096
        CPUs     = 2
        VRAM     = 128
        Graphics = "vboxsvga"
        DiskMB   = 30720
        ISO      = Join-Path $ISOBaseFolder "Windows_10_Enterprise_LTSC_Eval_fr-fr.iso"
    }
)

foreach ($vm in $VMs) {
    $name = $vm.Name
    $vdiPath = Join-Path $VMBaseFolder "$name\$name.vdi"

    Write-Host "[+] Création de la VM $name ($($vm.OSType))..." -ForegroundColor Cyan
    & $VBoxManagePath createvm --name $name --ostype $vm.OSType --register --basefolder $VMBaseFolder

    & $VBoxManagePath modifyvm $name `
        --memory $vm.RAM `
        --cpus $vm.CPUs `
        --vram $vm.VRAM `
        --graphicscontroller $vm.Graphics `
        --boot1 dvd --boot2 disk --boot3 none --boot4 none `
        --nic1 nat `
        --nic2 intnet --intnet2 "Lab-AD-GLPI" `
        --audio-enabled off `
        --usbxhci on `
        --mouse usbtablet `
        --clipboard-mode bidirectional

    Write-Host "[+] Création du disque virtuel dynamique ($($vm.DiskMB) Mo)..." -ForegroundColor Green
    & $VBoxManagePath createmedium disk --filename $vdiPath --size $vm.DiskMB --format VDI --variant Standard

    & $VBoxManagePath storagectl $name --name "SATA Controller" --add sata --controller IntelAhci --portcount 2 --bootable on
    & $VBoxManagePath storageattach $name --storagectl "SATA Controller" --port 0 --device 0 --type hdd --medium $vdiPath
    & $VBoxManagePath storageattach $name --storagectl "SATA Controller" --port 1 --device 0 --type dvddrive --medium $vm.ISO
}

Write-Host "`n[OK] Les 3 machines virtuelles sont prêtes dans VirtualBox !" -ForegroundColor Green
& $VBoxManagePath list vms
