$logDir = "$env:USERPROFILE\Desktop\PingScan"
$logFile = Join-Path $logDir "pinginfo.csv"
$machineFile = "$env:USERPROFILE\Desktop\machines.txt"
$files = @($logFile, $machineFile)

function Validate_LogFolder {

    param (
        [string]$path
    )

    if (-not(Test-Path $path)) {
        try{
            New-Item -ItemType Directory -Path $path 
        } catch {
            Write-Host "Failed to create $path : $_"
        }
    }
}

function Validate_Files {
    
    param (
        [string[]]$files
    )

    forEach($file in $files){
        if (-not(Test-Path $file)) {
            try{
                New-Item -ItemType File -Path $file 
            } catch {
                Write-Host "Failed to create $file : $_"
            }           
        }     
    }      
}

function Ping_Test {

    param(
        [string]$list
    )

    $machines = @()

    forEach($i in (Get-Content $list)) {    
        if(Test-Connection -ComputerName $i -Count 1 -Quiet -ErrorAction SilentlyContinue) {
            $machines += $i
        }
    }
    
    $machines |  Export-Csv -Path $logPath -NoTypeInformation -Append
}


function Main {
    
    Validate_LogFolder $logDir
    Validate_Files $files
    Ping_Test $machineFile

}

Main
