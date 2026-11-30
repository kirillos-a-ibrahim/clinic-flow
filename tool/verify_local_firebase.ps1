$ErrorActionPreference = 'Stop'
Set-StrictMode -Version Latest

# Intentionally fixed to loopback and a demo project; never accepts a cloud URL.
$project = 'demo-clinicflow-local'
$authBase = 'http://127.0.0.1:9099/identitytoolkit.googleapis.com/v1/accounts:'
$documents = 'http://127.0.0.1:8080/v1/projects/' + $project + '/databases/(default)/documents'
$email = 'local-check-' + [Guid]::NewGuid().ToString('N') + '@example.test'
$initialPassword = 'LocalCheck-12345'
$newPassword = 'LocalCheck-67890'
$collectionSource = [IO.File]::ReadAllText((Join-Path $PSScriptRoot '..\lib\core\constants\firebase_collections.dart'))
$patientCollection = [regex]::Match($collectionSource, "static const String patients = '([^']+)';").Groups[1].Value
if (-not $patientCollection) { throw 'Missing FirebaseCollections.patients constant' }
$account = $null
$token = $null

function Invoke-LocalAuth([string]$action, [hashtable]$body) {
    Invoke-RestMethod -Method Post -Uri ($authBase + $action + '?key=demo-api-key') -ContentType 'application/json' -Body ($body | ConvertTo-Json)
}

function Assert-AuthRejected([string]$action, [hashtable]$body) {
    try {
        Invoke-LocalAuth $action $body | Out-Null
    } catch [System.Net.WebException] {
        if ([int]$_.Exception.Response.StatusCode -eq 400) { return }
        throw
    }
    throw ('Expected the Auth emulator to reject ' + $action)
}

try {
    $account = Invoke-LocalAuth 'signUp' @{ email = $email; password = $initialPassword; returnSecureToken = $true }
    $token = $account.idToken
    $fields = @{
        uid = @{ stringValue = $account.localId }
        role = @{ stringValue = 'patient' }
        fullName = @{ stringValue = 'Local Integration Check' }
        email = @{ stringValue = $email }
        dateOfBirth = @{ stringValue = '45 years (1981-01-01)' }
        phoneNumber = @{ stringValue = '01000000000' }
        bloodGroup = @{ stringValue = 'B+' }
        createdAt = @{ timestampValue = [DateTime]::UtcNow.ToString('o') }
    }
    $documentUrl = $documents + '/' + $patientCollection + '/' + $account.localId
    $headers = @{ Authorization = 'Bearer ' + $token }
    Invoke-RestMethod -Method Patch -Uri $documentUrl -Headers $headers -ContentType 'application/json' -Body (@{ fields = $fields } | ConvertTo-Json -Depth 5) | Out-Null
    $read = Invoke-RestMethod -Uri $documentUrl -Headers $headers
    foreach ($field in @('uid', 'role', 'fullName', 'email', 'dateOfBirth', 'phoneNumber', 'bloodGroup')) {
        if ($read.fields.$field.stringValue -ne $fields[$field].stringValue) { throw ('Field mismatch: ' + $field) }
    }
    if (-not $read.fields.createdAt.timestampValue) { throw 'createdAt must be a timestamp' }
    Write-Output 'PASS: Auth UID patient document and team field names round-trip through Firestore.'

    $denied = $false
    try {
        Invoke-RestMethod -Uri ($documents + '/' + $patientCollection + '/not-this-user') -Headers $headers | Out-Null
    } catch [System.Net.WebException] {
        if ([int]$_.Exception.Response.StatusCode -ne 403) { throw }
        $denied = $true
    }
    if (-not $denied) { throw 'Expected cross-user document access to be denied' }
    Write-Output 'PASS: Local emulator rules deny access to another UID.'

    Invoke-LocalAuth 'sendOobCode' @{ requestType = 'PASSWORD_RESET'; email = $email } | Out-Null
    $codes = Invoke-RestMethod -Uri ('http://127.0.0.1:9099/emulator/v1/projects/' + $project + '/oobCodes')
    $code = @($codes.oobCodes | Where-Object email -eq $email)[-1].oobCode
    $verified = Invoke-LocalAuth 'resetPassword' @{ oobCode = $code }
    if ($verified.email -ne $email) { throw 'Reset link belongs to another account' }
    Invoke-LocalAuth 'resetPassword' @{ oobCode = $code; newPassword = $newPassword } | Out-Null
    Assert-AuthRejected 'signInWithPassword' @{ email = $email; password = $initialPassword; returnSecureToken = $true }
    $signedIn = Invoke-LocalAuth 'signInWithPassword' @{ email = $email; password = $newPassword; returnSecureToken = $true }
    if ($signedIn.localId -ne $account.localId) { throw 'Reset changed account identity' }
    $token = $signedIn.idToken
    Assert-AuthRejected 'resetPassword' @{ oobCode = $code; newPassword = $initialPassword }
    Write-Output 'PASS: Email action code verifies, password changes, new login works, old password and reused code fail.'
} finally {
    if ($account -and $token) {
        Invoke-RestMethod -Method Delete -Uri ($documents + '/' + $patientCollection + '/' + $account.localId) -Headers @{ Authorization = 'Bearer ' + $token } | Out-Null
        Invoke-LocalAuth 'delete' @{ idToken = $token } | Out-Null
        Write-Output 'Cleaned up the temporary local account and patient document.'
    }
}
