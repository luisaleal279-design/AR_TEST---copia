$port = 8000
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add("http://localhost:$port/")
$listener.Start()

Write-Host "=================================================="
Write-Host " Servidor iniciado exitosamente en: " -ForegroundColor Green
Write-Host " http://localhost:$port/" -ForegroundColor Cyan
Write-Host "=================================================="
Write-Host "Presiona Ctrl+C en esta ventana para detenerlo." -ForegroundColor Yellow

# Abrir el navegador automaticamente
Start-Process "http://localhost:$port/"

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $path = $context.Request.Url.LocalPath.TrimStart('/')
        if ([string]::IsNullOrEmpty($path)) { $path = "index.html" }
        
        $fullPath = Join-Path (Get-Location) $path
        
        if (Test-Path $fullPath -PathType Leaf) {
            $bytes = [System.IO.File]::ReadAllBytes($fullPath)
            $ext = [System.IO.Path]::GetExtension($fullPath).ToLower()
            
            switch ($ext) {
                ".html" { $context.Response.ContentType = "text/html" }
                ".css"  { $context.Response.ContentType = "text/css" }
                ".js"   { $context.Response.ContentType = "application/javascript" }
                ".mjs"  { $context.Response.ContentType = "application/javascript" }
                default { $context.Response.ContentType = "application/octet-stream" }
            }
            
            $context.Response.ContentLength64 = $bytes.Length
            $context.Response.OutputStream.Write($bytes, 0, $bytes.Length)
            $context.Response.OutputStream.Close()
        } else {
            $context.Response.StatusCode = 404
            $context.Response.Close()
        }
    }
} finally {
    $listener.Stop()
}
