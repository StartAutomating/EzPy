<#
.SYNOPSIS
    Beautiful Soup Example
.DESCRIPTION
    Creates a brief block of code to prettify html (according to BeautifulSoup)

    Then runs it in four different ways, all getting the same result
#>
$soup = ezpy @"
import sys

from bs4 import BeautifulSoup

soup = BeautifulSoup(sys.argv[1], 'html.parser')

print(soup.prettify())
"@ 

$soup.Invoke('-',"<html><title>Hello World</title><body>body</body></html>")
$soup.Invoke(@('-',"<html><title>Hello World</title><body>body</body></html>"))
$soup.Invoke(@("<html><title>Hello World</title><body>body</body></html>"))
$soup.Invoke("<html><title>Hello World</title><body>body</body></html>")

$soup | ezpy -Invoke