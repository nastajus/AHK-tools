$ErrorActionPreference = 'Stop'

Add-Type -AssemblyName UIAutomationClient
Add-Type -AssemblyName UIAutomationTypes

function Get-OneNoteRoot {
    $process = Get-Process ONENOTE -ErrorAction SilentlyContinue |
        Where-Object MainWindowHandle -ne 0 |
        Select-Object -First 1

    if (-not $process) {
        throw 'No open OneNote window was found.'
    }

    [System.Windows.Automation.AutomationElement]::FromHandle($process.MainWindowHandle)
}

function Find-DescendantById {
    param(
        [System.Windows.Automation.AutomationElement] $Root,
        [string] $AutomationId
    )

    $condition = [System.Windows.Automation.PropertyCondition]::new(
        [System.Windows.Automation.AutomationElement]::AutomationIdProperty,
        $AutomationId
    )
    $Root.FindFirst([System.Windows.Automation.TreeScope]::Descendants, $condition)
}

function Find-DescendantByNames {
    param(
        [System.Windows.Automation.AutomationElement] $Root,
        [string[]] $Names
    )

    foreach ($name in $Names) {
        $condition = [System.Windows.Automation.PropertyCondition]::new(
            [System.Windows.Automation.AutomationElement]::NameProperty,
            $name
        )
        $element = $Root.FindFirst(
            [System.Windows.Automation.TreeScope]::Descendants,
            $condition
        )
        if ($element) {
            return $element
        }
    }

    $null
}

function Invoke-Element {
    param([System.Windows.Automation.AutomationElement] $Element)

    $pattern = $Element.GetCurrentPattern(
        [System.Windows.Automation.InvokePattern]::Pattern
    )
    $pattern.Invoke()
}

function Wait-ForElement {
    param(
        [scriptblock] $Lookup,
        [string] $Description,
        [int] $TimeoutMilliseconds = 2000
    )

    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    do {
        $element = & $Lookup
        if ($element) {
            return $element
        }
        Start-Sleep -Milliseconds 25
    } while ($timer.ElapsedMilliseconds -lt $TimeoutMilliseconds)

    throw "$Description was not found."
}

$openedBackstage = $false

try {
    $root = Get-OneNoteRoot
    $fileButton = Find-DescendantById $root 'FileTabButton'
    if (-not $fileButton) {
        throw 'The OneNote File button was not found.'
    }

    Invoke-Element $fileButton
    $openedBackstage = $true

    $account = Wait-ForElement -Description 'The OneNote Account page' -Lookup {
        $currentRoot = Get-OneNoteRoot
        Find-DescendantByNames $currentRoot @('Compte', 'Account')
    }

    $selection = $account.GetCurrentPattern(
        [System.Windows.Automation.SelectionItemPattern]::Pattern
    )
    $selection.Select()

    $themingGroup = Wait-ForElement -Description 'The Office Theme control' -Lookup {
        $currentRoot = Get-OneNoteRoot
        Find-DescendantById $currentRoot 'Theming'
    }

    $comboCondition = [System.Windows.Automation.PropertyCondition]::new(
        [System.Windows.Automation.AutomationElement]::ControlTypeProperty,
        [System.Windows.Automation.ControlType]::ComboBox
    )
    $themeCombo = $themingGroup.FindFirst(
        [System.Windows.Automation.TreeScope]::Descendants,
        $comboCondition
    )
    if (-not $themeCombo) {
        throw 'The Office Theme selector was not found.'
    }

    $valuePattern = $themeCombo.GetCurrentPattern(
        [System.Windows.Automation.ValuePattern]::Pattern
    )
    $currentTheme = $valuePattern.Current.Value
    $targetNames = switch ($currentTheme) {
        'Noir' { @('Blanc', 'White') }
        'Black' { @('White', 'Blanc') }
        'Blanc' { @('Noir', 'Black') }
        'White' { @('Black', 'Noir') }
        default { @('Black', 'Noir') }
    }

    $expandPattern = $themeCombo.GetCurrentPattern(
        [System.Windows.Automation.ExpandCollapsePattern]::Pattern
    )
    $expandPattern.Expand()

    $targetTheme = Wait-ForElement -Description 'The requested Office theme option' -Lookup {
        $currentRoot = Get-OneNoteRoot
        Find-DescendantByNames $currentRoot $targetNames
    }

    $targetSelection = $targetTheme.GetCurrentPattern(
        [System.Windows.Automation.SelectionItemPattern]::Pattern
    )
    $targetSelection.Select()
} finally {
    if ($openedBackstage) {
        try {
            $root = Get-OneNoteRoot
            $themingGroup = Find-DescendantById $root 'Theming'
            $backButton = Find-DescendantById $root 'FileTabButton'
            if ($themingGroup -and $backButton) {
                Invoke-Element $backButton
            }
        } catch {
            # Do not obscure the original failure if restoring the document fails.
        }
    }
}
