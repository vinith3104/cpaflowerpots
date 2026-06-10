@echo off
echo ========================================
echo   CPA Flower Website Server
echo ========================================
echo.
echo Server URL: http://localhost:8080
echo.
echo Press Ctrl+C to stop the server
echo.
echo ========================================
echo.

powershell -Command "$listener = New-Object System.Net.HttpListener; $listener.Prefixes.Add('http://localhost:8080/'); $listener.Start(); Write-Host 'Server is RUNNING!' -ForegroundColor Green; Write-Host 'Opening browser in 2 seconds...' -ForegroundColor Cyan; Start-Sleep -Seconds 2; Start-Process 'http://localhost:8080'; while ($listener.IsListening) { $context = $listener.GetContext(); $request = $context.Request; $response = $context.Response; $path = $request.Url.LocalPath; if ($path -eq '/') { $path = '/index.html' }; $fullPath = Join-Path (Get-Location) $path.TrimStart('/'); if (Test-Path $fullPath -PathType Leaf) { $content = [System.IO.File]::ReadAllBytes($fullPath); $ext = [System.IO.Path]::GetExtension($fullPath).ToLower(); $contentType = @{'.html'='text/html';'.css'='text/css';'.js'='application/javascript';'.png'='image/png';'.jpg'='image/jpeg';'.jpeg'='image/jpeg';'.gif'='image/gif';'.svg'='image/svg+xml';'.ico'='image/x-icon';'.json'='application/json'}[$ext]; if (!$contentType) { $contentType = 'application/octet-stream' }; $response.ContentType = $contentType; $response.ContentLength64 = $content.Length; $response.OutputStream.Write($content, 0, $content.Length); Write-Host \"$($request.HttpMethod) $path - 200 OK\" -ForegroundColor Gray } else { $response.StatusCode = 404; $msg = [System.Text.Encoding]::UTF8.GetBytes('404 Not Found'); $response.OutputStream.Write($msg, 0, $msg.Length); Write-Host \"$($request.HttpMethod) $path - 404 Not Found\" -ForegroundColor Yellow }; $response.Close() }"
