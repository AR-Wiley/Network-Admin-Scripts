$wingetPath = (Get-Command winget).path
$nmapPath = (Get-Command nmap).path

function Validate_Admin {

    if (-Not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "Please run this script as Administrator."
        return 
    }
    else {
        Write-Host "Running as Administrator."
    }
}

function Verify_Winget {

    param (
        [string[]]$path
    )
 
    if (-not(Test-Path -Path $path)) {
        try {
            Invoke-WebRequest -Uri "https://github.com/microsoft/winget-cli/releases/latest/download/Microsoft.DesktopAppInstaller_8wekyb3d8bbwe.msixbundle" -OutFile "$env:USERPROFILE\Downloads\WinGet.msixbundle"
            Add-AppxPackage -Path "$env:USERPROFILE\Downloads\WinGet.msixbundle"
            Write-Host "Winget has succesfully installed." 
        }
        catch {
            Write-Host "Winget failed to install" 
            Write-Host "An error has occurred: $_" 
        }
    }
    else {
        Write-Host("Winget is already installed")
        winget --version
    }
}

function Install_Nmap {

    param (
        [string[]]$path
    )
  
    if (-not(Test-Path -Path $nmapPath)) {
        Write-Host "nmap path does not exist." 
        Write-Host "nmap will need to be installed." 
        try {
            winget install --id Insecure.Nmap -e --source winget
            Write-Host "nmap has been succesfully installed"
            nmap --version 
        }
        catch {
            Write-Host "nmap failed to install" 
            Write-Host "An error has occurred: $_" 
        }
    }
    else {
        Write-Host("Nmap is already installed")
        nmap --version
    }
}

function Main {
    
    Validate_Admin
    Verify_Winget $wingetPath
    Install_Nmap $nmapPath
}

Main

