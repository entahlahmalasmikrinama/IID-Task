
$webhook = "http://localhost:5678/webhook/expa-signups"

$tests = @(
    @{
        person_id = "FINAL-LEAD-001"
        full_name = "Leadership Tester"
        email = "lead@example.com"
        interest_text = "I want to improve my leadership and communication skills."
        expected = "Leadership"
    },
    @{
        person_id = "FINAL-TECH-001"
        full_name = "Technical Tester"
        email = "tech@example.com"
        interest_text = "I want to learn Python programming and software development."
        expected = "Technical"
    },
    @{
        person_id = "FINAL-OTHER-001"
        full_name = "Other Tester"
        email = "other@example.com"
        interest_text = "I want to explore new experiences and meet people."
        expected = "Other"
    }
)

foreach ($test in $tests) {
    $payload = @{
        person_id = $test.person_id
        full_name = $test.full_name
        email = $test.email
        interest_text = $test.interest_text
    }

    try {
        $response = Invoke-RestMethod `
            -Uri $webhook `
            -Method POST `
            -ContentType "application/json" `
            -Body ($payload | ConvertTo-Json)

        $passed = (
            $response.status -eq "processed" -and
            $response.category -eq $test.expected -and
            ![string]::IsNullOrWhiteSpace($response.whatsapp_draft)
        )

        if ($passed) {
            Write-Host "PASS: $($test.person_id)" -ForegroundColor Green
        } else {
            Write-Host "FAIL: $($test.person_id)" -ForegroundColor Red
            $response | ConvertTo-Json -Depth 5
        }
    }
    catch {
        Write-Host "ERROR: $($test.person_id)" -ForegroundColor Red
        Write-Host $_
    }
}
