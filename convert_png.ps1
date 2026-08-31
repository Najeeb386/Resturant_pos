Add-Type -AssemblyName System.Drawing
$src = "D:\Softwares\Xampp\htdocs\Resturant_pos\DineDesk_offline\assets\images\logo.png"
$img = [System.Drawing.Image]::FromFile($src)
$folders = @('mipmap-mdpi','mipmap-hdpi','mipmap-xhdpi','mipmap-xxhdpi','mipmap-xxxhdpi')
foreach ($f in $folders) {
    $dest = "D:\Softwares\Xampp\htdocs\Resturant_pos\DineDesk_offline\android\app\src\main\res\$f\ic_launcher.png"
    if (Test-Path $dest) { Remove-Item $dest -Force }
    $bmp = New-Object System.Drawing.Bitmap($img.Width, $img.Height)
    $g = [System.Drawing.Graphics]::FromImage($bmp)
    $g.DrawImage($img, 0, 0, $img.Width, $img.Height)
    $g.Dispose()
    $bmp.Save($dest, [System.Drawing.Imaging.ImageFormat]::Png)
    $bmp.Dispose()
}
$img.Dispose()
Write-Host "Converted launcher icons to genuine PNG format!"
