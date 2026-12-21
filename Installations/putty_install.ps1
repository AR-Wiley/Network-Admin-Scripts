
$wingetPath = (Get-Command winget).path
$puttyPath = (Get-Command putty).path

$packages = @("plink", "pscp", "psftp", "puttygen", "pageant")


function Validate_Admin {

	if (-Not ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
		Write-Host "Please run this script as Administrator."
		return 
	} else {
		Write-Host "Running as Administrator."
	}
}
	
# Verify Winget is installed	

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
    } else {
        Write-Host "Winget is already installed"
        winget --version
    }
}
	
# Verify if Putty is installed. If it is not install it. 
	
function Install_Putty {

    param (
        [string[]]$path
    )
  
    if(-not(Test-Path -Path $puttyPath)){
		try{
			winget install SimonTatham.PuTTY
			Write-Host "Putty has been succesfully installed"
		} catch {
			Write-Host "Putty failed to installe" 
			Write-Host "An error has occurred: $_"
	    }  
	} else {
        Write-Host "Putty is already installed"
    }  	
 }

function Validate_Depedencies {

    param (
        [string[]]$packages
    )
	
	foreach($i in $packages){
		if(-not((Get-Command $i).path)){
			Write-Host "$i does not exist"
            return			
        }
	}
}

function Main {

    Validate_Admin
    Verify_Winget $wingetPath
    Verify_Python $puttyPath
    Validate_Depedencie $packages

}

Main
