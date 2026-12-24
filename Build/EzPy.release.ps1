#requires -Module PSDevOps
param(
    $moduleName = $(
        $PSScriptRoot | Split-Path | Split-Path -Leaf
    )
)

Push-Location ($PSScriptRoot | Split-Path)
New-GitHubWorkflow -Name "Release Module" -On Demand,    
    Demand -Job TagReleaseAndPublish -OutputPath .\.github\workflows\release.yml

Pop-Location