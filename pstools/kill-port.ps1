param(
    [Parameter(Mandatory = $true)]
    [int]$Port
)

# Find the process ID (PID) using the port
$procId = (Get-NetTCPConnection -LocalPort $Port -ErrorAction SilentlyContinue |
           Select-Object -First 1 -ExpandProperty OwningProcess)

if ($procId) {
    try {
        Write-Host "Killing process with PID $procId that is using port $Port..."
        Stop-Process -Id $procId -Force
        Write-Host "Process $procId killed successfully."
    }
    catch {
        Write-Error "Failed to kill process with PID $procId. Error: $_"
    }
}
else {
    Write-Host "No process found using port $Port."
}
