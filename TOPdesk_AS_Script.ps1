<# This script successfully calls the webhook event on TOPdesk for the automated action TD - Automation Setting - Email Banner - WH for each ticket in the export file (csv format required). The action sequence will fail if:
- The ticket is archived
- The ticket is a partial ticket and it's main ticket is closed
- The ticket is not linked to an operator group
#> 

#TOPdesk Integration
#set variables

function Connect-TD {
    $customerurl = 'https://topdesk.uottawa.ca'
    #replace "password" with your apiuser password
    $Text = 'apiuser:password'
    $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Text)
    $EncodedAppPass = [Convert]::ToBase64String($Bytes)

    $headers = @{
        'Authorization' = 'BASIC ' + $EncodedAppPass
        'Content-Type'  = 'application/json'
    }
    return $headers
}

# Path to CSV file (turn your excel TOPdesk ticket export file into a csv file)
$CsvPath = "Path to your CSV file"

# Path to file to store processed ticket numbers (tickets who have already been called by this script)
$processedFile = "Path to your txt file or the path where you want it to be generated"

# TOPdesk Webhook URL (on TOPdesk test)
$WebhookURL = "https://uottawa.topdesk.net/services/action-v1/api/webhooks/c5eb0330-f232-43b3-bfa7-42375a931ec9"

$connection = Connect-TD

# Read CSV file
if (-not (Test-Path $CsvPath)) {
    Write-Host "CSV file not found at $CsvPath"
    exit
}

# Create the processed tickets file if it doesn't already exist
if (-not (Test-Path $processedFile)) {
    New-Item $processedFile -ItemType File -Force | Out-Null
}
# Load processed ticket numbers
else {
    $processedTickets = Get-Content $processedFile
}
# Calls webhook event in TOPdesk and gives it each ticket number (with conditions that ticket number is not blank and ticket is not in the processed_tickets file)
$tickets = Import-Csv -Path $CsvPath -Encoding UTF8

Write-Host "Found $($tickets.Count) tickets to process..."

foreach ($ticket in $tickets) {
    $ticketId = $ticket.'Ticket Number'

    if (-not $ticketId) {
        Write-Error "Skipping row with no Ticket Number."
        continue
    }

    if ($processedTickets -contains $ticketId) {
        Write-Host "Skipping already processed ticket $ticketId"
        continue
    }

    $payload = @{
        ticket_number = $ticketId
    }
    
    try {
        $jsonPayload = $payload | ConvertTo-Json -Depth 5 -Compress
        Invoke-RestMethod -Uri $WebhookURL -Method Post -Headers $connection -Body $jsonPayload
        Write-Host "Triggered webhook for ticket $ticketId"

        # Add this ticket to the processed list
        Add-Content $processedFile $ticketId
    }
    catch {
        Write-Host "Failed for ticket $ticketId. Error: $($_.Exception.Message)"
    }
}

