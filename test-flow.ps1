$ErrorActionPreference = "Stop"

$session = New-Object Microsoft.PowerShell.Commands.WebRequestSession

# 1. Load register page
$reg = Invoke-WebRequest -Uri http://localhost:8080/register -SessionVariable session -UseBasicParsing
Write-Output ("register GET status: " + $reg.StatusCode)
$csrfMatch = [regex]::Match($reg.Content, 'name="_csrf" value="([^"]+)"')
Write-Output ("csrf found: " + $csrfMatch.Success)
$csrf = $csrfMatch.Groups[1].Value

# 2. Find a manager id (from admin seed) - grab manager option value for level 1 rendered in select
$managerOptMatch = [regex]::Match($reg.Content, 'data-level="1"[^>]*value="(\d+)"')
if (-not $managerOptMatch.Success) {
    $managerOptMatch = [regex]::Match($reg.Content, 'value="(\d+)"[^>]*data-level="1"')
}
Write-Output ("manager option found: " + $managerOptMatch.Success + " value=" + $managerOptMatch.Groups[1].Value)

$leadOptMatch = [regex]::Match($reg.Content, 'value="(\d+)"[^>]*data-level="2"')
Write-Output ("lead option found: " + $leadOptMatch.Success + " value=" + $leadOptMatch.Groups[1].Value)

$uniq = Get-Random
$body = @{
    username = "assoc_test_$uniq"
    email = "assoc_test_$uniq@example.com"
    password = "Test@1234"
    fullName = "Test Associate $uniq"
    phoneNumber = "555-0100"
    department = "Electronics"
    employeeCategory = "ASSOCIATE"
    employmentType = "PART_TIME"
    hireDate = "2024-01-15"
    managerId = $leadOptMatch.Groups[1].Value
    _csrf = $csrf
}

try {
    $regPost = Invoke-WebRequest -Uri http://localhost:8080/register -Method POST -Body $body -WebSession $session -UseBasicParsing
    Write-Output ("register POST status: " + $regPost.StatusCode)
    Write-Output ("register POST contains success msg: " + ($regPost.Content -match "Registration successful"))
} catch {
    Write-Output ("register POST FAILED: " + $_.Exception.Message)
    if ($_.Exception.Response) {
        $stream = $_.Exception.Response.GetResponseStream()
        $reader = New-Object System.IO.StreamReader($stream)
        Write-Output $reader.ReadToEnd()
    }
}

# 3. Login as the newly created associate
$loginPage = Invoke-WebRequest -Uri http://localhost:8080/login -SessionVariable session2 -UseBasicParsing
$csrfLoginMatch = [regex]::Match($loginPage.Content, 'name="_csrf" value="([^"]+)"')
$csrfLogin = $csrfLoginMatch.Groups[1].Value

$loginBody = @{
    username = "assoc_test_$uniq"
    password = "Test@1234"
    _csrf = $csrfLogin
}
$loginResp = Invoke-WebRequest -Uri http://localhost:8080/login -Method POST -Body $loginBody -WebSession $session2 -UseBasicParsing -MaximumRedirection 5
Write-Output ("login status: " + $loginResp.StatusCode)
Write-Output ("login landed on dashboard: " + ($loginResp.Content -match "Dashboard"))
Write-Output ("dashboard shows category: " + ($loginResp.Content -match "Associate"))
Write-Output ("dashboard shows employment type: " + ($loginResp.Content -match "Part-Time"))

# 4. Login as admin and check admin listing
$loginPage2 = Invoke-WebRequest -Uri http://localhost:8080/login -SessionVariable session3 -UseBasicParsing
$csrfLoginMatch2 = [regex]::Match($loginPage2.Content, 'name="_csrf" value="([^"]+)"')
$csrfLogin2 = $csrfLoginMatch2.Groups[1].Value
$adminLoginBody = @{
    username = "admin"
    password = "Admin@123"
    _csrf = $csrfLogin2
}
$adminLoginResp = Invoke-WebRequest -Uri http://localhost:8080/login -Method POST -Body $adminLoginBody -WebSession $session3 -UseBasicParsing -MaximumRedirection 5
Write-Output ("admin login status: " + $adminLoginResp.StatusCode)

$adminPage = Invoke-WebRequest -Uri http://localhost:8080/admin -WebSession $session3 -UseBasicParsing
Write-Output ("admin page status: " + $adminPage.StatusCode)
Write-Output ("admin page lists new associate: " + ($adminPage.Content -match "assoc_test_$uniq"))
Write-Output ("admin page shows Manager badge: " + ($adminPage.Content -match "Manager"))
Write-Output ("admin page shows Lead badge: " + ($adminPage.Content -match "Lead"))
Write-Output ("admin page shows Associate badge: " + ($adminPage.Content -match "Associate"))

# 5. Negative test - Associate with no manager should fail
$reg2 = Invoke-WebRequest -Uri http://localhost:8080/register -SessionVariable session4 -UseBasicParsing
$csrf2 = [regex]::Match($reg2.Content, 'name="_csrf" value="([^"]+)"').Groups[1].Value
$badBody = @{
    username = "bad_assoc_$uniq"
    email = "bad_assoc_$uniq@example.com"
    password = "Test@1234"
    fullName = "Bad Associate"
    employeeCategory = "ASSOCIATE"
    employmentType = "FULL_TIME"
    _csrf = $csrf2
}
$badResp = Invoke-WebRequest -Uri http://localhost:8080/register -Method POST -Body $badBody -WebSession $session4 -UseBasicParsing
Write-Output ("no-manager associate register status: " + $badResp.StatusCode)
Write-Output ("no-manager associate rejected with error: " + ($badResp.Content -match "must report to"))
