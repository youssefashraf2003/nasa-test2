$prefix = "http://localhost:8000/"
$listener = New-Object System.Net.HttpListener
$listener.Prefixes.Add($prefix)
try {
    $listener.Start()
    Write-Host "Serving $PWD at $prefix"
    while ($listener.IsListening) {
        $context = $listener.GetContext()
        $request = $context.Request
        $response = $context.Response
        $localPath = $request.Url.LocalPath.TrimStart('/')
        if ([string]::IsNullOrEmpty($localPath)) { $localPath = "index.html" }
        $filePath = Join-Path $PWD $localPath
        if (Test-Path $filePath) {
            try {
                $bytes = [System.IO.File]::ReadAllBytes($filePath)
                $response.ContentLength64 = $bytes.Length
                switch ([System.IO.Path]::GetExtension($filePath)) {
                    ".html" { $response.ContentType = "text/html" }
                    ".json" { $response.ContentType = "application/json" }
                    ".css"  { $response.ContentType = "text/css" }
                    ".js"   { $response.ContentType = "application/javascript" }
                    ".txt"  { $response.ContentType = "text/plain" }
                    default { $response.ContentType = "application/octet-stream" }
                }
                $response.OutputStream.Write($bytes,0,$bytes.Length)
            }
            catch {
                $response.StatusCode = 500
                $msg = "500 Internal Server Error"
                $buf = [System.Text.Encoding]::UTF8.GetBytes($msg)
                $response.OutputStream.Write($buf,0,$buf.Length)
            }
        }
        else {
            $response.StatusCode = 404
            $buf = [System.Text.Encoding]::UTF8.GetBytes("404 Not Found")
            $response.OutputStream.Write($buf,0,$buf.Length)
        }
        $response.Close()
    }
}
finally {
    if ($listener -and $listener.IsListening) { $listener.Stop(); $listener.Close() }
}
