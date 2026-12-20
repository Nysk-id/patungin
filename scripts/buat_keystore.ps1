# Membuat keystore rilis dan android\key.properties untuk Patungin.
# Jalankan dari folder proyek:  powershell -ExecutionPolicy Bypass -File scripts\buat_keystore.ps1
# Kata sandi diketik sendiri di sini. Jangan dikirim ke siapa pun dan jangan di-commit.

$ErrorActionPreference = 'Stop'

$keytool = (Get-Command keytool -ErrorAction SilentlyContinue).Source
if (-not $keytool) {
    $kandidat = @(
        "$env:ProgramFiles\Android\Android Studio\jbr\bin\keytool.exe",
        "$env:LOCALAPPDATA\Programs\Android Studio\jbr\bin\keytool.exe"
    )
    $keytool = $kandidat | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $keytool) { throw 'keytool tidak ditemukan. Pasang Android Studio atau JDK terlebih dahulu.' }

$folder = Join-Path $HOME 'keystore-patungin'
$jks = Join-Path $folder 'patungin-upload.jks'
if (Test-Path $jks) { throw "Keystore sudah ada di $jks. Tidak ditimpa. Hapus manual hanya jika Anda yakin." }
New-Item -ItemType Directory -Force -Path $folder | Out-Null

function Baca-Sandi($pesan) {
    $s = Read-Host $pesan -AsSecureString
    [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($s))
}
$sandi = Baca-Sandi 'Buat kata sandi keystore (minimal 6 karakter)'
$ulang = Baca-Sandi 'Ulangi kata sandi'
if ($sandi -ne $ulang) { throw 'Kata sandi tidak sama.' }
if ($sandi.Length -lt 6) { throw 'Kata sandi terlalu pendek.' }

& $keytool -genkeypair -v -keystore $jks -alias upload -keyalg RSA -keysize 2048 -validity 10000 `
    -storepass $sandi -keypass $sandi `
    -dname 'CN=Izzat Aflah Taftazzani, OU=Teknologi Informasi, O=UIN Walisongo Semarang, L=Semarang, C=ID'
if ($LASTEXITCODE -ne 0) { throw 'keytool gagal.' }

$jksGradle = $jks -replace '\\', '/'
$isi = @"
storePassword=$sandi
keyPassword=$sandi
keyAlias=upload
storeFile=$jksGradle
"@
Set-Content -Path 'android\key.properties' -Value $isi -Encoding ascii

Write-Host ''
Write-Host "Keystore dibuat : $jks"
Write-Host 'Berkas android\key.properties dibuat (sudah harus ada di .gitignore).'
Write-Host 'PENTING: cadangkan folder keystore-patungin dan catat kata sandinya di tempat aman.'
Write-Host 'Jika keystore hilang, aplikasi tidak bisa diperbarui dengan identitas yang sama.'
