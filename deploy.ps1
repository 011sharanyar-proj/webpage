# Run once after: gh auth login --web   and   vercel login
# Usage: .\deploy.ps1 [-RepoName "webpage"]
# GitHub account: https://github.com/011sharanyar-proj

param(
    [string]$RepoName = "webpage",
    [string]$ExpectedGitHubUser = "011sharanyar-proj"
)

$ErrorActionPreference = "Stop"
Set-Location $PSScriptRoot

$env:Path = [System.Environment]::GetEnvironmentVariable("Path", "Machine") + ";" +
    [System.Environment]::GetEnvironmentVariable("Path", "User")

gh auth status 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Run: gh auth login --web"
    exit 1
}

vercel whoami 2>&1 | Out-Null
if ($LASTEXITCODE -ne 0) {
    Write-Host "Run: vercel login"
    exit 1
}

git branch -M main

$hasRemote = git remote get-url origin 2>$null
if (-not $hasRemote) {
    gh repo create $RepoName --public --source . --remote origin --push
} else {
    git push -u origin main
}

$user = gh api user --jq '.login'
if ($user -ne $ExpectedGitHubUser) {
    Write-Warning "GitHub CLI is logged in as '$user', not '$ExpectedGitHubUser'. Repo URL may differ."
}
Write-Host "`nGitHub repo: https://github.com/$user/$RepoName"

vercel deploy --prod --yes

Write-Host "Vercel production URL is printed above (also check https://vercel.com/dashboard )."
