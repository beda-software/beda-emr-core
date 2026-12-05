// Copyright (c) 2025 Ilya Beda, Beda Software (https://beda.software)
// SPDX-License-Identifier: CC-BY-SA-4.0
// Licensed under CC BY-SA 4.0: https://creativecommons.org/licenses/by-sa/4.0/

Extension: EnableChart
Id: enableChart
Title: "Enable Chart"
Description: "Enable chart extension"
* insert BedaLicense
* extension contains
    linkIdX 1..1 and
    linkIdY 1..1
* extension[linkIdX].value[x] only string
* extension[linkIdX] ^short = "Link ID for the X-axis"
* extension[linkIdY].value[x] only string
* extension[linkIdY] ^short = "Link ID for the Y-axis"
