<#
.SYNOPSIS
    Write Python in PowerShell
.DESCRIPTION
    Write Python in PowerShell without worrying about spacing.
.NOTES
    Python is a pretty cool language, with pretty opinionated ideas about spacing.

    Not all appreciate this spacing pattern, so this function "fixes" it.

    This function creates a block of python, and optionally runs it.
    
    When the block is stringified, it will be turned into indented Python.

    The code has no guarantee of being _valid_ Python,
    but it should be in _indented_ Python format.
.EXAMPLE
    # Output a Python hello world 
    ezpy "print('hello world')"
.EXAMPLE
    ezpy "print('hello world')" -Invoke
.EXAMPLE
    "print(x)" | ezpy "for x in range(0,11)" -Invoke
.EXAMPLE
    "times = x * y", "print(times)" | 
        EzPy 'for x in range(1, 4)' |
            EzPy 'for y in reversed(range(1, 4))' #  -Invoke
.EXAMPLE
    EzPy 'for x in range(1, 4)' -Code (
        EzPy 'for y in reversed(range(1, 4))' -Code (
            EzPy -Code "times = x * y", "print(times)" 
        )
    )    
.EXAMPLE
    EzPy -Block "for x in range(1, 4)" -Defines (
        EzPy -Block 'for y in reversed(range(1, 4))' -Children @(
            "times = x * y"
            "print(times)"
        )
    ) -Invoke
#>
[Alias('Invoke-EzPy', 'iezpy', 'EasyPy', 'Invoke-Python', 'Invoke-EasyPy')]
[CmdletBinding(PositionalBinding=$false)]
param(
# One or more blocks
[Parameter(Position=0)]
[Alias('Blocks')]
[PSObject[]]
$Block,

# One or more child blocks.
[Parameter(Position=1)]
[Alias('Define', 'Defines','Children','Child')]
[PSObject[]]
$Code,

# Any arguments.
# This will become the start of the block .
[Parameter(ValueFromRemainingArguments)]
[PSObject[]]
$ArgumentList,

# Any inputs.
# These will beome the contents of the block
[Parameter(ValueFromPipeline)]
[Alias('Input')]
[PSObject[]]
$InputObject,

# The number of characters to indent.  By default, 4.
[byte]
$Indent = 4,

# If set, will invoke the python.
[switch]
$Invoke
)

# Gather all input
$allInput = @($input)
# If input was not gathered from the pipeline
# gather it from the named parameter.
if (-not $allInput) { $allInput = $InputObject }

# If we only have input, and no code or blocks
if ($allInput -and (-not $code)) {
    # assume it all to be code
    $code = $allInput
}

# We can think of each block as a dictionary
$pyBlock = [Ordered]@{
    PSTypeName='EzPy'
    Block = $Block
    Code = $Code
    Arguments = $ArgumentList
    Input = @($allInput)
    Indent = $Indent
}

$pyBlock = [PSCustomObject]$pyBlock |    
    Add-Member ScriptMethod ToString -Force -PassThru {        
        $pythonLines = @(
            $fixBlock =
                $this.Block -join ' ' -replace 'else\s?if', 'elif'
            if ($this.Code -and $fixBlock) {
                $fixBlock -replace '\:{0,}$', ':'
                foreach ($line in $this.Code -join
                    [Environment]::Newline -split 
                        '(?>\r\n|\n)') {
                            $(
                                if ($this.Block) {
                                    " " * $this.Indent
                                } else {
                                    ''
                                }
                            ) + $line
                }
            } elseif ($this.Code) {
                $this.Code
            } else {
                $fixBlock
            }                        
        )
        $pythonLines -split 
            '(?>\r\n|\n)' -replace 
            ':{1,}\s{0,}$', ':' -join 
            [Environment]::NewLine        
    } |
    Add-Member ScriptMethod Invoke -Force -PassThru -Value {        
        param()
        # Any custom arguments are passed directly
        $pyArgs = @(if ($args.Length) {
            $unrolled = @($args) | . { process { $_ }}
            # If the first argument is not -,
            if ('-' -ne $unrolled[0]) {
                '-' # make it so.
                $unrolled
            } else {
                $unrolled
            }
        } else {
            # if none were provided, and the object has arguments
            # use them
            foreach ($arg in $this.Arguments) {
                # if the argument is not a string                
                if ($arg -isnot [string]) {
                    # convert it to json
                    ConvertTo-Json -InputObject $arg -Depth 100
                } else {
                    # otherwise pass thru the argument
                    $arg
                }
            }
        })        
        "$this" | python @pyArgs
    } 

if ($invoke -or 
    $MyInvocation.InvocationName -match '^i'
) {
    $pyBlock.Invoke()
} else {
    $pyBlock
}