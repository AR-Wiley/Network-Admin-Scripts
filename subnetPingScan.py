import os
import sys
import shutil
import subprocess
from pathlib import Path
import nmap
import urllib.request
import urllib.error

target = "192.168.1.0/24"

home_dir = Path.home()
scan_folder = home_dir / "Scan_Results"
timestamp = datetime.now().strftime("%Y-%m-%d")

def check_root():        
    if os.getuid() != 0:
        print("This sript must be run as root", file=sys.stderr)
        sys.exit(1)

def validate_path(path):
    try:
        path.mkdir(parents=True, exist_ok=True)
    except Exception as e:
        print(f"An error has occured: {e}")
        sys.exit(1)

def validate_scan_folder(path):
    try:
        path.mkdir(parents=True, exist_ok=True)
    except Exception as e:
        print(f"An error has occured in creating {path}: {e}")
        sys.exit(1)

def validate_winget():
    if not shutil.which("winget.exe"):
        print("Winget cannot be found..")
        sys.exit(1)

def validate_nmap_installed():       
    if not shutil.which("nmap.exe"):
        try:
            subprocess.run(
                ['winget', 'install', 'Insecure.Nmap'],
                check = True
            )
        except subprocess.CalledProcessError as e:
            print(f"An error has occured in installing nmap: {e}")
            sys.exit(1)

def validate_network():
    try:
        urllib.request.urlopen("https://google.com, timeout=2")
    except (urllib.error.URLError, TimeoutError):
        print("Cannot establish network connection")
        sys.exit(1)
        
def validate_nmap(nm):
    try:
        nm.scan('127.0.0.1', '80')
        if '127.0.0.1' not in nm.all_hosts():
            print("Nmap is not detected by localhost")
            sys.exit(1)
    except nmap.PortScannerError as e:
        print(f"Nmap error: {e}")
        sys.exit(1)
        
def scan_target(nm, target, output_dir):
    try:
        nm.scan(hosts=target, arguments='-sL')
        scan_output = nm.xml()
        scan_file = output_dir / f"scan_results_{timestamp()}"
        with open(scan_file, 'w', newline='', encoding='utf-8') as f:
            f.write(scan_output)
    except nmap.PortScannerError as e:
        print(f"Nmap error: {e}")
        sys.exit(1)

def main():
    check_root()
    validate_path(home_dir)
    validate_scan_folder(scan_folder)
    validate_winget()
    validate_nmap_installed()
    validate_network()
    
    nm = nmap.PortScanner()

    validate_nmap(nm)
    scan_target(nm, target, scan_folder)
        
        
if __name__ == "__main__":
    main()
