$wingetPath = (Get-Command winget).path
$pythonPath = (Get-Command python).path
$pipPath = (Get-Command pip).path
$packages = @("netmiko", "paramiko", "python-nmap", "pysnmp", "requests", "openpyxl", "ntc_templates")

function Validate_Admin {

    if (-Not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
        Write-Host "Please run this script as Administrator."
        exit 1 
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
            winget --version 
        }
        catch {
            Write-Host "Winget failed to install" 
            Write-Host "An error has occurred: $_"
            exit 1 
        }
    }
    else {
        Write-Host "Winget is already installed"
        winget --version
    }
}

function Verify_Python {

    param (
        [string[]]$path
    )
    
    if (-not(Test-Path -Path $path)) {
        try {
            winget install -e --id Python.Python.3.14
            Write-Host "Python has succesfully installed."
            python --version 
        }
        catch {
            Write-Host "Python failed to install" 
            Write-Host "An error has occurred: $_"
            exit 1 
        }
    }
    else {
        Write-Host "Python is already installed"
        python --version 
    }
}

function Verify_Pip {

    param (
        [string[]]$path 
    )

    if (-not(Test-Path -Path $path)) {
        try {
            Invoke-WebRequest https://bootstrap.pypa.io/get-pip.py -OutFile get-pip.py
            py get-pip.py
            python -m pip install --upgrade pip
            Write-Host "Pip has succesfully installed."
            pip --version
        }
        catch {
            Write-Host "Pip failed to install" 
            Write-Host "An error has occurred: $_"
            exit 1 
        }
    }
    else {
        Write-Host "Pip is already installed"
        pip --version 
    } 
}


function Install_Packages {

    param (
        [string[]]$packages
    )
    
    foreach ($package in $packages) {
        python -m pip install $package

        if ($LASTEXITCODE -eq 0) {
            Write-Host "$package installed successfully" 
        }
        else {
            Write-Host "$package installation failed"
        }
    }
}

function Main {

    Validate_Admin
    Verify_Winget $wingetPath
    Verify_Python $pythonPath
    Verify_Pip $pipPath
    Install_Packages $packages

}

Main
