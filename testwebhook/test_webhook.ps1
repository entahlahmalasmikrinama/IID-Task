$testCases = @(
    @{
        person_id = "AUTO-TEST-001"
        full_name = "Alex Johnson"
        email = "alex@example.com"
        interest_text = "I want to improve my leadership, communication, and team management skills."
    },
    @{
        person_id = "AUTO-TEST-002"
        full_name = "Sarah Williams"
        email = "sarah@example.com"
        interest_text = "I enjoy programming, Python, artificial intelligence, and backend development."
    },
    @{
        person_id = "AUTO-TEST-003"
        full_name = "Michael Brown"
        email = "michael@example.com"
        interest_text = "I want to explore different cultures, meet international friends, and travel abroad."
    }
)

foreach ($test in $testCases) {
    Write-Host "`nTesting: $($test.person_id)" -ForegroundColor Cyan

    $json = $test | ConvertTo-Json -Depth 5

    try {
        $response = Invoke-RestMethod `
            -Uri "http://localhost:5678/webhook/expa-signups" `
            -Method POST `
            -ContentType "application/json" `
            -Body $json

        $expectedCategories = @{
        "AUTO-TEST-001" = "Leadership"
        "AUTO-TEST-002" = "Technical"
        "AUTO-TEST-003" = "Other"
    }

    $expected = $expectedCategories[$test.person_id]

    if (
        $response.status -eq "processed" -and`
        $response.category -eq $expected -and
        -not [string]::IsNullOrWhiteSpace($response.whatsapp_draft)
    ) {
        Write-Host "PASS - $($test.person_id)" -ForegroundColor Green
    }
    else {
        Write-Host "FAIL - $($test.person_id)" -ForegroundColor Red
        Write-Host "Expected: $expected"
        Write-Host "Actual: $($response.category)"
        Write-Host "Status: $($response.status)"
    }
    }
    catch {
        Write-Host "Request failed: $_" -ForegroundColor Red
    }
}


Write-Host "`n=== DUPLICATE TEST ===" -ForegroundColor Cyan

# Generate a unique ID for this test run
$duplicateTest = @{
    person_id = "DUPLICATE-TEST-$([guid]::NewGuid().ToString())"
    full_name = "Duplicate Tester"
    email = "duplicate@example.com"
    interest_text = "I want to improve my leadership and communication skills."
}

$json = $duplicateTest | ConvertTo-Json -Depth 5

try {
    # First request
    $firstResponse = Invoke-RestMethod `
        -Uri "http://localhost:5678/webhook/expa-signups" `
        -Method POST `
        -ContentType "application/json" `
        -Body $json

    # Second request with exactly the same data
    $secondResponse = Invoke-RestMethod `
        -Uri "http://localhost:5678/webhook/expa-signups" `
        -Method POST `
        -ContentType "application/json" `
        -Body $json

    Write-Host "First request: $($firstResponse.status)"
    Write-Host "Second request: $($secondResponse.status)"

    if (
        $firstResponse.status -eq "processed" -and
        $secondResponse.status -eq "duplicate_skipped"
    ) {
        Write-Host "PASS - Duplicate detection works!" -ForegroundColor Green
    }
    else {
        Write-Host "FAIL - Duplicate detection failed!" -ForegroundColor Red
    }
}
catch {
    Write-Host "Request failed: $_" -ForegroundColor Red
}


Write-Host "`n=== INVALID INPUT TEST ===" -ForegroundColor Cyan

$invalidPayload = @{
    full_name = "Invalid Tester"
    email = "invalid@example.com"
    interest_text = "I want to learn leadership."
}

$json = $invalidPayload | ConvertTo-Json -Depth 5

try {
    $response = Invoke-RestMethod `
        -Uri "http://localhost:5678/webhook/expa-signups" `
        -Method POST `
        -ContentType "application/json" `
        -Body $json

    Write-Host "Unexpected response:"
    $response | ConvertTo-Json -Depth 5

    Write-Host "CHECK - Inspect the response above." -ForegroundColor Yellow
}
catch {
    Write-Host "Request rejected: $($_.Exception.Message)" -ForegroundColor Yellow
}


Write-Host "`n=== GEMINI FAILURE TEST ===" -ForegroundColor Cyan

$failurePayload = @{
    person_id = "GEMINI-FAIL-TEST-001"
    full_name = "Gemini Failure Tester"
    email = "failure@example.com"
    interest_text = "I want to learn Python and artificial intelligence."
}

$json = $failurePayload | ConvertTo-Json -Depth 5

try {
    $response = Invoke-RestMethod `
        -Uri "http://localhost:5678/webhook/expa-signups" `
        -Method POST `
        -ContentType "application/json" `
        -Body $json

    Write-Host "Response:"
    $response | ConvertTo-Json -Depth 5
}
catch {
    Write-Host "Request failed: $($_.Exception.Message)"
}
