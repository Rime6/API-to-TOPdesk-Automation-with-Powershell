# API-to-TOPdesk-Automation-with-Powershell
This PowerShell script automates the process of triggering a TOPdesk webhook for each ticket listed in a CSV export file. It sends the ticket number as a JSON payload to the webhook endpoint and keeps a record of processed tickets in a text file, ensuring that each ticket is called only once to prevent duplicate processing.
