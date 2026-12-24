# EzPy

Easy Python in PowerShell

Allows for simple creation and use of Python in PowerShell.

Fixes indentation for you.

You're Welcome / I'm Sorry.

~~~PowerShell
ezpy "print('hello world')"
~~~

~~~PowerShell
ezpy "print('hello world')" -Invoke
~~~

~~~PowerShell
"print(x)" | ezpy "for x in range(0,11)" -Invoke
~~~

~~~PowerShell
"times = x * y", "print(times)" | 
    EzPy 'for x in range(1, 4)' |
        EzPy 'for y in reversed(range(1, 4))' -Invoke
~~~

~~~PowerShell
EzPy -Block "for x in range(1, 4)" -Defines (
    EzPy -Block 'for y in reversed(range(1, 4))' -Children @(
        "times = x * y"
        "print(times)"
    )
) -Invoke
~~~