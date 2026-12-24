<#
.SYNOPSIS
    Little Looping Example    
.DESCRIPTION
    Little looping demonstration
    
    One of the side-effects of EzPy is that we can write our loops from the inside out.
#>

$InsideOut =
    "times = x * y", 'print(f"{x} * {y} = {x*y}")' | 
        ezpy 'for x in range(1, 3):' |
            ezpy 'for y in reversed(range(1, 3)):'
        
$InsideOut.Invoke()


# Don't worry, we can also write them from the outside in

$outsideIn = 
    ezpy -Block "for x in range(1, 3):" -Code @(
        ezpy -Block 'for y in reversed(range(1, 3)):' -Code @(
            "times = x * y", 'print(f"{x} * {y} = {x*y}")'        
        )
    )

$outsideIn.Invoke()

ezpy @"
$outsideIn 
"@ -Invoke

return