$port = 8000
$url = "http://localhost:$port/"

Write-Host "Starting web server at $url" -ForegroundColor Green
Write-Host "Press Ctrl+C to stop the server" -ForegroundColor Yellow

$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($url)
$listener.Start()

Write-Host "Server is running! Open your browser and go to:" -ForegroundColor Cyan
Write-Host $url -ForegroundColor White

try {
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        
        $path = $request.Url.LocalPath
        if ($path -eq '/') {
            $path = '/index.html'
        }
        
        $fullPath = Join-Path $PSScriptRoot $path.TrimStart('/')
        
        Write-Host "Request: $($request.HttpMethod) $path" -ForegroundColor Gray
        
        if (Test-Path $fullPath -PathType Leaf) {
            try {
                $content = [System.IO.File]::ReadAllBytes($fullPath)
                $response.ContentLength64 = $content.Length
                
                $ext = [System.IO.Path]::GetExtension($fullPath).ToLower()
                $contentType = switch ($ext) {
                    '.html' { 'text/html; charset=utf-8' }
                    '.css'  { 'text/css; charset=utf-8' }
                    '.js'   { 'application/javascript; charset=utf-8' }
                    '.json' { 'application/json; charset=utf-8' }
                    '.jpg'  { 'image/jpeg' }
                    '.jpeg' { 'image/jpeg' }
                    '.png'  { 'image/png' }
                    '.gif'  { 'image/gif' }
                    '.svg'  { 'image/svg+xml' }
                    '.ico'  { 'image/x-icon' }
                    '.webp' { 'image/webp' }
                    '.woff' { 'font/woff' }
                    '.woff2'{ 'font/woff2' }
                    '.ttf'  { 'font/ttf' }
                    default { 'application/octet-stream' }
                }
                
                $response.ContentType = $contentType
                $response.StatusCode = 200
                $response.OutputStream.Write($content, 0, $content.Length)
                
                Write-Host "  → 200 OK ($contentType)" -ForegroundColor Green
            }
            catch {
                Write-Host "  → Error reading file: $_" -ForegroundColor Red
                $response.StatusCode = 500
            }
        }
        else {
            $response.StatusCode = 404
            $errorMessage = "404 - File Not Found: $path"
            $buffer = [System.Text.Encoding]::UTF8.GetBytes($errorMessage)
            $response.ContentLength64 = $buffer.Length
            $response.ContentType = 'text/plain'
            $response.OutputStream.Write($buffer, 0, $buffer.Length)
            
            Write-Host "  → 404 Not Found" -ForegroundColor Yellow
        }
        
        $response.Close()
    }
}
finally {
    $listener.Stop()
    $listener.Close()
    Write-Host "`nServer stopped." -ForegroundColor Red
}
